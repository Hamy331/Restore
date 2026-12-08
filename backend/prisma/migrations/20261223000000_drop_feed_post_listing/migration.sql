-- The app no longer attaches a listing to a feed post, so the link is dropped.
ALTER TABLE "FeedPost" DROP CONSTRAINT IF EXISTS "FeedPost_listingId_fkey";
ALTER TABLE "FeedPost" DROP COLUMN IF EXISTS "listingId";
