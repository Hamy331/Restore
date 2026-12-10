-- Ảnh người dùng đính kèm vào tin nhắn hỗ trợ (tối đa 5, khu riêng /media/support)
ALTER TABLE "SupportMessage" ADD COLUMN "images" TEXT[] DEFAULT ARRAY[]::TEXT[];
