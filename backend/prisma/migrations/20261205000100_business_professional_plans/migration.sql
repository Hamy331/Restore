-- Chính sách người bán mới: gói Business (Miễn phí / Basic / Growing / Pro) áp dụng mọi ngành,
-- Shop Professional tính phí riêng, giá dịch vụ theo nhóm ngành và hạn mức theo nhóm mặt hàng.
-- Mọi giá và thông số dưới đây là giá trị khởi tạo; admin sửa được sau.

-- CreateEnum
CREATE TYPE "ServiceCode" AS ENUM ('EXTRA_LISTING', 'BUMP_1D', 'BUMP_3D', 'BUMP_7D', 'SPOTLIGHT_1D', 'SPOTLIGHT_EXTEND_1D', 'SPOTLIGHT_EXTEND_3D', 'SPOTLIGHT_EXTEND_7D', 'DISPLAY_30D', 'DISPLAY_60D');

-- DropForeignKey
ALTER TABLE "StoreSubscription" DROP CONSTRAINT "StoreSubscription_categoryId_fkey";
ALTER TABLE "StoreOrder" DROP CONSTRAINT "StoreOrder_categoryId_fkey";

-- AlterTable
ALTER TABLE "Category" ADD COLUMN "pricingGroupId" TEXT;

ALTER TABLE "StorePackage" ADD COLUMN "active" BOOLEAN NOT NULL DEFAULT true,
ADD COLUMN "extraListingDiscountPercent" INTEGER NOT NULL DEFAULT 0,
ADD COLUMN "quotaMultiplierPercent" INTEGER NOT NULL DEFAULT 100,
ADD COLUMN "spotlightDiscountPercent" INTEGER NOT NULL DEFAULT 0,
ADD COLUMN "yearlyPrice" DECIMAL(65,30) NOT NULL DEFAULT 0;

ALTER TABLE "StoreSubscription" ADD COLUMN "periodMonths" INTEGER NOT NULL DEFAULT 1,
ALTER COLUMN "categoryId" DROP NOT NULL;

ALTER TABLE "StoreOrder" ADD COLUMN "discountPercent" INTEGER NOT NULL DEFAULT 0,
ADD COLUMN "periodMonths" INTEGER NOT NULL DEFAULT 1,
ALTER COLUMN "categoryId" DROP NOT NULL;

-- CreateTable
CREATE TABLE "PricingGroup" (
    "id" TEXT NOT NULL,
    "name" TEXT NOT NULL,
    "sortOrder" INTEGER NOT NULL DEFAULT 0,

    CONSTRAINT "PricingGroup_pkey" PRIMARY KEY ("id")
);

CREATE TABLE "ServicePrice" (
    "service" "ServiceCode" NOT NULL,
    "pricingGroupId" TEXT NOT NULL,
    "price" DECIMAL(65,30) NOT NULL,
    "active" BOOLEAN NOT NULL DEFAULT true,
    "updatedAt" TIMESTAMP(3) NOT NULL,

    CONSTRAINT "ServicePrice_pkey" PRIMARY KEY ("service","pricingGroupId")
);

CREATE TABLE "QuotaGroup" (
    "id" TEXT NOT NULL,
    "name" TEXT NOT NULL,
    "baseLimit" INTEGER NOT NULL,
    "cycleMonths" INTEGER NOT NULL DEFAULT 1,
    "sortOrder" INTEGER NOT NULL DEFAULT 0,

    CONSTRAINT "QuotaGroup_pkey" PRIMARY KEY ("id")
);

CREATE TABLE "QuotaGroupMember" (
    "id" TEXT NOT NULL,
    "groupId" TEXT NOT NULL,
    "subcategoryId" TEXT NOT NULL,
    "attributeKey" TEXT NOT NULL DEFAULT '',
    "attributeValue" TEXT NOT NULL DEFAULT '',

    CONSTRAINT "QuotaGroupMember_pkey" PRIMARY KEY ("id")
);

CREATE TABLE "ProfessionalConfig" (
    "id" TEXT NOT NULL DEFAULT 'default',
    "monthlyPrice" DECIMAL(65,30) NOT NULL,
    "minMonths" INTEGER NOT NULL DEFAULT 3,
    "trialDays" INTEGER NOT NULL DEFAULT 30,
    "businessDiscountPercent" INTEGER NOT NULL DEFAULT 0,
    "updatedAt" TIMESTAMP(3) NOT NULL,

    CONSTRAINT "ProfessionalConfig_pkey" PRIMARY KEY ("id")
);

