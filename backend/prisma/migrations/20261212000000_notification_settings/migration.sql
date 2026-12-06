-- Tùy chọn push theo nhóm của từng người (thiếu khoá = bật)
ALTER TABLE "User" ADD COLUMN "notificationSettings" JSONB NOT NULL DEFAULT '{}';
