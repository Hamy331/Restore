import cors from 'cors';
import express from 'express';
import helmet from 'helmet';
import swaggerUi from 'swagger-ui-express';
import { corsOrigins } from './config/env.js';
import { swaggerSpec } from './config/swagger.js';
import { errorHandler, notFoundHandler } from './middlewares/error.middleware.js';
import { apiLogger } from './middlewares/logger.middleware.js';
import { requestId } from './middlewares/request-id.middleware.js';
import { apiRouter } from './routes.js';

/** Đường AI soạn tin: đọc JSON lớn (ảnh base64) ở chính route, không qua bộ đọc JSON chung 256 KB */
const AI_COMPOSE_PATH = '/api/v1/listings/ai/compose';

/** Chỉ cho phép web origin trong CORS_ORIGINS; app Flutter native không cần CORS. */
function corsOptions(): cors.CorsOptions {
  const allowedOrigins = corsOrigins();
  return {
    exposedHeaders: ['X-Request-Id'],
    // Web quản trị khác origin với API gửi cookie phiên (chỉ các origin được phép ở dưới)
    credentials: true,
    origin(origin, callback) {
      const isLocalDevelopmentOrigin =
        process.env.NODE_ENV !== 'production' && !!origin && /^http:\/\/(localhost|127\.0\.0\.1)(:\d+)?$/.test(origin);
      callback(null, !origin || isLocalDevelopmentOrigin || allowedOrigins.includes(origin));
    },
  };
}

export function createApp() {
  const app = express();
  // Chạy sau proxy / load balancer: đặt TRUST_PROXY (VD 1 = tin một lớp proxy) để req.ip là IP thật
  // của người dùng, rate limit mới đếm đúng. Để trống khi gọi thẳng vào server.
  const trustProxy = process.env.TRUST_PROXY?.trim();
  if (trustProxy) app.set('trust proxy', /^\d+$/.test(trustProxy) ? Number(trustProxy) : trustProxy);

  app.use(requestId);
  // Tài liệu API chỉ bật ngoài production (ở production không lộ danh sách endpoint).
  // Gắn trước helmet vì Swagger UI cần script/style nội tuyến mà CSP mặc định chặn.
  if (process.env.NODE_ENV !== 'production') {
    app.use('/api-docs', swaggerUi.serve, swaggerUi.setup(swaggerSpec));
  }
  app.use(
    helmet({
      // API trả JSON và ảnh, không có trang HTML nên CSP không cần thiết
      contentSecurityPolicy: false,
      // Web app (origin khác) tải ảnh/video từ API qua thẻ img/video, nên phải cho phép cross-origin
      crossOriginResourcePolicy: { policy: 'cross-origin' },
    }),
  );
  app.use(cors(corsOptions()));
  // Giữ body gốc cho webhook cổng thanh toán (SePay ký HMAC trên đúng các byte nhận được)
  const json = express.json({
    limit: '256kb',
    verify: (req, _res, buf) => {
      if (req.url?.startsWith('/api/v1/payments/')) (req as typeof req & { rawBody?: Buffer }).rawBody = buf;
    },
  });
  // AI soạn tin gửi ảnh base64 (tối đa 12 MB): route tự đọc body sau khi kiểm tra quyền và giới hạn lượt
  app.use((req, res, next) => (req.method === 'POST' && req.path.replace(/\/+$/, '') === AI_COMPOSE_PATH ? next() : json(req, res, next)));
  app.use(apiLogger);

  app.use('/api/v1', apiRouter);

  app.use(notFoundHandler);
  app.use(errorHandler);
  return app;
}