CREATE TABLE "ProfessionalSubscription" (
    "id" TEXT NOT NULL,
    "userId" TEXT NOT NULL,
    "trialStartsAt" TIMESTAMP(3),
    "trialEndsAt" TIMESTAMP(3),
    "paidUntil" TIMESTAMP(3),
    "createdAt" TIMESTAMP(3) NOT NULL DEFAULT CURRENT_TIMESTAMP,
    "updatedAt" TIMESTAMP(3) NOT NULL,

    CONSTRAINT "ProfessionalSubscription_pkey" PRIMARY KEY ("id")
);

CREATE TABLE "ProfessionalOrder" (
    "id" TEXT NOT NULL,
    "userId" TEXT NOT NULL,
    "months" INTEGER NOT NULL,
    "monthlyPrice" DECIMAL(65,30) NOT NULL,
    "amount" DECIMAL(65,30) NOT NULL,
    "startsAt" TIMESTAMP(3) NOT NULL,
    "endsAt" TIMESTAMP(3) NOT NULL,
    "status" "PurchaseStatus" NOT NULL DEFAULT 'PENDING',
    "createdAt" TIMESTAMP(3) NOT NULL DEFAULT CURRENT_TIMESTAMP,
    "decidedAt" TIMESTAMP(3),

    CONSTRAINT "ProfessionalOrder_pkey" PRIMARY KEY ("id")
);

-- CreateIndex
CREATE INDEX "QuotaGroupMember_groupId_idx" ON "QuotaGroupMember"("groupId");
CREATE UNIQUE INDEX "QuotaGroupMember_subcategoryId_attributeKey_attributeValue_key" ON "QuotaGroupMember"("subcategoryId", "attributeKey", "attributeValue");
CREATE UNIQUE INDEX "ProfessionalSubscription_userId_key" ON "ProfessionalSubscription"("userId");
CREATE INDEX "ProfessionalSubscription_paidUntil_idx" ON "ProfessionalSubscription"("paidUntil");
CREATE INDEX "ProfessionalSubscription_trialEndsAt_idx" ON "ProfessionalSubscription"("trialEndsAt");
CREATE INDEX "ProfessionalOrder_userId_status_idx" ON "ProfessionalOrder"("userId", "status");

-- AddForeignKey
ALTER TABLE "Category" ADD CONSTRAINT "Category_pricingGroupId_fkey" FOREIGN KEY ("pricingGroupId") REFERENCES "PricingGroup"("id") ON DELETE SET NULL ON UPDATE CASCADE;
ALTER TABLE "StoreSubscription" ADD CONSTRAINT "StoreSubscription_categoryId_fkey" FOREIGN KEY ("categoryId") REFERENCES "Category"("id") ON DELETE SET NULL ON UPDATE CASCADE;
ALTER TABLE "StoreOrder" ADD CONSTRAINT "StoreOrder_categoryId_fkey" FOREIGN KEY ("categoryId") REFERENCES "Category"("id") ON DELETE SET NULL ON UPDATE CASCADE;
ALTER TABLE "ServicePrice" ADD CONSTRAINT "ServicePrice_pricingGroupId_fkey" FOREIGN KEY ("pricingGroupId") REFERENCES "PricingGroup"("id") ON DELETE CASCADE ON UPDATE CASCADE;
ALTER TABLE "QuotaGroupMember" ADD CONSTRAINT "QuotaGroupMember_groupId_fkey" FOREIGN KEY ("groupId") REFERENCES "QuotaGroup"("id") ON DELETE CASCADE ON UPDATE CASCADE;
ALTER TABLE "ProfessionalSubscription" ADD CONSTRAINT "ProfessionalSubscription_userId_fkey" FOREIGN KEY ("userId") REFERENCES "User"("id") ON DELETE CASCADE ON UPDATE CASCADE;
ALTER TABLE "ProfessionalOrder" ADD CONSTRAINT "ProfessionalOrder_userId_fkey" FOREIGN KEY ("userId") REFERENCES "User"("id") ON DELETE CASCADE ON UPDATE CASCADE;

-- ===== Dữ liệu khởi tạo =====

