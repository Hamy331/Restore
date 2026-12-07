-- Bảng giá người bán mới
-- * 1 xu = 1 đ (trước đây 1 xu = 1.000 đ): số dư, sổ cái, xu đang giữ, xu đã trả và giá poster nhân 1.000,
--   gói nạp xu không còn xu tặng (20.000 đ được 20.000 xu)
-- * Professional 59.000 xu/tháng, trả trước 1-12 tháng; giảm khi mua gói Business: Professional 7%, Đối tác 10%
-- * Gói Business: một mức giảm cho mọi dịch vụ lẻ (0 / 5 / 7 / 10%), thời hạn hiển thị ban đầu 60 / 60 / 66 / 72 ngày
--   cho mọi chuyên mục; bỏ giới hạn tin mỗi ngày và lượt đẩy tin tặng
-- * Gia hạn hiển thị chỉ còn mốc 15 / 30 ngày (DISPLAY_15D thay DISPLAY_60D), không còn trần số ngày theo chuyên mục
-- * Đối tác cần gói Business trả phí: Đối tác đã duyệt chưa có gói trả phí còn hạn được tặng Basic 1 tháng
-- * Bỏ video của tin đăng; video chuyển sang bài Feed

-- Gia hạn hiển thị: bỏ mốc 60 ngày trước khi đổi enum
DELETE FROM "ServicePrice" WHERE "service" = 'DISPLAY_60D';

-- AlterEnum
BEGIN;
CREATE TYPE "ServiceCode_new" AS ENUM ('EXTRA_LISTING', 'BUMP_1D', 'BUMP_3D', 'BUMP_7D', 'SPOTLIGHT_1D', 'SPOTLIGHT_EXTEND_1D', 'SPOTLIGHT_EXTEND_3D', 'SPOTLIGHT_EXTEND_7D', 'DISPLAY_15D', 'DISPLAY_30D');
ALTER TABLE "ServicePrice" ALTER COLUMN "service" TYPE "ServiceCode_new" USING ("service"::text::"ServiceCode_new");
ALTER TYPE "ServiceCode" RENAME TO "ServiceCode_old";
ALTER TYPE "ServiceCode_new" RENAME TO "ServiceCode";
DROP TYPE "ServiceCode_old";
COMMIT;

-- Giá dịch vụ lẻ theo nhóm ngành (VND), trước ưu đãi Business
INSERT INTO "ServicePrice" ("service", "pricingGroupId", "price", "active", "updatedAt")
SELECT v.service::"ServiceCode", v.grp, v.price, true, CURRENT_TIMESTAMP
FROM (VALUES
  ('EXTRA_LISTING', 'vehicles', 20000), ('EXTRA_LISTING', 'electronics', 13000), ('EXTRA_LISTING', 'other', 9000),
  ('BUMP_1D', 'vehicles', 20000), ('BUMP_1D', 'electronics', 13000), ('BUMP_1D', 'other', 9000),
  ('BUMP_3D', 'vehicles', 55000), ('BUMP_3D', 'electronics', 35000), ('BUMP_3D', 'other', 24000),
  ('BUMP_7D', 'vehicles', 119000), ('BUMP_7D', 'electronics', 78000), ('BUMP_7D', 'other', 54000),
  ('SPOTLIGHT_1D', 'vehicles', 50000), ('SPOTLIGHT_1D', 'electronics', 25000), ('SPOTLIGHT_1D', 'other', 20000),
  ('SPOTLIGHT_EXTEND_1D', 'vehicles', 45000), ('SPOTLIGHT_EXTEND_1D', 'electronics', 20000), ('SPOTLIGHT_EXTEND_1D', 'other', 15000),
  ('SPOTLIGHT_EXTEND_3D', 'vehicles', 125000), ('SPOTLIGHT_EXTEND_3D', 'electronics', 55000), ('SPOTLIGHT_EXTEND_3D', 'other', 40000),
  ('SPOTLIGHT_EXTEND_7D', 'vehicles', 259000), ('SPOTLIGHT_EXTEND_7D', 'electronics', 119000), ('SPOTLIGHT_EXTEND_7D', 'other', 90000),
  ('DISPLAY_15D', 'vehicles', 9000), ('DISPLAY_15D', 'electronics', 7000), ('DISPLAY_15D', 'other', 4000),
  ('DISPLAY_30D', 'vehicles', 15000), ('DISPLAY_30D', 'electronics', 12000), ('DISPLAY_30D', 'other', 6000)
) AS v(service, grp, price)
JOIN "PricingGroup" g ON g.id = v.grp
ON CONFLICT ("service", "pricingGroupId") DO UPDATE SET "price" = EXCLUDED."price", "active" = true, "updatedAt" = CURRENT_TIMESTAMP;

