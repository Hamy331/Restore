-- Bỏ cổng ZaloPay: nạp xu chỉ còn VietQR. Xoá các đơn ZaloPay đã tạo trong sandbox.
-- Giữ bút toán xu và sự kiện SePay. Khoá ngoại topupOrderId tự về NULL (ON DELETE SET NULL).
BEGIN;

DELETE FROM "CreditTopupOrder" WHERE "method" = 'ZALOPAY';

DROP INDEX IF EXISTS "CreditTopupOrder_providerRef_key";
ALTER TABLE "CreditTopupOrder" DROP COLUMN "providerRef", DROP COLUMN "payUrl";

ALTER TYPE "CreditPayMethod" RENAME TO "CreditPayMethod_old";
CREATE TYPE "CreditPayMethod" AS ENUM ('VNPAY', 'VIETQR');
ALTER TABLE "CreditTopupOrder"
  ALTER COLUMN "method" TYPE "CreditPayMethod" USING ("method"::text::"CreditPayMethod");
DROP TYPE "CreditPayMethod_old";

COMMIT;