-- Gói Business. freeDaysPercent = % thời hạn hiển thị cơ bản (Growing +10%, Pro +20%);
-- boostDiscountPercent = giảm Bump lẻ; extendDiscountPercent = giảm gia hạn hiển thị (dùng chung mức với Bump).
-- Gói không còn kèm lượt đẩy miễn phí và tự gia hạn.
UPDATE "StorePackage" SET "name" = 'Miễn phí', "monthlyPrice" = 0, "yearlyPrice" = 0, "quotaMultiplierPercent" = 100,
  "draftLimit" = 3, "extraListingDiscountPercent" = 0, "boostDiscountPercent" = 0, "spotlightDiscountPercent" = 0,
  "extendDiscountPercent" = 0, "freeDaysPercent" = 100, "monthlyPromotionQuota" = 0, "autoExtend" = false, "priorityLevel" = 0
WHERE "tier" = 'PERSONAL';
UPDATE "StorePackage" SET "name" = 'Basic', "monthlyPrice" = 49000, "yearlyPrice" = 490000, "quotaMultiplierPercent" = 150,
  "draftLimit" = 10, "extraListingDiscountPercent" = 5, "boostDiscountPercent" = 5, "spotlightDiscountPercent" = 5,
  "extendDiscountPercent" = 5, "freeDaysPercent" = 100, "monthlyPromotionQuota" = 0, "autoExtend" = false, "priorityLevel" = 1
WHERE "tier" = 'BASIC';
INSERT INTO "StorePackage" ("id", "tier", "name", "monthlyPrice", "yearlyPrice", "quotaMultiplierPercent", "dailyListingLimit",
  "activeListingLimit", "draftLimit", "monthlyPromotionQuota", "extraListingDiscountPercent", "boostDiscountPercent",
  "spotlightDiscountPercent", "extendDiscountPercent", "freeDaysPercent", "autoExtend", "priorityLevel")
VALUES ('growing', 'GROWING', 'Growing', 99000, 990000, 200, 20, 60, 20, 0, 7, 7, 7, 7, 110, false, 2)
ON CONFLICT DO NOTHING;
UPDATE "StorePackage" SET "name" = 'Pro', "monthlyPrice" = 179000, "yearlyPrice" = 1790000, "quotaMultiplierPercent" = 300,
  "draftLimit" = 30, "extraListingDiscountPercent" = 8, "boostDiscountPercent" = 8, "spotlightDiscountPercent" = 10,
  "extendDiscountPercent" = 8, "freeDaysPercent" = 120, "monthlyPromotionQuota" = 0, "autoExtend" = false, "priorityLevel" = 3
WHERE "tier" = 'PRO';

-- Gói Business áp dụng mọi ngành: bỏ gắn chuyên mục ở gói đang dùng (đơn cũ giữ lại để tra cứu)
UPDATE "StoreSubscription" SET "categoryId" = NULL;

-- Shop Professional: dùng thử 30 ngày, sau đó 99.000đ/tháng, trả trước tối thiểu 3 tháng, giảm 3% khi mua gói Business
INSERT INTO "ProfessionalConfig" ("id", "monthlyPrice", "minMonths", "trialDays", "businessDiscountPercent", "updatedAt")
VALUES ('default', 99000, 3, 30, 3, CURRENT_TIMESTAMP)
ON CONFLICT DO NOTHING;

-- Nhóm ngành tính giá
INSERT INTO "PricingGroup" ("id", "name", "sortOrder") VALUES
  ('vehicles', 'Xe cộ', 1),
  ('electronics', 'Điện tử – Điện lạnh', 2),
  ('other', 'Các ngành còn lại', 3)
ON CONFLICT DO NOTHING;

UPDATE "Category" SET "pricingGroupId" = CASE
  WHEN "id" = 'vehicles' THEN 'vehicles'
  WHEN "id" IN ('electronics', 'appliances') THEN 'electronics'
  ELSE 'other' END;

-- Thời hạn hiển thị cơ bản / số ngày tối đa sau gia hạn
UPDATE "Category" SET "displayDays" = 30, "maxDisplayDays" = 180 WHERE "id" = 'vehicles';
UPDATE "Category" SET "displayDays" = 45, "maxDisplayDays" = 180 WHERE "id" IN ('electronics', 'appliances');
UPDATE "Category" SET "displayDays" = 45, "maxDisplayDays" = 120 WHERE "id" NOT IN ('vehicles', 'electronics', 'appliances');

