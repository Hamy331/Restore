-- Bài Bảng tin có nhiều ảnh / video (lưới như mạng xã hội): gom ảnh hoặc video cũ của bài vào danh sách media
ALTER TABLE "FeedPost" ADD COLUMN "media" JSONB NOT NULL DEFAULT '[]';

UPDATE "FeedPost" SET "media" = CASE
  WHEN "imageUrl" IS NOT NULL THEN jsonb_build_array(jsonb_build_object('type', 'IMAGE', 'url', "imageUrl"))
  WHEN "videoUrl" IS NOT NULL THEN jsonb_build_array(jsonb_build_object('type', 'VIDEO', 'url', "videoUrl"))
  ELSE '[]'::jsonb
END;

ALTER TABLE "FeedPost" DROP COLUMN "imageUrl", DROP COLUMN "videoUrl";
