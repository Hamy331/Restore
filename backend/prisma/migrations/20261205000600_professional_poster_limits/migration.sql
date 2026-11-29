-- Giới hạn poster thuộc Shop Professional, áp dụng cho lần gửi mới.
ALTER TABLE "ProfessionalConfig"
  ADD COLUMN "posterActiveLimit" INTEGER NOT NULL DEFAULT 2,
  ADD COLUMN "posterMonthlyLimit" INTEGER NOT NULL DEFAULT 4;