-- Giá dịch vụ cho 1 tin (VND), trước ưu đãi Business
INSERT INTO "ServicePrice" ("service", "pricingGroupId", "price", "updatedAt") VALUES
  ('EXTRA_LISTING', 'vehicles', 20000, CURRENT_TIMESTAMP), ('EXTRA_LISTING', 'electronics', 13000, CURRENT_TIMESTAMP), ('EXTRA_LISTING', 'other', 9000, CURRENT_TIMESTAMP),
  ('BUMP_1D', 'vehicles', 20000, CURRENT_TIMESTAMP), ('BUMP_1D', 'electronics', 13000, CURRENT_TIMESTAMP), ('BUMP_1D', 'other', 9000, CURRENT_TIMESTAMP),
  ('BUMP_3D', 'vehicles', 55000, CURRENT_TIMESTAMP), ('BUMP_3D', 'electronics', 35000, CURRENT_TIMESTAMP), ('BUMP_3D', 'other', 24000, CURRENT_TIMESTAMP),
  ('BUMP_7D', 'vehicles', 119000, CURRENT_TIMESTAMP), ('BUMP_7D', 'electronics', 78000, CURRENT_TIMESTAMP), ('BUMP_7D', 'other', 54000, CURRENT_TIMESTAMP),
  ('SPOTLIGHT_1D', 'vehicles', 50000, CURRENT_TIMESTAMP), ('SPOTLIGHT_1D', 'electronics', 25000, CURRENT_TIMESTAMP), ('SPOTLIGHT_1D', 'other', 20000, CURRENT_TIMESTAMP),
  ('SPOTLIGHT_EXTEND_1D', 'vehicles', 45000, CURRENT_TIMESTAMP), ('SPOTLIGHT_EXTEND_1D', 'electronics', 20000, CURRENT_TIMESTAMP), ('SPOTLIGHT_EXTEND_1D', 'other', 15000, CURRENT_TIMESTAMP),
  ('SPOTLIGHT_EXTEND_3D', 'vehicles', 125000, CURRENT_TIMESTAMP), ('SPOTLIGHT_EXTEND_3D', 'electronics', 55000, CURRENT_TIMESTAMP), ('SPOTLIGHT_EXTEND_3D', 'other', 40000, CURRENT_TIMESTAMP),
  ('SPOTLIGHT_EXTEND_7D', 'vehicles', 259000, CURRENT_TIMESTAMP), ('SPOTLIGHT_EXTEND_7D', 'electronics', 119000, CURRENT_TIMESTAMP), ('SPOTLIGHT_EXTEND_7D', 'other', 90000, CURRENT_TIMESTAMP),
  ('DISPLAY_30D', 'vehicles', 15000, CURRENT_TIMESTAMP), ('DISPLAY_30D', 'electronics', 12000, CURRENT_TIMESTAMP), ('DISPLAY_30D', 'other', 6000, CURRENT_TIMESTAMP),
  ('DISPLAY_60D', 'vehicles', 27000, CURRENT_TIMESTAMP), ('DISPLAY_60D', 'electronics', 21000, CURRENT_TIMESTAMP), ('DISPLAY_60D', 'other', 10000, CURRENT_TIMESTAMP)
ON CONFLICT DO NOTHING;

-- Nhóm hạn mức (hạn mức gốc của gói Miễn phí)
INSERT INTO "QuotaGroup" ("id", "name", "baseLimit", "cycleMonths", "sortOrder") VALUES
  ('vehicles-main', 'Ô tô · Xe máy · Xe tải và phương tiện khác', 1, 1, 1),
  ('bicycles', 'Xe đạp', 5, 1, 2),
  ('car-parts', 'Phụ tùng ô tô', 25, 1, 3),
  ('other-vehicle-parts', 'Phụ tùng xe máy · Phụ tùng xe còn lại', 12, 3, 4),
  ('phones', 'Điện thoại · Máy tính bảng · Thiết bị đeo', 2, 1, 5),
  ('computers', 'Laptop · Máy tính để bàn · Phụ kiện và linh kiện', 15, 1, 6),
  ('media-appliances', 'Máy ảnh và máy quay · Tivi và âm thanh · Điện lạnh', 10, 1, 7),
  ('live-pets', 'Thú cưng sống', 2, 1, 8),
  ('instruments-equipment', 'Nhạc cụ · Đồ chuyên dụng và giống nuôi trồng', 5, 1, 9),
  ('home-accessories', 'Nội thất và cây cảnh · Đồng hồ, nước hoa và phụ kiện thời trang', 10, 1, 10),
  ('office-gaming-pet-supplies', 'Đồ dùng văn phòng · Thiết bị chơi game · Phụ kiện, thức ăn và dịch vụ thú cưng', 15, 1, 11),
  ('hobbies-fashion', 'Sách · Thể thao · Sưu tầm · Sở thích khác · Quần áo · Giày dép · Túi xách · Mẹ và bé', 20, 1, 12)
