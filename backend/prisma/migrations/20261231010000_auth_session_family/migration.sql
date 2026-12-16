-- Chuỗi phiên đăng nhập: các phiên sinh ra khi xoay vòng refresh token có chung familyId.
-- Dùng lại một refresh token đã bị thay thì thu hồi cả chuỗi (token có thể đã bị lộ).
-- Chỉ thêm cột cho phép null: phiên đang có vẫn dùng được, coi familyId = id.
ALTER TABLE "AuthSession" ADD COLUMN "familyId" TEXT;

CREATE INDEX "AuthSession_familyId_idx" ON "AuthSession"("familyId");
