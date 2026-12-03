-- AI soạn tin: kết quả gợi ý (MATCH | MISMATCH | PROHIBITED) và số trường AI điền được
ALTER TABLE "AiCall" ADD COLUMN "outcome" TEXT,
ADD COLUMN "filledFields" INTEGER;
