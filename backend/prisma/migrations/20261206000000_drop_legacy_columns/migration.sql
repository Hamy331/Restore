-- Bỏ các cột cũ không còn code đọc / ghi:
-- * User.legacyRating*: điểm đánh giá trước khi có TradeReview (chỉ seed demo còn ghi)
-- * AiKnowledgeChunk.embedding: vector cũ, vector giờ chỉ lưu ở Qdrant
-- * StoreSubscription / StoreOrder.categoryId: gói theo chuyên mục cũ, gói Business luôn để trống
ALTER TABLE "User" DROP COLUMN "legacyRatingCount",
                   DROP COLUMN "legacyRatingAverage";

ALTER TABLE "AiKnowledgeChunk" DROP COLUMN "embedding";

ALTER TABLE "StoreSubscription" DROP CONSTRAINT "StoreSubscription_categoryId_fkey";
ALTER TABLE "StoreSubscription" DROP COLUMN "categoryId";

ALTER TABLE "StoreOrder" DROP CONSTRAINT "StoreOrder_categoryId_fkey";
ALTER TABLE "StoreOrder" DROP COLUMN "categoryId";
