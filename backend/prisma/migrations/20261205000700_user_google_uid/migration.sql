-- Liên kết tài khoản với Google (đăng nhập bằng Google qua Firebase Authentication).
ALTER TABLE "User" ADD COLUMN "googleUid" TEXT;
CREATE UNIQUE INDEX "User_googleUid_key" ON "User"("googleUid");
