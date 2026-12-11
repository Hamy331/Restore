-- Remove bonus credits entirely: credits are only ever bought (1 VND = 1 credit).
-- Bonus balances still in any wallet are removed; paid credits are untouched.

-- Holds keep only the paid part, so a later refund can never turn bonus credits into paid ones.
UPDATE "CreditHold" SET "amount" = "paidAmount" WHERE "bonusAmount" > 0;

-- Every bonus-wallet entry (grants, spends, refunds, expiries) goes with the bonus wallet.
DELETE FROM "CreditTransaction" WHERE "bucket" = 'BONUS' OR "type" = 'BONUS';

DELETE FROM "Notification" WHERE "type" = 'CREDIT_BONUS_EXPIRING';

ALTER TABLE "CreditTransaction" DROP COLUMN "bucket";
ALTER TABLE "CreditHold" DROP COLUMN "bonusAmount", DROP COLUMN "paidAmount";
ALTER TABLE "CreditPackage" DROP COLUMN "bonusCredits";
ALTER TABLE "CreditTopupOrder" DROP COLUMN "bonusCredits";
DROP TYPE "CreditBucket";

ALTER TYPE "CreditTxnType" RENAME TO "CreditTxnType_old";
CREATE TYPE "CreditTxnType" AS ENUM ('TOPUP', 'SPEND', 'REFUND', 'EXPIRE', 'ADJUST');
ALTER TABLE "CreditTransaction" ALTER COLUMN "type" TYPE "CreditTxnType" USING ("type"::text::"CreditTxnType");
DROP TYPE "CreditTxnType_old";
