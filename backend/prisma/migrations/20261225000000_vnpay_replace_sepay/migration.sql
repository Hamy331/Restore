-- Thanh toán chỉ còn VNPAY: gỡ bảng đối soát SePay, thêm thông tin giao dịch VNPAY vào đơn nạp.
-- Giữ giá trị VIETQR của enum CreditPayMethod để các đơn cũ vẫn đọc được.

-- DropForeignKey
ALTER TABLE "SepayWebhookEvent" DROP CONSTRAINT "SepayWebhookEvent_topupOrderId_fkey";

-- DropTable
DROP TABLE "SepayWebhookEvent";

-- DropTable
DROP TABLE "SepaySyncState";

-- DropEnum
DROP TYPE "SepayEventStatus";

-- AlterTable
ALTER TABLE "CreditTopupOrder" ADD COLUMN     "paymentUrl" TEXT,
ADD COLUMN     "providerBankCode" TEXT,
ADD COLUMN     "providerCardType" TEXT,
ADD COLUMN     "providerResponseCode" TEXT;
