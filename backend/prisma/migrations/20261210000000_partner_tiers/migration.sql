-- Bỏ trang shop: người bán Professional chỉ có nhãn và ảnh bìa trên trang cá nhân, Đối tác là hồ sơ giấy phép kinh doanh
-- gắn với tài khoản, poster quảng cáo do Đối tác thuê theo gói ngày bằng xu.
-- * Shop.coverUrl chuyển sang User.coverUrl
-- * Professional bỏ dùng thử: số ngày dùng thử còn lại cộng vào paidUntil
-- * Shop đã xác minh (kể cả xác minh trực tiếp, không có hồ sơ) thành Đối tác đã duyệt, chính sách mặc định
--   bảo hành 3 tháng, đổi trả 7 ngày; hồ sơ xác minh đang chờ / bị từ chối giữ nguyên trạng thái
-- * ShopBanner chuyển sang PartnerPoster của chủ shop (poster cũ không tính xu)
-- * Nhật ký duyệt poster đổi tên hành động để vẫn tính được lượt bị từ chối gần đây

-- CreateEnum
CREATE TYPE "PartnerStatus" AS ENUM ('PENDING', 'APPROVED', 'REJECTED', 'EXPIRED');

-- CreateEnum
CREATE TYPE "PosterStatus" AS ENUM ('PENDING', 'APPROVED', 'REJECTED', 'STOPPED');

-- CreateEnum
CREATE TYPE "PosterRejectReason" AS ENUM ('WRONG_SIZE', 'MISLEADING_PRICE', 'BRAND_MISUSE', 'PROHIBITED', 'TOO_MUCH_TEXT', 'OTHER');

-- AlterTable
ALTER TABLE "User" ADD COLUMN     "coverUrl" TEXT;

UPDATE "User" u SET "coverUrl" = s."coverUrl"
FROM "Shop" s WHERE s."ownerId" = u.id AND s."coverUrl" IS NOT NULL;

-- AlterTable
ALTER TABLE "ProfessionalConfig" DROP COLUMN "trialDays",
ADD COLUMN     "posterHomeSlots" INTEGER NOT NULL DEFAULT 5,
ADD COLUMN     "posterPrice14d" INTEGER NOT NULL DEFAULT 560,
ADD COLUMN     "posterPrice3d" INTEGER NOT NULL DEFAULT 150,
ADD COLUMN     "posterPrice7d" INTEGER NOT NULL DEFAULT 315;

-- Dùng thử còn hạn thành hạn trả phí (lấy hạn muộn hơn)
UPDATE "ProfessionalSubscription"
SET "paidUntil" = GREATEST(COALESCE("paidUntil", "trialEndsAt"), "trialEndsAt")
WHERE "trialEndsAt" IS NOT NULL;

-- DropIndex
DROP INDEX "ProfessionalSubscription_trialEndsAt_idx";

-- AlterTable
ALTER TABLE "ProfessionalSubscription" DROP COLUMN "trialEndsAt",
DROP COLUMN "trialStartsAt",
ADD COLUMN     "termsAcceptedAt" TIMESTAMP(3),
ADD COLUMN     "termsVersion" TEXT;

-- CreateTable
CREATE TABLE "PartnerApplication" (
    "id" TEXT NOT NULL,
    "userId" TEXT NOT NULL,
    "status" "PartnerStatus" NOT NULL DEFAULT 'PENDING',
    "businessName" TEXT NOT NULL,
    "taxCode" TEXT NOT NULL,
    "documentUrls" TEXT[],
    "warrantyMonths" INTEGER NOT NULL,
    "returnDays" INTEGER NOT NULL,
    "termsVersion" TEXT NOT NULL,
    "submittedAt" TIMESTAMP(3) NOT NULL DEFAULT CURRENT_TIMESTAMP,
    "reviewedAt" TIMESTAMP(3),
    "reviewedById" TEXT,
    "rejectNote" TEXT,
    "approvedAt" TIMESTAMP(3),
    "createdAt" TIMESTAMP(3) NOT NULL DEFAULT CURRENT_TIMESTAMP,
    "updatedAt" TIMESTAMP(3) NOT NULL,

    CONSTRAINT "PartnerApplication_pkey" PRIMARY KEY ("id")
);