ON CONFLICT DO NOTHING;

-- Danh mục con trong từng nhóm. Phụ tùng ô tô khớp riêng theo thuộc tính part_type = car,
-- các loại phụ tùng khác rơi vào dòng chung của phu-tung-xe.
INSERT INTO "QuotaGroupMember" ("id", "groupId", "subcategoryId", "attributeKey", "attributeValue")
SELECT gen_random_uuid()::text, m."groupId", m."subcategoryId", m."attributeKey", m."attributeValue"
FROM (VALUES
  ('vehicles-main', 'o-to', '', ''), ('vehicles-main', 'xe-may', '', ''), ('vehicles-main', 'xe-tai', '', ''), ('vehicles-main', 'phuong-tien-khac', '', ''),
  ('bicycles', 'xe-dap', '', ''),
  ('car-parts', 'phu-tung-xe', 'part_type', 'car'),
  ('other-vehicle-parts', 'phu-tung-xe', '', ''),
  ('phones', 'dien-thoai', '', ''), ('phones', 'may-tinh-bang', '', ''), ('phones', 'thiet-bi-deo', '', ''),
  ('computers', 'laptop', '', ''), ('computers', 'may-tinh-de-ban', '', ''), ('computers', 'phu-kien', '', ''), ('computers', 'linh-kien', '', ''),
  ('media-appliances', 'may-anh', '', ''), ('media-appliances', 'tivi-am-thanh', '', ''),
  ('media-appliances', 'tu-lanh', '', ''), ('media-appliances', 'may-lanh', '', ''), ('media-appliances', 'may-giat', '', ''),
  ('live-pets', 'ga', '', ''), ('live-pets', 'cho', '', ''), ('live-pets', 'chim', '', ''), ('live-pets', 'meo', '', ''), ('live-pets', 'thu-cung-khac', '', ''),
  ('instruments-equipment', 'nhac-cu', '', ''), ('instruments-equipment', 'do-chuyen-dung', '', ''),
  ('home-accessories', 'ban-ghe', '', ''), ('home-accessories', 'tu-ke', '', ''), ('home-accessories', 'giuong-nem', '', ''),
  ('home-accessories', 'bep-do-dien', '', ''), ('home-accessories', 'dung-cu-bep', '', ''), ('home-accessories', 'quat', '', ''),
  ('home-accessories', 'den', '', ''), ('home-accessories', 'cay-canh-trang-tri', '', ''), ('home-accessories', 'thiet-bi-ve-sinh', '', ''),
  ('home-accessories', 'gia-dung-khac', '', ''),
  ('home-accessories', 'dong-ho', '', ''), ('home-accessories', 'nuoc-hoa', '', ''), ('home-accessories', 'phu-kien-thoi-trang', '', ''),
  ('office-gaming-pet-supplies', 'do-dung-van-phong', '', ''), ('office-gaming-pet-supplies', 'thiet-bi-game', '', ''),
  ('office-gaming-pet-supplies', 'phu-kien-thuc-an', '', ''),
  ('hobbies-fashion', 'sach', '', ''), ('hobbies-fashion', 'the-thao-da-ngoai', '', ''), ('hobbies-fashion', 'do-suu-tam', '', ''),
  ('hobbies-fashion', 'so-thich-khac', '', ''), ('hobbies-fashion', 'quan-ao', '', ''), ('hobbies-fashion', 'giay-dep', '', ''),
  ('hobbies-fashion', 'tui-xach', '', ''), ('hobbies-fashion', 'me-va-be', '', '')
) AS m("groupId", "subcategoryId", "attributeKey", "attributeValue")
ON CONFLICT DO NOTHING;
