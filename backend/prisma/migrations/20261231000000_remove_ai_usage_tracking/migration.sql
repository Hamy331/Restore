-- Bỏ theo dõi chi phí AI và công tắc AI của admin.
-- AiCall: số liệu từng lượt gọi Gemini (token, chi phí USD, thời gian, kết quả soạn tin) chỉ dùng cho trang thống kê AI.
-- AiConfig: công tắc bật/tắt từng tính năng AI, tỉ giá và bảng giá model.
-- Dữ liệu thống kê trong hai bảng này bị xóa vĩnh viễn. Bảng AiUsage (giới hạn lượt hỏi trợ lý) được giữ nguyên.

-- DropTable (kéo theo các index AiCall_*_idx)
DROP TABLE "AiCall";

-- DropTable
DROP TABLE "AiConfig";