-- CreateTable
CREATE TABLE "PartnerPoster" (
    "id" TEXT NOT NULL,
    "userId" TEXT NOT NULL,
    "title" TEXT NOT NULL,
    "imageUrl" TEXT NOT NULL,
    "startsAt" TIMESTAMP(3) NOT NULL,
    "endsAt" TIMESTAMP(3) NOT NULL,
    "days" INTEGER NOT NULL,
    "priceCredits" INTEGER NOT NULL DEFAULT 0,
    "holdId" TEXT,
    "status" "PosterStatus" NOT NULL DEFAULT 'PENDING',
    "listingId" TEXT,
    "rejectReason" "PosterRejectReason",
    "rejectNote" TEXT,
    "reviewedAt" TIMESTAMP(3),
    "reviewedById" TEXT,
    "createdAt" TIMESTAMP(3) NOT NULL DEFAULT CURRENT_TIMESTAMP,
    "updatedAt" TIMESTAMP(3) NOT NULL DEFAULT CURRENT_TIMESTAMP,

    CONSTRAINT "PartnerPoster_pkey" PRIMARY KEY ("id")
);

-- Shop đã xác minh: Đối tác đã duyệt (lấy hồ sơ giấy phép nếu có)
INSERT INTO "PartnerApplication" ("id", "userId", "status", "businessName", "taxCode", "documentUrls", "warrantyMonths",
  "returnDays", "termsVersion", "submittedAt", "reviewedAt", "reviewedById", "rejectNote", "approvedAt", "createdAt", "updatedAt")
SELECT COALESCE(v.id, s.id), s."ownerId", 'APPROVED', COALESCE(v."businessName", NULLIF(s.name, ''), u."fullName"),
  COALESCE(v."taxCode", '0000000000'), COALESCE(v."documentUrls", ARRAY[]::TEXT[]), 3, 7, '2026-12-partner',
  COALESCE(v."submittedAt", s."verifiedAt", s."createdAt"), COALESCE(v."reviewedAt", s."verifiedAt"), v."reviewedById", NULL,
  COALESCE(s."verifiedAt", v."reviewedAt", s."createdAt"), s."createdAt", CURRENT_TIMESTAMP
FROM "Shop" s
JOIN "User" u ON u.id = s."ownerId"
LEFT JOIN "ShopVerification" v ON v."shopId" = s.id
WHERE s."verificationType" IS NOT NULL;

-- Hồ sơ đang chờ / bị từ chối của shop chưa xác minh: giữ nguyên trạng thái
INSERT INTO "PartnerApplication" ("id", "userId", "status", "businessName", "taxCode", "documentUrls", "warrantyMonths",
  "returnDays", "termsVersion", "submittedAt", "reviewedAt", "reviewedById", "rejectNote", "approvedAt", "createdAt", "updatedAt")
SELECT v.id, s."ownerId", v.status::text::"PartnerStatus", v."businessName", v."taxCode", v."documentUrls", 3, 7, '2026-12-partner',
  v."submittedAt", v."reviewedAt", v."reviewedById", v."rejectNote", NULL, v."submittedAt", CURRENT_TIMESTAMP
FROM "ShopVerification" v
JOIN "Shop" s ON s.id = v."shopId"
WHERE s."verificationType" IS NULL AND v.status IN ('PENDING', 'REJECTED');

-- Poster của shop thành poster của chủ shop
INSERT INTO "PartnerPoster" ("id", "userId", "title", "imageUrl", "startsAt", "endsAt", "days", "priceCredits", "holdId", "status",
  "listingId", "rejectReason", "rejectNote", "reviewedAt", "reviewedById", "createdAt", "updatedAt")
SELECT b.id, s."ownerId", b.title, b."imageUrl", t.starts, t.ends,
  GREATEST(1, ROUND(EXTRACT(EPOCH FROM (t.ends - t.starts)) / 86400))::INTEGER, 0, NULL, b.status::text::"PosterStatus",
  b."listingId", b."rejectReason"::text::"PosterRejectReason", b."rejectNote", b."reviewedAt", b."reviewedById", b."createdAt", b."updatedAt"
FROM "ShopBanner" b
JOIN "Shop" s ON s.id = b."shopId"
CROSS JOIN LATERAL (
  SELECT COALESCE(b."startsAt", b."createdAt") AS starts,
    COALESCE(b."endsAt", COALESCE(b."startsAt", b."createdAt") + INTERVAL '3 days') AS ends
) t;

