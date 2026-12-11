import jwt from 'jsonwebtoken';
import type { Request, Response, NextFunction } from 'express';
import type { AuthRequest } from '../../../middlewares/auth.middleware.js';
import { getRequiredEnv } from '../../../config/env.js';
import { AppError } from '../../../common/errors/app-error.js';
import { getObject, contentTypeOf } from '../../../services/storage.service.js';
import { parseId } from '../chat.validator.js';
import { findMediaName, sendMedia as createMedia } from '../services/chat.service.js';
export { attachmentExtension } from '../services/chat.service.js';

export async function sendMedia(req: AuthRequest, res: Response, next: NextFunction) {
  try {
    const { message, created } = await createMedia(req.user!.userId, parseId(req.params.id, 'id'), req.query.clientId, req.body);
    res.status(created ? 201 : 200).json({ success: true, data: message });
  } catch (error) {
    next(error);
  }
}

const audience = 'restore-chat-attachment';
export async function mediaLink(req: AuthRequest, res: Response, next: NextFunction) {
  try {
    const mediaName = await findMediaName(req.user!.userId, parseId(req.params.id, 'id'), req.params.messageId);
    if (!mediaName) throw new AppError(404, 'MEDIA_NOT_FOUND', 'Không tìm thấy tệp.');
    const ticket = jwt.sign({ file: mediaName }, getRequiredEnv('JWT_SECRET'), {
      audience,
      expiresIn: '30m',
      algorithm: 'HS256',
    });
    res.setHeader('Cache-Control', 'no-store');
    res.json({ success: true, data: { url: '/api/v1/conversations/media/file?ticket=' + ticket } });
  } catch (error) {
    next(error);
  }
}
export async function readMedia(req: Request, res: Response, next: NextFunction) {
  try {
    let payload;
    try {
      payload = jwt.verify(String(req.query.ticket), getRequiredEnv('JWT_SECRET'), {
        audience,
        algorithms: ['HS256'],
      });
    } catch {
      throw new AppError(403, 'INVALID_MEDIA_LINK', 'Liên kết đã hết hạn.');
    }
    if (typeof payload === 'string' || typeof payload.file !== 'string')
      throw new AppError(403, 'INVALID_MEDIA_LINK', 'Liên kết không hợp lệ.');
    const bytes = await getObject('chat', payload.file);
    if (!bytes) throw new AppError(404, 'MEDIA_NOT_FOUND', 'Không tìm thấy tệp.');
    res
      .type(contentTypeOf(payload.file))
      .set({
        'Cache-Control': 'private, max-age=300',
        'Accept-Ranges': 'bytes',
        'X-Content-Type-Options': 'nosniff',
      });
    const range = req.range(bytes.length);
    if (range === -1) {
      res
        .status(416)
        .set('Content-Range', 'bytes */' + bytes.length)
        .end();
      return;
    }
    if (Array.isArray(range) && range.type === 'bytes' && range.length === 1) {
      const { start, end } = range[0];
      res
        .status(206)
        .set('Content-Range', `bytes ${start}-${end}/${bytes.length}`)
        .send(bytes.subarray(start, end + 1));
      return;
    }
    res.send(bytes);
  } catch (error) {
    next(error);
  }
}
