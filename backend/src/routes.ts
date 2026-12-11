import { Router } from 'express';
import { adminRouter } from './features/admin/index.js';
import { authRouter } from './features/auth/index.js';
import { catalogRouter } from './features/catalog/index.js';
import { homeRouter } from './features/home/index.js';
import { promotionRouter, storeRouter } from './features/commerce/index.js';
import { contentRouter } from './features/content/index.js';
import { creditRouter, paymentRouter } from './features/credits/index.js';
import { listingsRouter } from './features/listings/index.js';
import { listingSearchRouter, searchRouter } from './features/search/index.js';
import { usersRouter } from './features/users/index.js';
import { wantedAlertRouter } from './features/wanted-alerts/index.js';
import { notificationRouter } from './features/notifications/index.js';
import { chatRouter } from './features/chat/index.js';
import { feedRouter } from './features/feeds/index.js';
import { mediaRouter } from './features/media/routes/media.route.js';
import { partnerRouter } from './features/partners/index.js';
import { aiFeaturesRouter, assistantRouter, ragRouter } from './features/ai/index.js';

/** Toàn bộ API, gắn dưới tiền tố /api/v1 trong app.ts. */
export const apiRouter = Router();

apiRouter.use('/auth', authRouter);
apiRouter.use('/users', usersRouter);
apiRouter.use('/home', homeRouter);

apiRouter.use('/search', searchRouter);
apiRouter.use('/listings', listingSearchRouter);
apiRouter.use('/listings', listingsRouter);
apiRouter.use('/wanted-alerts', wantedAlertRouter);
apiRouter.use('/notifications', notificationRouter);

apiRouter.use('/stores', storeRouter);
apiRouter.use('/partners', partnerRouter);
apiRouter.use('/promotions', promotionRouter);
apiRouter.use('/credits', creditRouter);
apiRouter.use('/payments', paymentRouter);
apiRouter.use('/content', contentRouter);
apiRouter.use('/admin', adminRouter);
apiRouter.use('/catalog', catalogRouter);

// Chat, bảng tin và hồ sơ công khai (nhánh phat). Bảng tin gắn cuối cùng vì
// router của nó yêu cầu đăng nhập cho mọi đường dẫn đi qua.
apiRouter.use('/media', mediaRouter);
apiRouter.use('/conversations', chatRouter);
apiRouter.use('/ai/features', aiFeaturesRouter);
apiRouter.use('/ai/assistant', assistantRouter);
apiRouter.use('/ai/rag', ragRouter);
apiRouter.use(feedRouter);
