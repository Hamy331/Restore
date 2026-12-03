-- Bỏ PromotionOrder: đơn đẩy tin trả tiền chờ admin đối soát. Đẩy tin / Spotlight giờ trả bằng xu nên không
-- còn code tạo đơn; bảng chỉ còn được đọc cho dashboard doanh thu (nên doanh thu đứng yên) và trang lịch sử đơn cũ.
-- Doanh thu đẩy tin chuyển sang Promotion.credits (số xu đã trả cho lượt, 1 xu = 1.000 đ):
-- * lượt từ đơn cũ đã xác nhận: credits = số tiền đơn / 1.000
-- * lượt đã mua bằng xu: credits = CreditHold trừ trong cùng lần mua (cùng người, cùng tin, cách nhau vài giây,
--   ghi chú "Đẩy tin ..." / "Spotlight ..." / "Gia hạn Spotlight ...")
-- Còn đơn chờ đối soát, hoặc đơn đã xác nhận mà không có lượt quảng bá, thì dừng trước khi đổi gì: cần người xử lý.

DO $$
DECLARE
  pending BIGINT;
  unlinked BIGINT;
BEGIN
  SELECT count(*) INTO pending FROM "PromotionOrder" WHERE status = 'PENDING';
  SELECT count(*) INTO unlinked FROM "PromotionOrder" o
  WHERE o.status = 'CONFIRMED' AND NOT EXISTS (SELECT 1 FROM "Promotion" p WHERE p."orderId" = o.id);
  IF pending > 0 OR unlinked > 0 THEN
    RAISE EXCEPTION 'PromotionOrder chưa bỏ được, chưa đổi gì: % đơn chờ đối soát, % đơn đã xác nhận không có lượt quảng bá.',
      pending, unlinked;
  END IF;
END $$;

ALTER TABLE "Promotion" ADD COLUMN "credits" INTEGER NOT NULL DEFAULT 0;

UPDATE "Promotion" p SET "credits" = round(o.amount / 1000)::int
FROM "PromotionOrder" o
WHERE p."orderId" = o.id AND o.status = 'CONFIRMED';

UPDATE "Promotion" p SET "credits" = m.amount
FROM (
  SELECT DISTINCT ON (p.id) p.id, h.amount
  FROM "Promotion" p
  JOIN "CreditHold" h ON h."userId" = p."userId" AND h."listingId" = p."listingId" AND h.status = 'CAPTURED'
    AND h."createdAt" BETWEEN p."createdAt" - interval '5 seconds' AND p."createdAt" + interval '5 seconds'
  WHERE p.source = 'PURCHASED' AND p."orderId" IS NULL
    AND EXISTS (SELECT 1 FROM "CreditTransaction" t WHERE t."holdId" = h.id
      AND (t.note LIKE 'Đẩy tin %' OR t.note LIKE 'Spotlight %' OR t.note LIKE 'Gia hạn Spotlight %'))
  ORDER BY p.id, abs(extract(epoch FROM h."createdAt" - p."createdAt"))
) m
WHERE p.id = m.id;

ALTER TABLE "Promotion" DROP CONSTRAINT "Promotion_orderId_fkey";
DROP INDEX "Promotion_orderId_key";
ALTER TABLE "Promotion" DROP COLUMN "orderId";

DROP TABLE "PromotionOrder";
