-- Tự gia hạn tin đã bỏ (chỉ gia hạn thủ công +15 / +30 ngày): xoá cột cờ cũ của tin đăng
ALTER TABLE "Listing" DROP COLUMN "autoExtend";
