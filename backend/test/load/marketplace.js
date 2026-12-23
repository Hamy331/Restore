import http from 'k6/http';
import { check, sleep } from 'k6';
import { Trend, Rate, Counter } from 'k6/metrics';
import exec from 'k6/execution';

const level = Number(__ENV.LEVEL);
if (![1,5,20,50,100,200,500].includes(level) || !/^\d+$/.test(__ENV.API_PORT)) throw Error('Use run.mjs');
const stress = level >= 100;
const warmup = stress ? Math.ceil(level * 0.08) + 5 : 0;
const steadyTime = new Trend('steady_duration', true);
const steadyFailed = new Rate('steady_http_failed');
const steadyInvalid = new Rate('steady_invalid');
const activeBuyers = new Counter('steady_buyers');
const statusCounts = {};
for (const code of ['timeoutOrNetwork','rateLimited','other4xx','serverError','other']) {
  statusCounts[code] = new Counter('errors_'+code);
}
const base = 'http://127.0.0.1:' + __ENV.API_PORT + '/api/v1';
const routes = ['login','banners','categories','newest','suggest','search','filter','detail','recommended',
  'profile','save','favorites','unsave','chatOpen','send','messages','inbox','notifications','feed',
  'wallet','packages','adminDashboard','adminListings'];
const times = {}, valid = {}, steadyTimes = {}, steadyChecks = {};
for (const name of routes) {
  times[name] = new Trend('latency_'+name, true);
  valid[name] = new Rate('valid_'+name);
  steadyTimes[name] = new Trend('steady_ms_'+name,true);
  steadyChecks[name] = new Rate('steady_ok_'+name);
}
export const options = {
  ...(level===1 ? { vus:1, iterations:1 } : { vus:level, duration:(warmup+30)+'s' }),

  thresholds: { http_req_failed:['rate<0.01'], checks:['rate>0.99'], http_req_duration:['p(95)<500'] },
  summaryTrendStats:['avg','med','p(95)','p(99)','max','count'],
};

let token, thread, errors = 0, counted = false;
function call(name, path, auth, verify, body, expected=200, method=body ? 'POST':'GET') {
  const headers = { 'Content-Type':'application/json' };
  if (auth) headers.Authorization = 'Bearer '+auth;
  const elapsed = (Date.now()-exec.scenario.startTime)/1000;
  const measure = stress && elapsed>=warmup && elapsed<warmup+30;
  const res = http.request(method,base+path,body ? JSON.stringify(body):null,
    {headers, tags:{name}, timeout:'8s',redirects:0});
  let json;
  try { if (res.status!==204) json=res.json(); } catch { /* Invalid JSON counts as a failed check. */ }
  const data = json?.data;
  let ok = false;
  try {
    ok = res.status===expected && (expected===204 || (json?.success!==false && data!=null && (!verify || verify(data))));
  } catch { /* A malformed response should fail the check, not abort the VU. */ }
  const failed = res.status<200 || res.status>=400;
  if (failed) {
    const key = !res.status ? 'timeoutOrNetwork' : res.status===429 ? 'rateLimited' :
      res.status>=500 ? 'serverError' : res.status>=400 ? 'other4xx' : 'other';
    statusCounts[key].add(1);
  }
  if (measure) {
    if (!counted && token) { activeBuyers.add(1); counted = true; }
    steadyTime.add(res.timings.duration);
    steadyFailed.add(failed);
    steadyInvalid.add(!ok);
    steadyTimes[name].add(res.timings.duration);
    steadyChecks[name].add(ok);
  }
  times[name].add(res.timings.duration);
  valid[name].add(ok);
  check(res,{[name]:()=>ok});
  if (!ok && errors++<3 && __VU<=10) console.warn(name+' HTTP '+res.status+' '+(json?.error?.code||'response check failed'));
  return ok ? data : undefined;
}
const nonempty = a => Array.isArray(a) && a.length>0;
function pause() { if (level>1) sleep(0.35+Math.random()*0.35); }