-- DropForeignKey
ALTER TABLE "ListingVideoUpload" DROP CONSTRAINT "ListingVideoUpload_ownerId_fkey";

-- AlterTable
ALTER TABLE "ListingRevision" DROP COLUMN "videoUrl";

-- AlterTable
ALTER TABLE "Listing" DROP COLUMN "videoUrl";

-- AlterTable
ALTER TABLE "Category" DROP COLUMN "displayDays",
DROP COLUMN "maxDisplayDays";

-- AlterTable
ALTER TABLE "StorePackage" DROP COLUMN "boostDiscountPercent",
DROP COLUMN "dailyListingLimit",
DROP COLUMN "extendDiscountPercent",
DROP COLUMN "extraListingDiscountPercent",
DROP COLUMN "freeDaysPercent",
DROP COLUMN "monthlyPromotionQuota",
DROP COLUMN "spotlightDiscountPercent",
ADD COLUMN     "displayDays" INTEGER NOT NULL DEFAULT 60,
ADD COLUMN     "serviceDiscountPercent" INTEGER NOT NULL DEFAULT 0;

-- Gói Business theo bảng giá mới
UPDATE "StorePackage" p SET
  "monthlyPrice" = v.monthly, "yearlyPrice" = v.yearly, "quotaMultiplierPercent" = v.multiplier,
  "draftLimit" = v.drafts, "displayDays" = v.days, "serviceDiscountPercent" = v.discount
FROM (VALUES
  ('PERSONAL', 0, 0, 100, 3, 60, 0),
  ('BASIC', 49000, 490000, 150, 10, 60, 5),
  ('GROWING', 99000, 990000, 200, 20, 66, 7),
  ('PRO', 179000, 1790000, 300, 30, 72, 10)
) AS v(tier, monthly, yearly, multiplier, drafts, days, discount)
WHERE p.tier::text = v.tier;

-- AlterTable
ALTER TABLE "FeedPost" ADD COLUMN     "videoUrl" TEXT;

-- AlterTable
ALTER TABLE "ProfessionalConfig" ADD COLUMN     "partnerBusinessDiscountPercent" INTEGER NOT NULL DEFAULT 10,
ALTER COLUMN "minMonths" SET DEFAULT 1,
ALTER COLUMN "businessDiscountPercent" SET DEFAULT 7,
ALTER COLUMN "posterPrice3d" SET DEFAULT 150000,
ALTER COLUMN "posterPrice7d" SET DEFAULT 315000,
ALTER COLUMN "posterPrice14d" SET DEFAULT 560000;

UPDATE "ProfessionalConfig" SET
  "monthlyPrice" = 59000, "minMonths" = 1, "businessDiscountPercent" = 7, "partnerBusinessDiscountPercent" = 10,
  "posterPrice3d" = "posterPrice3d" * 1000, "posterPrice7d" = "posterPrice7d" * 1000, "posterPrice14d" = "posterPrice14d" * 1000;

-- DropTable (file video cũ trên storage không còn được phục vụ)
DROP TABLE "ListingVideoUpload";

