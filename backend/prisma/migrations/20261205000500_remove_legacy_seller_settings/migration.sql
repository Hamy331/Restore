BEGIN;

-- Hạn mức đã chuyển sang QuotaGroup; giá dịch vụ lấy từ ServicePrice.
ALTER TABLE "Category"
  DROP COLUMN "freeListingLimit",
  DROP COLUMN "extraListingCredits",
  DROP COLUMN "dayPackCredits",
  DROP COLUMN "boostCredits";

DROP TABLE "DisplayDayPack";

-- Chính sách mới không giới hạn tổng tin đang hiển thị và không tự gia hạn.
UPDATE "Listing" SET "autoExtend" = false WHERE "autoExtend" = true;
ALTER TABLE "StorePackage"
  DROP COLUMN "activeListingLimit",
  DROP COLUMN "autoExtend",
  DROP COLUMN "posterActiveLimit",
  DROP COLUMN "posterMonthlyLimit";

COMMIT;
