-- Exchanges are no longer supported: a listing is only ever sold (or given away for free).

-- Listings marked as exchanged count as sold.
UPDATE "Listing" SET "status" = 'SOLD' WHERE "status" = 'EXCHANGED';

-- Exchange-only listings become sale listings. They have no real price (0), so the ones still on show
-- are hidden until the owner sets a price; the app refuses to show them again before that.
UPDATE "Listing" SET "status" = 'HIDDEN' WHERE "allowSale" = false AND "isFree" = false AND "status" = 'AVAILABLE';
UPDATE "Listing" SET "allowSale" = true WHERE "allowSale" = false;
UPDATE "ListingRevision" SET "allowSale" = true WHERE "allowSale" = false;

-- Wanted alerts keep only the "buy" deal type.
UPDATE "WantedAlert" SET "dealTypes" = array_remove("dealTypes", 'exchange') WHERE 'exchange' = ANY("dealTypes");

ALTER TABLE "Listing" DROP COLUMN "allowExchange", DROP COLUMN "exchangeWish";
ALTER TABLE "ListingRevision" DROP COLUMN "allowExchange", DROP COLUMN "exchangeWish";

ALTER TYPE "ListingStatus" RENAME TO "ListingStatus_old";
CREATE TYPE "ListingStatus" AS ENUM ('DRAFT', 'PENDING', 'REJECTED', 'AVAILABLE', 'HIDDEN', 'RESERVED', 'SOLD', 'DELETED');
ALTER TABLE "Listing" ALTER COLUMN "status" DROP DEFAULT;
ALTER TABLE "Listing" ALTER COLUMN "status" TYPE "ListingStatus" USING ("status"::text::"ListingStatus");
ALTER TABLE "Listing" ALTER COLUMN "status" SET DEFAULT 'AVAILABLE';
DROP TYPE "ListingStatus_old";
