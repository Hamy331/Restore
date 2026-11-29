ALTER TABLE "Listing" ADD COLUMN "videoUrl" TEXT;
ALTER TABLE "ListingRevision" ADD COLUMN "videoUrl" TEXT;
CREATE TABLE "ListingVideoUpload" (
  "url" TEXT NOT NULL,
  "ownerId" TEXT NOT NULL,
  "bytes" INTEGER NOT NULL,
  "durationSeconds" DOUBLE PRECISION NOT NULL,
  "createdAt" TIMESTAMP(3) NOT NULL DEFAULT CURRENT_TIMESTAMP,
  CONSTRAINT "ListingVideoUpload_pkey" PRIMARY KEY ("url"),
  CONSTRAINT "ListingVideoUpload_ownerId_fkey" FOREIGN KEY ("ownerId") REFERENCES "User"("id") ON DELETE CASCADE ON UPDATE CASCADE
);
CREATE INDEX "ListingVideoUpload_ownerId_createdAt_idx" ON "ListingVideoUpload"("ownerId", "createdAt");
