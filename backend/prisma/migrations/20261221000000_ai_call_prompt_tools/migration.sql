-- Phiên bản prompt và tool AI đã gọi cho từng lượt gọi AI
ALTER TABLE "AiCall" ADD COLUMN "promptVersion" TEXT,
ADD COLUMN "tools" TEXT[] DEFAULT ARRAY[]::TEXT[];
