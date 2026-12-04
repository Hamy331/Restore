import { Router } from 'express';
import { adminRouter } from './modules/admin/index.js';
import { authRouter } from './modules/auth/index.js';
import { catalogRouter } from './modules/catalog/index.js';
import { homeRouter } from './modules/home/index.js';
import { promotionRouter, storeRouter } from './modules/commerce/index.js';
import { contentRouter } from './modules/content/index.js';
import { creditRouter, paymentRouter } from './modules/credits/index.js';
import { listingsRouter } from './modules/listings/index.js';
import { listingSearchRouter, searchRouter } from './modules/search/index.js';
import { usersRouter } from './modules/users/index.js';
import { wantedAlertRouter } from './modules/wanted-alerts/index.js';
import { notificationRouter } from './modules/notifications/index.js';
import { chatRouter } from './modules/chat/index.js';
import { feedRouter } from './modules/feeds/index.js';
import { mediaRouter } from './modules/media/routes/media.route.js';
import { partnerRouter } from './modules/partners/index.js';
import { aiFeaturesRouter, assistantRouter, ragRouter } from './modules/ai/index.js';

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
