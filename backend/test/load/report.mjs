import { existsSync, readFileSync, writeFileSync } from 'node:fs';
import { join } from 'node:path';

const folder = process.argv[2];
if (!folder) throw Error('Usage: node test/load/report.mjs test/load/results/<run>');
const stress = existsSync(join(folder,'100.json'));
const targets = stress ? [100,200,500] : [5,20,50];
const levels = targets.map(n => JSON.parse(readFileSync(join(folder, n+'.json'),'utf8')));
const peak = targets.at(-1);
const names = {
  login:'Đăng nhập', banners:'Banner trang chủ', categories:'Danh mục', newest:'Tin mới nhất',
  suggest:'Gợi ý từ khóa', search:'Tìm kiếm tiếng Việt', filter:'Lọc danh mục và giá', detail:'Chi tiết tin',
  recommended:'Tin đề xuất', profile:'Hồ sơ cá nhân', save:'Lưu tin', favorites:'Đọc lại tin đã lưu',
  unsave:'Bỏ lưu tin', chatOpen:'Mở hội thoại', send:'Gửi tin nhắn', messages:'Đọc lại tin nhắn',
  inbox:'Danh sách hội thoại', notifications:'Thông báo', feed:'Bảng tin cộng đồng', wallet:'Số dư ví',
  packages:'Gói nạp điểm', adminDashboard:'Tổng quan quản trị', adminListings:'Danh sách tin quản trị',
};
const fmt = n => n.toFixed(2);
const lines = [
  '# RoundStore • Kiểm thử tải API với k6', '',
  'Thời gian phản hồi tính bằng ms. P95 là thời gian mà 95% yêu cầu hoàn thành trong khoảng đó hoặc nhanh hơn.', '',
];
if (stress) {
  lines.push('## Khi đã tăng đủ tải', '',
    'Mỗi lượt giãn thời điểm đăng nhập 80 ms giữa hai tài khoản rồi chờ thêm 5 giây. Bảng này chỉ tính các yêu cầu bắt đầu trong 30 giây tiếp theo. Cột hoạt động đếm số người dùng ảo đã đăng nhập và gửi ít nhất một yêu cầu trong khoảng đo.', '',
    '| Mục tiêu | Hoạt động | Yêu cầu | Yêu cầu/giây | Trung vị | P95 | P99 | Lỗi HTTP | Kiểm tra sai |',
    '|---:|---:|---:|---:|---:|---:|---:|---:|---:|');
  for (const {level,steady:s,steadyEndpoints} of levels) {
    const rows=Object.values(steadyEndpoints);
    if (!s.count || rows.reduce((a,x)=>a+x.count,0)!==s.count ||
      rows.reduce((a,x)=>a+x.failed,0)!==s.failedChecks) throw Error('Incomplete measurement window for '+level);
    lines.push('| '+[level,s.buyers,s.count,fmt(s.rps),fmt(s.med),fmt(s['p(95)']),fmt(s['p(99)']),s.httpErrors,s.failedChecks].join(' | ')+' |');
  }
  lines.push('', 'Thời gian tăng tải và chờ trước mỗi khoảng đo lần lượt là '+levels.map(l=>l.warmup+' giây').join(', ')+'. Số yêu cầu/giây trong khoảng đo được tính từ số yêu cầu bắt đầu trong 30 giây, kể cả khi phản hồi đến sau đó.',
    '','## Toàn bộ lượt chạy', '',
    'Bảng tiếp theo tính cả thời gian tăng tải, đăng nhập, mở hội thoại và hoàn thành các vòng còn dang dở.', '');
}
lines.push(
  '| Người dùng ảo | Giây thực tế | Yêu cầu | Yêu cầu/giây | Trung vị | P95 | P99 | Lỗi HTTP | Kiểm tra sai | Kết quả |',
  '|---:|---:|---:|---:|---:|---:|---:|---:|---:|---|',
);
for (const {level,total:t,endpoints} of levels) {
  const rows = Object.values(endpoints);
  if (rows.length!==23 || rows.some(r=>!r.count || r.passed+r.failed!==r.count)
    || t.requests!==t.passedChecks+t.failedChecks || rows.reduce((s,r)=>s+r.count,0)!==t.requests)
    throw Error('Incomplete samples for '+level);
  const ok=t.errorRate<0.01 && t.passedChecks/t.requests>0.99 && t['p(95)']<500;
  lines.push('| '+[level,fmt(t.seconds),t.requests,fmt(t.rps),fmt(t.med),fmt(t['p(95)']),fmt(t['p(99)']),fmt(t.errorRate*100)+'%',t.failedChecks,ok?'Đạt':'Chưa đạt'].join(' | ')+' |');
}
lines.push('','Ngưỡng thử nghiệm cho từng mức tải gồm P95 dưới 500 ms, tỷ lệ lỗi HTTP dưới 1% và tỷ lệ kiểm tra đạt trên 99%. Các ngưỡng áp dụng cho toàn lượt chạy.', '',
  '## Thời gian P95 theo thao tác', '',
  'Sắp xếp theo P95 toàn lượt, gồm cả đăng nhập. Bốn cột cuối tính ở mức '+peak+' người dùng ảo.', '',
  '| Thao tác | '+targets.join(' VU | ')+' VU | Số mẫu | P99 | Lớn nhất | Kiểm tra sai |',
  '|---|---:|---:|---:|---:|---:|---:|---:|');
