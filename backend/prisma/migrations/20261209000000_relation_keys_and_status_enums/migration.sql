-- Thêm khoá ngoại cho các cột id người dùng / tin chỉ lưu chuỗi, và đổi trạng thái dạng chuỗi sang enum:
-- * Offer.buyerId / sellerId, ListingTrade.listingId / buyerId / sellerId
-- * SupportTicket.userId, SupportMessage.authorId, ViolationReport.reporterId
-- * ShopVerification.reviewedById, ShopBanner.reviewedById (người duyệt, null khi không còn)
-- * SupportTicket.status, AiKnowledgeIndex.status, Listing.sellerType
-- Đổi kiểu tại chỗ (USING) để giữ dữ liệu. Dòng mồ côi hoặc giá trị lạ thì dừng trước khi đổi gì,
-- để người chạy xem dữ liệu chứ không tự xoá.

DO $$
DECLARE
  problems TEXT := '';
  n BIGINT;
BEGIN
  SELECT count(*) INTO n FROM "Offer" o WHERE NOT EXISTS (SELECT 1 FROM "User" u WHERE u.id = o."buyerId") OR NOT EXISTS (SELECT 1 FROM "User" u WHERE u.id = o."sellerId");
  IF n > 0 THEN problems := problems || format(' Offer không có người mua/bán: %s.', n); END IF;
  SELECT count(*) INTO n FROM "ListingTrade" t WHERE NOT EXISTS (SELECT 1 FROM "User" u WHERE u.id = t."buyerId") OR NOT EXISTS (SELECT 1 FROM "User" u WHERE u.id = t."sellerId") OR NOT EXISTS (SELECT 1 FROM "Listing" l WHERE l.id = t."listingId");
  IF n > 0 THEN problems := problems || format(' ListingTrade không có tin/người mua/bán: %s.', n); END IF;
  SELECT count(*) INTO n FROM "SupportTicket" t WHERE NOT EXISTS (SELECT 1 FROM "User" u WHERE u.id = t."userId");
  IF n > 0 THEN problems := problems || format(' SupportTicket không có người gửi: %s.', n); END IF;
  SELECT count(*) INTO n FROM "SupportMessage" m WHERE NOT EXISTS (SELECT 1 FROM "User" u WHERE u.id = m."authorId");
  IF n > 0 THEN problems := problems || format(' SupportMessage không có người viết: %s.', n); END IF;
  SELECT count(*) INTO n FROM "ViolationReport" r WHERE NOT EXISTS (SELECT 1 FROM "User" u WHERE u.id = r."reporterId");
  IF n > 0 THEN problems := problems || format(' ViolationReport không có người báo cáo: %s.', n); END IF;
  SELECT count(*) INTO n FROM "SupportTicket" WHERE status NOT IN ('OPEN', 'RESOLVED');
  IF n > 0 THEN problems := problems || format(' SupportTicket.status lạ: %s.', n); END IF;
  SELECT count(*) INTO n FROM "AiKnowledgeIndex" WHERE status NOT IN ('IDLE', 'INDEXING', 'READY', 'FAILED');
  IF n > 0 THEN problems := problems || format(' AiKnowledgeIndex.status lạ: %s.', n); END IF;
  SELECT count(*) INTO n FROM "Listing" WHERE "sellerType" NOT IN ('PERSONAL', 'BUSINESS');
  IF n > 0 THEN problems := problems || format(' Listing.sellerType lạ: %s.', n); END IF;
  IF problems <> '' THEN
    RAISE EXCEPTION 'Dữ liệu chưa sạch, chưa đổi gì:%', problems;
  END IF;
END $$;

-- Người duyệt là tuỳ chọn: id không còn tồn tại thì để trống
UPDATE "ShopVerification" s SET "reviewedById" = NULL
WHERE s."reviewedById" IS NOT NULL AND NOT EXISTS (SELECT 1 FROM "User" u WHERE u.id = s."reviewedById");
UPDATE "ShopBanner" s SET "reviewedById" = NULL
WHERE s."reviewedById" IS NOT NULL AND NOT EXISTS (SELECT 1 FROM "User" u WHERE u.id = s."reviewedById");

