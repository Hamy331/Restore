-- Tự gia hạn gói Business và gói kỳ sau (hạ / đổi gói khi hết hạn).
-- Gói đã mua trước đây không tự trừ xu: người bán chưa chọn tự gia hạn. Gói mua từ nay mặc định bật.
ALTER TABLE "StoreSubscription"
  ADD COLUMN "autoRenew" BOOLEAN NOT NULL DEFAULT false,
  ADD COLUMN "nextPackageId" TEXT,
  ADD COLUMN "nextPeriodMonths" INTEGER;

ALTER TABLE "StoreSubscription" ALTER COLUMN "autoRenew" SET DEFAULT true;
