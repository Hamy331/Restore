CREATE TABLE "SearchKeywordDaily" (
  "normalized" TEXT NOT NULL,
  "day" DATE NOT NULL,
  "userId" TEXT NOT NULL,
  "keyword" TEXT NOT NULL,
  CONSTRAINT "SearchKeywordDaily_pkey" PRIMARY KEY ("normalized", "day", "userId"),
  CONSTRAINT "SearchKeywordDaily_userId_fkey" FOREIGN KEY ("userId") REFERENCES "User"("id") ON DELETE CASCADE ON UPDATE CASCADE
);
CREATE INDEX "SearchKeywordDaily_day_idx" ON "SearchKeywordDaily"("day");

CREATE TABLE "FeedPostReach" (
  "postId" TEXT NOT NULL,
  "userId" TEXT NOT NULL,
  "day" DATE NOT NULL,
  CONSTRAINT "FeedPostReach_pkey" PRIMARY KEY ("postId", "userId", "day"),
  CONSTRAINT "FeedPostReach_postId_fkey" FOREIGN KEY ("postId") REFERENCES "FeedPost"("id") ON DELETE CASCADE ON UPDATE CASCADE,
  CONSTRAINT "FeedPostReach_userId_fkey" FOREIGN KEY ("userId") REFERENCES "User"("id") ON DELETE CASCADE ON UPDATE CASCADE
);
CREATE INDEX "FeedPostReach_day_idx" ON "FeedPostReach"("day");

-- Giữ mốc bắt đầu đo thật; không suy diễn dữ liệu trước khi triển khai.
CREATE TABLE "SellerInsightCoverage" (
  "id" TEXT NOT NULL DEFAULT 'default',
  "startedAt" TIMESTAMP(3) NOT NULL DEFAULT CURRENT_TIMESTAMP,
  CONSTRAINT "SellerInsightCoverage_pkey" PRIMARY KEY ("id")
);
INSERT INTO "SellerInsightCoverage" ("id") VALUES ('default');