-- Enum (thay cho CHECK cũ giả lập enum)
ALTER TABLE "Listing" DROP CONSTRAINT IF EXISTS "Listing_seller_type_check";
ALTER TABLE "SupportTicket" DROP CONSTRAINT IF EXISTS "SupportTicket_status_check";

CREATE TYPE "AiIndexStatus" AS ENUM ('IDLE', 'INDEXING', 'READY', 'FAILED');
CREATE TYPE "SellerType" AS ENUM ('PERSONAL', 'BUSINESS');
CREATE TYPE "SupportTicketStatus" AS ENUM ('OPEN', 'RESOLVED');

ALTER TABLE "AiKnowledgeIndex" ALTER COLUMN "status" DROP DEFAULT,
  ALTER COLUMN "status" TYPE "AiIndexStatus" USING "status"::"AiIndexStatus",
  ALTER COLUMN "status" SET DEFAULT 'IDLE';

ALTER TABLE "Listing" ALTER COLUMN "sellerType" DROP DEFAULT,
  ALTER COLUMN "sellerType" TYPE "SellerType" USING "sellerType"::"SellerType",
  ALTER COLUMN "sellerType" SET DEFAULT 'PERSONAL';

ALTER TABLE "SupportTicket" ALTER COLUMN "status" DROP DEFAULT,
  ALTER COLUMN "status" TYPE "SupportTicketStatus" USING "status"::"SupportTicketStatus",
  ALTER COLUMN "status" SET DEFAULT 'OPEN';

-- Khoá ngoại
ALTER TABLE "Offer" ADD CONSTRAINT "Offer_buyerId_fkey" FOREIGN KEY ("buyerId") REFERENCES "User"("id") ON DELETE CASCADE ON UPDATE CASCADE;
ALTER TABLE "Offer" ADD CONSTRAINT "Offer_sellerId_fkey" FOREIGN KEY ("sellerId") REFERENCES "User"("id") ON DELETE CASCADE ON UPDATE CASCADE;
ALTER TABLE "ListingTrade" ADD CONSTRAINT "ListingTrade_listingId_fkey" FOREIGN KEY ("listingId") REFERENCES "Listing"("id") ON DELETE RESTRICT ON UPDATE CASCADE;
ALTER TABLE "ListingTrade" ADD CONSTRAINT "ListingTrade_sellerId_fkey" FOREIGN KEY ("sellerId") REFERENCES "User"("id") ON DELETE RESTRICT ON UPDATE CASCADE;
ALTER TABLE "ListingTrade" ADD CONSTRAINT "ListingTrade_buyerId_fkey" FOREIGN KEY ("buyerId") REFERENCES "User"("id") ON DELETE RESTRICT ON UPDATE CASCADE;
ALTER TABLE "ViolationReport" ADD CONSTRAINT "ViolationReport_reporterId_fkey" FOREIGN KEY ("reporterId") REFERENCES "User"("id") ON DELETE CASCADE ON UPDATE CASCADE;
ALTER TABLE "SupportTicket" ADD CONSTRAINT "SupportTicket_userId_fkey" FOREIGN KEY ("userId") REFERENCES "User"("id") ON DELETE CASCADE ON UPDATE CASCADE;
ALTER TABLE "SupportMessage" ADD CONSTRAINT "SupportMessage_authorId_fkey" FOREIGN KEY ("authorId") REFERENCES "User"("id") ON DELETE CASCADE ON UPDATE CASCADE;
ALTER TABLE "ShopVerification" ADD CONSTRAINT "ShopVerification_reviewedById_fkey" FOREIGN KEY ("reviewedById") REFERENCES "User"("id") ON DELETE SET NULL ON UPDATE CASCADE;
ALTER TABLE "ShopBanner" ADD CONSTRAINT "ShopBanner_reviewedById_fkey" FOREIGN KEY ("reviewedById") REFERENCES "User"("id") ON DELETE SET NULL ON UPDATE CASCADE;
