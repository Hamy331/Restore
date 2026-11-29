-- Thêm hạng gói Business Growing (tách riêng vì giá trị enum mới chưa dùng được trong cùng lô lệnh)
ALTER TYPE "StoreTier" ADD VALUE IF NOT EXISTS 'GROWING';