UPDATE "AdminAudit" SET action = 'POSTER_REJECT', "targetType" = 'PartnerPoster' WHERE action = 'SHOP_POSTER_REJECT';
UPDATE "AdminAudit" SET action = 'POSTER_APPROVE', "targetType" = 'PartnerPoster' WHERE action = 'SHOP_POSTER_APPROVE';

-- DropForeignKey
ALTER TABLE "Shop" DROP CONSTRAINT "Shop_ownerId_fkey";

-- DropForeignKey
ALTER TABLE "ShopVerification" DROP CONSTRAINT "ShopVerification_shopId_fkey";

-- DropForeignKey
ALTER TABLE "ShopVerification" DROP CONSTRAINT "ShopVerification_reviewedById_fkey";

-- DropForeignKey
ALTER TABLE "ShopBanner" DROP CONSTRAINT "ShopBanner_shopId_fkey";

-- DropForeignKey
ALTER TABLE "ShopBanner" DROP CONSTRAINT "ShopBanner_listingId_fkey";

-- DropForeignKey
ALTER TABLE "ShopBanner" DROP CONSTRAINT "ShopBanner_reviewedById_fkey";

-- DropTable
DROP TABLE "ShopBanner";

-- DropTable
DROP TABLE "ShopVerification";

-- DropTable
DROP TABLE "Shop";

-- DropEnum
DROP TYPE "ShopVerificationType";

-- DropEnum
DROP TYPE "ShopBannerStatus";

-- DropEnum
DROP TYPE "ShopBannerRejectReason";

-- DropEnum
DROP TYPE "ShopStatus";

-- CreateIndex
CREATE UNIQUE INDEX "PartnerApplication_userId_key" ON "PartnerApplication"("userId");

-- CreateIndex
CREATE INDEX "PartnerApplication_status_submittedAt_idx" ON "PartnerApplication"("status", "submittedAt");

-- CreateIndex
CREATE INDEX "PartnerApplication_status_approvedAt_idx" ON "PartnerApplication"("status", "approvedAt");

-- CreateIndex
CREATE UNIQUE INDEX "PartnerPoster_holdId_key" ON "PartnerPoster"("holdId");

-- CreateIndex
CREATE INDEX "PartnerPoster_userId_status_idx" ON "PartnerPoster"("userId", "status");

-- CreateIndex
CREATE INDEX "PartnerPoster_status_startsAt_endsAt_idx" ON "PartnerPoster"("status", "startsAt", "endsAt");

-- AddForeignKey
ALTER TABLE "PartnerApplication" ADD CONSTRAINT "PartnerApplication_userId_fkey" FOREIGN KEY ("userId") REFERENCES "User"("id") ON DELETE CASCADE ON UPDATE CASCADE;

-- AddForeignKey
ALTER TABLE "PartnerApplication" ADD CONSTRAINT "PartnerApplication_reviewedById_fkey" FOREIGN KEY ("reviewedById") REFERENCES "User"("id") ON DELETE SET NULL ON UPDATE CASCADE;

-- AddForeignKey
ALTER TABLE "PartnerPoster" ADD CONSTRAINT "PartnerPoster_userId_fkey" FOREIGN KEY ("userId") REFERENCES "User"("id") ON DELETE CASCADE ON UPDATE CASCADE;

-- AddForeignKey
ALTER TABLE "PartnerPoster" ADD CONSTRAINT "PartnerPoster_holdId_fkey" FOREIGN KEY ("holdId") REFERENCES "CreditHold"("id") ON DELETE SET NULL ON UPDATE CASCADE;

-- AddForeignKey
ALTER TABLE "PartnerPoster" ADD CONSTRAINT "PartnerPoster_listingId_fkey" FOREIGN KEY ("listingId") REFERENCES "Listing"("id") ON DELETE SET NULL ON UPDATE CASCADE;

-- AddForeignKey
ALTER TABLE "PartnerPoster" ADD CONSTRAINT "PartnerPoster_reviewedById_fkey" FOREIGN KEY ("reviewedById") REFERENCES "User"("id") ON DELETE SET NULL ON UPDATE CASCADE;
