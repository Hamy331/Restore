// Run from backend with node --import tsx test/load/run.mjs
import { spawn, execFileSync } from 'node:child_process';
import { mkdtempSync, mkdirSync, writeFileSync, rmSync, readFileSync } from 'node:fs';
import { tmpdir } from 'node:os';
import { join, resolve } from 'node:path';
import { randomBytes } from 'node:crypto';
import { createServer } from 'node:net';
import { once } from 'node:events';
import bcrypt from 'bcrypt';

const k6 = process.env.K6_BIN || 'k6';
const levels = process.argv.includes('--smoke') ? [1] :
  process.argv.includes('--stress') ? [1,100,200,500] : [1,5,20,50];
const bin = process.env.PG_BIN || '';
const pg = name => join(bin, name + (process.platform === 'win32' ? '.exe' : ''));
const run = (exe, args) => execFileSync(exe, args, { stdio: exe === pg('pg_ctl') ? 'ignore' : ['ignore', 'pipe', 'inherit'], encoding: 'utf8' });
console.info(run(k6, ['version']).trim(), run(pg('postgres'), ['--version']).trim(), process.version);
const tmp = mkdtempSync(join(tmpdir(), 'roundstore-k6-'));
const db = join(tmp, 'pgdata');
const out = resolve('test/load/results', Date.now().toString());
mkdirSync(out, { recursive: true });
console.info('Results:', out);
const host = '127.0.0.1';
let started = false, http, prisma;
const secret = randomBytes(24).toString('hex');
const pw = join(tmp, 'password');
const log = console.log;
try {
  const probe = createServer().listen(0, host);
  await once(probe,'listening');
  const port = probe.address().port;
  probe.close();
  await once(probe,'close');
  writeFileSync(pw, secret + '\n', { mode: 0o600 });
  run(pg('initdb'), ['-D', db, '-U', 'loadtest', '--pwfile', pw, '-A', 'scram-sha-256', '-E', 'UTF8', '--locale=C', '--locale-provider=icu', '--icu-locale=vi-VN']);
  console.info('Starting dedicated PostgreSQL');
  run(pg('pg_ctl'), ['start', '-D', db, '-l', join(tmp, 'postgres.log'), '-o', '-h 127.0.0.1 -p ' + port, '-w']);
  started = true;
  console.info('Applying migrations');
  process.env.PGPASSWORD = secret;
  run(pg('psql'), ['-h', host, '-p', String(port), '-U', 'loadtest', '-d', 'postgres', '-v', 'ON_ERROR_STOP=1',
    '-X', '-c', 'CREATE ROLE anon NOLOGIN; CREATE ROLE authenticated NOLOGIN;', '-c', 'CREATE DATABASE roundstore_k6']);
  delete process.env.PGPASSWORD;
  // Only the fresh cluster above is ever used. Never reset an existing DB.
  process.env.TEST_DATABASE_URL = 'postgresql://loadtest:' + secret + '@127.0.0.1:' + port + '/roundstore_k6';
  process.env.AI_ENABLED = 'false';
  process.env.CHECKPOINT_DISABLE = '1';
  const { seedFixtures, PASSWORD, SAIGON } = await import('../api/support/database.ts');
  run(process.execPath, ['node_modules/prisma/build/index.js', 'migrate', 'deploy']);
  console.info('Seeding');
  await seedFixtures();
  ({ prisma } = await import('../../src/lib/prisma.ts'));
  const password = await bcrypt.hash(PASSWORD, 10);
  await prisma.user.createMany({ data: Array.from({length:Math.max(50,...levels)}, (_, n) => ({
    id:'k6-'+(n+1), username:'load_'+(n+1), email:'k6-'+(n+1)+'@restore.test', password,
    fullName:'Local buyer '+(n+1), status:'ACTIVE', role:'USER', phoneVerifiedAt:new Date()
  })) });
  await prisma.listing.createMany({ data: Array.from({length:997}, (_, n) => ({
    id:'item-'+n, ownerId:'user-seller', categoryId:'furniture',
    title:['Bàn làm việc','Ghế văn phòng','Đèn bàn','Kệ sách'][n%4]+' '+n,
    description:'Local benchmark listing '+n, price:(n+1)*10000,
    condition:'USED_GOOD', status:'AVAILABLE', images:[], location:SAIGON,
    publishedAt:new Date(Date.now()-n*60000), createdAt:new Date(Date.now()-n*60000)
  })) });
  const { createApp } = await import('../../src/app.ts');
  http = createApp().listen(0, host);
  await once(http,'listening');
  const apiPort = String(http.address().port);
  console.info('Local API ready, listings:', await prisma.listing.count());
  // Avoid streaming thousands of request lines to an interactive terminal.
  console.log = () => {};
  const login = async id => {
    const r = await fetch('http://127.0.0.1:'+apiPort+'/api/v1/auth/login', {
      method:'POST', headers:{'Content-Type':'application/json'}, body:JSON.stringify({email:id+'@restore.test',password:PASSWORD})
    });
    if (r.status !== 200) throw new Error('Fixture login failed: '+r.status);
    return (await r.json()).data.accessToken;
  };
  const admin = await login('user-admin');
  for (const level of levels) {
    const file = join(out,level+'.json');
    console.info('Starting '+level+' VU');
    const child = spawn(k6, ['run','--quiet','--no-usage-report','--address','', 'test/load/marketplace.js'], {
      stdio:'inherit',env:{...process.env, API_PORT:apiPort, LEVEL:String(level), RESULT:file, TEST_ADMIN:admin, BUYER_PASSWORD:PASSWORD}
    });
    const [code] = await once(child,'exit');
    if (code !== 0 && code !== 99) throw new Error('k6 exit '+code);
    const data = JSON.parse(readFileSync(file,'utf8'));
    console.info(level, data.total);
    if (code !== 0 || data.total.failedChecks) process.exitCode = 1;
    if (data.total.failedChecks && level===1) break;
    if (data.steady) console.info('30s steady window', data.steady);
    if (data.total.errorRate > 0.05 || data.steady?.errorRate > 0.05) break;
  }
} finally {
  console.log = log;
  if (http) await new Promise(resolve => http.close(resolve));
  if (prisma) await prisma.$disconnect();
  if (started) run(pg('pg_ctl'), ['-D', db, 'stop', '-m', 'fast', '-w']);
  rmSync(tmp, {recursive:true, force:true});
}


