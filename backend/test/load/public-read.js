// Small, serial production check. Separate from the local stress workload.
import http from 'k6/http';
import { sleep, check } from 'k6';
import exec from 'k6/execution';
import { Trend } from 'k6/metrics';

const paths = {
  banners: '/home/banners',
  categories: '/catalog/categories',
  newest: '/listings?filter=newest&limit=12',
  filter: '/listings?minPrice=100000&maxPrice=5000000&limit=12',
  recommended: '/listings/recommended?limit=5',
};
const keys = Object.keys(paths);
const timers = {};
for (const name of keys) timers[name] = new Trend('elapsed_'+name, true);
const elapsed = new Trend('elapsed_all', true);
export const options = {
  scenarios:{ read:{executor:'shared-iterations', vus:1, iterations:1, maxDuration:'90s'} },
  maxRedirects:0,
  summaryTrendStats:['count','min','avg','med','p(95)','max'],
  thresholds:{ checks:['rate==1'] }
};

export default function () {
  if (__VU!==1 || __ITER!==0 || __ENV.APPROVED_READ !== 'yes') exec.test.abort('One serial read check only');
  for (let i=0; i<30; i++) {
    const key=keys[i%keys.length];
    const begin=Date.now();
    const res=http.get('https://api.roundstore.app/api/v1'+paths[key], {
      timeout:'4s', redirects:0, tags:{name:key},
      headers:{Accept:'application/json','User-Agent':'RoundStore-API-Read-Check/1.0'}
    });
    const ms=Date.now()-begin;
    elapsed.add(ms);
    timers[key].add(ms);
    let ok=false;
    try { ok=res.status===200 && res.json('success')!==false && Array.isArray(res.json('data')); } catch {}
    check(res,{[key]:()=>ok});
    console.info(key+' HTTP '+res.status+' '+ms+'ms');
    if (!ok || ms>2500) {
      console.warn('Stopped early at request '+(i+1));
      return;
    }
    if (i<29) sleep(1.05);
  }
}

export function handleSummary(data) {
  const stats = name => data.metrics[name]?.values || {};
  const endpoints={};
  for (const key of keys) endpoints[key]=stats('elapsed_'+key);
  const report={requests:stats('http_reqs').count, durationSeconds:data.state.testRunDurationMs/1000,
    checks:stats('checks'),elapsed:stats('elapsed_all'),httpDuration:stats('http_req_duration'),endpoints};
  return { [__ENV.RESULT]:JSON.stringify(report,null,2),stdout:JSON.stringify(report,null,2)+'\n' };
}