export default function () {
  const id = 'k6-'+__VU;
  if (!token) {
    if (stress && __ITER>0) { sleep(1); return; }
    sleep((__VU-1)*0.08);
    token = call('login','/auth/login',null,d=>!!d.accessToken,
      {email:id+'@restore.test',password:__ENV.BUYER_PASSWORD})?.accessToken;
    if (!token) { sleep(1); return; }
  }
  const item = 'item-'+((__VU*13+__ITER*19)%997);
  const q = encodeURIComponent(['Ghế','Bàn','Đèn','Kệ'][(__VU+__ITER)%4]);
  call('banners','/home/banners',null,nonempty);
  call('categories','/catalog/categories',null,nonempty);
  call('newest','/listings?filter=newest&limit=12',token,nonempty);
  pause();
  call('suggest','/search/suggestions?q='+q,null,nonempty);
  call('search','/listings/search?q='+q,token,nonempty);
  call('filter','/listings?categoryId=furniture&minPrice=100000&maxPrice=5000000&limit=12',null,nonempty);
  call('detail','/listings/'+item,token,d=>d.id===item);
  call('recommended','/listings/recommended?limit=5',null,nonempty);
  pause();
  call('profile','/users/me',token,d=>d.id===id);
  call('save','/listings/'+item+'/favorite',token,d=>d.isFavorite===true,{});
  call('favorites','/listings/favorites',token,d=>d.some(x=>x.id===item));
  call('unsave','/listings/'+item+'/favorite',token,null,null,204,'DELETE');
  pause();
  if (!thread) thread = call('chatOpen','/conversations',token,d=>!!d.id,{listingId:item},201)?.id;
  if (thread) {
    const text = 'Local test '+level+'-'+__VU+'-'+__ITER;
    const path = '/conversations/'+thread+'/messages';
    const sent = call('send',path,token,d=>d.text===text,{text,clientId:'msg-'+level+'-'+__VU+'-'+__ITER},201);
    call('messages',path,token,d=>!!sent && d.items.some(x=>x.id===sent.id));
    call('inbox','/conversations',token,nonempty);
  }
  pause();
  call('notifications','/notifications',token);
  call('feed','/feeds?limit=10',token,d=>Array.isArray(d.items));
  call('wallet','/credits/wallet',token);
  call('packages','/credits/packages',token);
  if ((__VU-1)%10===0) {
    call('adminDashboard','/admin/dashboard',__ENV.TEST_ADMIN,d=>'pendingListings' in d);
    call('adminListings','/admin/listings?status=AVAILABLE',__ENV.TEST_ADMIN,d=>nonempty(d.items));
  }
  pause();
}

export function handleSummary(data) {
  const m = key => data.metrics[key]?.values || {};
  const total = {
    requests:m('http_reqs').count, rps:m('http_reqs').rate, errorRate:m('http_req_failed').rate,
    failedChecks:m('checks').fails, passedChecks:m('checks').passes, iterations:m('iterations').count,
    seconds:data.state.testRunDurationMs/1000, ...m('http_req_duration')
  };
  const endpoints = {};
  for (const name of routes) {
    const result = m('valid_'+name);
    endpoints[name] = {...m('latency_'+name),passed:result.passes,failed:result.fails};
  }
  const report = {level,total,endpoints};
  if (stress) {
    const window = m('steady_duration');
    const failed = m('steady_http_failed');
    report.warmup = warmup;
    report.steady = {
      ...window, buyers:m('steady_buyers').count || 0, seconds:30,
      rps:window.count/30, errorRate:failed.rate, httpErrors:failed.passes,
      failedChecks:m('steady_invalid').passes
    };
    report.errorsAllPhases = {};
    for (const code of Object.keys(statusCounts)) report.errorsAllPhases[code] = m('errors_'+code).count || 0;
    report.steadyEndpoints = {};
    for (const name of routes) {
      const stats = m('steady_ms_'+name);
      if (stats.count) report.steadyEndpoints[name] = {...stats,failed:m('steady_ok_'+name).fails};
    }
  }
  return { [__ENV.RESULT]: JSON.stringify(report,null,2) };
}