-- CreateTable
CREATE TABLE "FeedVideoUpload" (
    "url" TEXT NOT NULL,
    "ownerId" TEXT NOT NULL,
    "bytes" INTEGER NOT NULL,
    "durationSeconds" DOUBLE PRECISION NOT NULL,
    "createdAt" TIMESTAMP(3) NOT NULL DEFAULT CURRENT_TIMESTAMP,

    CONSTRAINT "FeedVideoUpload_pkey" PRIMARY KEY ("url")
);

-- CreateIndex
CREATE INDEX "FeedVideoUpload_ownerId_createdAt_idx" ON "FeedVideoUpload"("ownerId", "createdAt");

-- AddForeignKey
ALTER TABLE "FeedVideoUpload" ADD CONSTRAINT "FeedVideoUpload_ownerId_fkey" FOREIGN KEY ("ownerId") REFERENCES "User"("id") ON DELETE CASCADE ON UPDATE CASCADE;

-- 1 xu = 1 đ: giữ nguyên giá trị tiền của mọi số xu đã có
UPDATE "CreditTransaction" SET "amount" = "amount" * 1000;
UPDATE "CreditHold" SET "amount" = "amount" * 1000, "bonusAmount" = "bonusAmount" * 1000, "paidAmount" = "paidAmount" * 1000;
UPDATE "CreditTopupOrder" SET "credits" = "credits" * 1000, "bonusCredits" = "bonusCredits" * 1000;
UPDATE "Listing" SET "paidCredits" = "paidCredits" * 1000;
UPDATE "Promotion" SET "credits" = "credits" * 1000;
UPDATE "PartnerPoster" SET "priceCredits" = "priceCredits" * 1000;
-- Đơn Professional lưu số xu đã trả
UPDATE "ProfessionalOrder" SET "amount" = "amount" * 1000;
-- Gói nạp xu: nạp bao nhiêu đồng được bấy nhiêu xu, không có xu tặng
UPDATE "CreditPackage" SET "credits" = "priceVnd", "bonusCredits" = 0;

-- Đối tác đã duyệt chưa có gói Business trả phí còn hạn: tặng Basic 1 tháng (30 ngày) từ hôm nay
WITH lacking AS (
  SELECT pa."userId" FROM "PartnerApplication" pa
  WHERE pa.status = 'APPROVED' AND NOT EXISTS (
    SELECT 1 FROM "StoreSubscription" s JOIN "StorePackage" p ON p.id = s."packageId"
    WHERE s."userId" = pa."userId" AND p.tier <> 'PERSONAL' AND s."startsAt" <= CURRENT_TIMESTAMP AND s."endsAt" > CURRENT_TIMESTAMP)
), basic AS (SELECT id FROM "StorePackage" WHERE tier = 'BASIC'),
granted AS (
  INSERT INTO "StoreSubscription" ("id", "userId", "packageId", "periodMonths", "startsAt", "endsAt", "updatedAt")
  SELECT gen_random_uuid()::text, l."userId", b.id, 1, CURRENT_TIMESTAMP, CURRENT_TIMESTAMP + interval '30 days', CURRENT_TIMESTAMP
  FROM lacking l CROSS JOIN basic b
  ON CONFLICT ("userId") DO UPDATE SET "packageId" = EXCLUDED."packageId", "periodMonths" = 1,
    "startsAt" = EXCLUDED."startsAt", "endsAt" = EXCLUDED."endsAt", "updatedAt" = CURRENT_TIMESTAMP
  RETURNING "userId", "packageId"
)
INSERT INTO "StoreOrder" ("id", "userId", "packageId", "periodMonths", "discountPercent", "amount", "status", "createdAt", "decidedAt")
SELECT gen_random_uuid()::text, g."userId", g."packageId", 1, 100, 0, 'CONFIRMED', CURRENT_TIMESTAMP, CURRENT_TIMESTAMP FROM granted g;