const last=levels[2].endpoints;
for (const key of Object.keys(last).sort((a,b)=>last[b]['p(95)']-last[a]['p(95)'])) {
  const x=last[key];
  lines.push('| '+[names[key],...levels.map(l=>fmt(l.endpoints[key]['p(95)'])),x.count,fmt(x['p(99)']),fmt(x.max),x.failed].join(' | ')+' |');
}
if (stress) {
  const top = levels.at(-1).steadyEndpoints;
  lines.push('','## Kiểm tra đăng nhập và lỗi trong toàn lượt','',
    '| Mục tiêu | Đăng nhập thành công | HTTP 429 | HTTP 4xx khác | HTTP 5xx | Lỗi kết nối hoặc hết giờ | Lỗi khác |',
    '|---:|---:|---:|---:|---:|---:|---:|');
  for (const {level,endpoints,errorsAllPhases:e} of levels) {
    lines.push('| '+[level,endpoints.login.passed,e.rateLimited,e.other4xx,e.serverError,e.timeoutOrNetwork,e.other].join(' | ')+' |');
  }
  lines.push('','## P95 theo thao tác trong 30 giây đo riêng','',
    'Dấu gạch ngang biểu thị thao tác không phát sinh trong khoảng đo. Số mẫu và số kiểm tra sai tính tại 500 người dùng ảo.','',
    '| Thao tác | 100 VU | 200 VU | 500 VU | Số mẫu | Kiểm tra sai |','|---|---:|---:|---:|---:|---:|');
  for (const key of Object.keys(top).sort((a,b)=>top[b]['p(95)']-top[a]['p(95)'])) {
    const values = levels.map(l => l.steadyEndpoints[key] ? fmt(l.steadyEndpoints[key]['p(95)']) : '—');
    lines.push('| '+[names[key],...values,top[key].count,top[key].failed].join(' | ')+' |');
  }
}
lines.push('', '## Phạm vi đo', '',
  '- k6, ứng dụng Express và PostgreSQL cùng chạy trên một máy qua 127.0.0.1. Dữ liệu gồm 1.000 tin của một người bán, '+peak+' tài khoản người mua riêng và một tài khoản quản trị dùng chung.',
  '- Các lượt dùng chung cơ sở dữ liệu thử đã khởi tạo. Một lượt kiểm tra ban đầu gồm 23 yêu cầu được loại khỏi thống kê. Đăng nhập và mở hội thoại một lần cho mỗi người dùng ảo. Người dùng đầu tiên trong mỗi nhóm 10 người gọi thêm hai API quản trị.',
  '- Mỗi vòng có 5 khoảng nghỉ ngẫu nhiên từ 350 đến 700 ms. Mỗi người dùng chỉ gửi một yêu cầu tại một thời điểm. Tốc độ gửi phụ thuộc thời gian phản hồi.',
  '- Kiểm tra trạng thái HTTP và dữ liệu JSON, bao gồm mã tin, tài khoản, thao tác lưu tin và tin nhắn vừa gửi. Các mục như bảng tin và thông báo có thể ít hoặc chưa có dữ liệu.',
  '- Chỉ đo API HTTP. Chưa đo giao diện, kết nối Socket.IO, tải ảnh, AI, thanh toán thật, tác vụ nền, độ trễ mạng hoặc độ bền khi chạy lâu. Kết quả không xác định sức tải tối đa của production.', '');
const notes = join(folder,'observations.md');
if (existsSync(notes)) lines.push(readFileSync(notes,'utf8').trim(),'');
const livePath = join(folder,'production.json');
if (existsSync(livePath)) {
  const live = JSON.parse(readFileSync(livePath,'utf8'));
  lines.push('## Đo riêng trên api.roundstore.app', '',
    'Một người dùng ảo gửi các yêu cầu GET tuần tự, nghỉ 1,05 giây sau mỗi phản hồi. Thời gian ở đây tính từ khi gọi API đến khi nhận xong dữ liệu, kể cả thiết lập kết nối nếu có. Mẫu nhỏ, chỉ dùng để tham khảo tốc độ qua Internet.', '',
    'Có '+live.checks.passes+'/'+live.requests+' phản hồi đạt kiểm tra HTTP và cấu trúc JSON trong '+fmt(live.durationSeconds)+' giây. Trung vị '+fmt(live.elapsed.med)+' ms, P95 '+fmt(live.elapsed['p(95)'])+' ms.', '',
    '| API công khai | Số mẫu | Trung vị (ms) | Thấp nhất (ms) | Cao nhất (ms) |',
    '|---|---:|---:|---:|---:|');
  for (const [key,t] of Object.entries(live.endpoints)) {
    if (t.count) lines.push('| '+[names[key],t.count,fmt(t.med),fmt(t.min),fmt(t.max)].join(' | ')+' |');
  }
  if (live.requests<30) lines.push('', 'Lượt đo dừng sớm do phản hồi không đạt kiểm tra hoặc vượt 2,5 giây.');
  lines.push('');
}
writeFileSync(join(folder,'RoundStore-k6.md'),lines.join('\n'));
