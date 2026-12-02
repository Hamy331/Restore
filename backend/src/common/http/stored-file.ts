import type { Request, Response } from 'express';
import type { StoredFile } from '../../services/storage.service.js';
import { ok } from './response.js';

/**
 * Trả file đã lưu: có URL CDN thì chuyển hướng 302 (VPS không gửi byte ảnh), không thì gửi byte.
 * [cacheControl] áp cho cả hai: tên file là UUID, nội dung không đổi nên cache lâu được.
 *
 * `?as=url` (admin web): có URL CDN thì trả JSON { url } thay cho 302, vì fetch kèm Bearer không theo
 * được chuyển hướng sang CDN khác origin; trang đặt URL đó thẳng vào <img>. Không có URL CDN (disk)
 * thì vẫn gửi byte. App không gửi cờ này nên vẫn nhận 302 / byte như cũ.
 */
export function sendStored(req: Request, res: Response, file: StoredFile, cacheControl: string) {
  if ('url' in file) {
    if (req.query.as === 'url') {
      // URL có chữ ký cho ảnh chưa công khai: không để cache dùng chung giữ lại
      res.setHeader('Cache-Control', 'private, no-store');
      ok(res, { url: file.url });
      return;
    }
    res.setHeader('Cache-Control', cacheControl);
    res.redirect(302, file.url);
    return;
  }
  res.setHeader('Cache-Control', cacheControl);
  res.type(file.contentType).send(file.bytes);
}
