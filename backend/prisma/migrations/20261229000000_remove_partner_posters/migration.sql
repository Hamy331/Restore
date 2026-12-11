-- Partners no longer rent home-page posters: only admins post home banners, and no credits are involved.
-- Posters that still matter become admin-managed home banners; the poster table, its enums and its
-- pricing settings are removed.

-- Approved posters that have not ended keep their slot as active banners on the same schedule.
-- Pending posters were never reviewed: they become inactive banners for an admin to review and switch on.
INSERT INTO "HomeBanner" ("id", "title", "imageUrl", "route", "sortOrder", "active", "startsAt", "endsAt", "createdAt", "updatedAt")
SELECT gen_random_uuid()::text, p."title", p."imageUrl",
       CASE WHEN p."listingId" IS NOT NULL THEN '/listings/' || p."listingId" ELSE '/users/' || p."userId" END,
       100 + (row_number() OVER (ORDER BY p."startsAt", p."createdAt"))::int,
       p."status" = 'APPROVED', p."startsAt", p."endsAt", p."createdAt", now()
FROM "PartnerPoster" p
WHERE p."endsAt" > now() AND p."status" IN ('APPROVED', 'PENDING');

-- Credits still held for posters awaiting review go back to the wallet (valid for a year, like a refund).
INSERT INTO "CreditTransaction" ("id", "userId", "holdId", "type", "note", "amount", "expiresAt", "createdAt")
SELECT gen_random_uuid()::text, h."userId", h."id", 'REFUND', left('Hoàn xu poster "' || p."title" || '" do ngừng nhận poster Đối tác', 200),
       h."amount", now() + interval '365 days', now()
FROM "PartnerPoster" p JOIN "CreditHold" h ON h."id" = p."holdId"
WHERE h."status" = 'HELD' AND h."amount" > 0;

UPDATE "CreditHold" SET "status" = 'RELEASED', "updatedAt" = now()
WHERE "status" = 'HELD' AND "id" IN (SELECT "holdId" FROM "PartnerPoster" WHERE "holdId" IS NOT NULL);

-- Poster notifications open a page that no longer exists.
DELETE FROM "Notification" WHERE "type" IN ('POSTER_APPROVED', 'POSTER_REJECTED');

DROP TABLE "PartnerPoster";
DROP TYPE "PosterStatus";
DROP TYPE "PosterRejectReason";

ALTER TABLE "ProfessionalConfig"
  DROP COLUMN "posterActiveLimit",
  DROP COLUMN "posterMonthlyLimit",
  DROP COLUMN "posterHomeSlots",
  DROP COLUMN "posterPrice3d",
  DROP COLUMN "posterPrice7d",
  DROP COLUMN "posterPrice14d";
