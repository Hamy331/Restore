-- Trả gói Business bằng QR: đơn nạp không gắn gói nạp xu mà gắn gói Business cần kích hoạt
ALTER TABLE "CreditTopupOrder" ALTER COLUMN "packageId" DROP NOT NULL;
ALTER TABLE "CreditTopupOrder" ADD COLUMN "planPackageId" TEXT;
ALTER TABLE "CreditTopupOrder" ADD COLUMN "planPeriodMonths" INTEGER;
ALTER TABLE "CreditTopupOrder" ADD COLUMN "planAutoRenew" BOOLEAN NOT NULL DEFAULT false;
