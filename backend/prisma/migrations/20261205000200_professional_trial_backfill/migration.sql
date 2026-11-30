-- Shop đã duyệt / đã xác minh trước khi có Shop Professional: bắt đầu tháng dùng thử từ lúc chạy migration
-- (theo ProfessionalConfig.trialDays), để không mất quyền đăng Bảng tin và Spotlight ngay khi chuyển chính sách.
INSERT INTO "ProfessionalSubscription" ("id", "userId", "trialStartsAt", "trialEndsAt", "createdAt", "updatedAt")
SELECT gen_random_uuid()::text, s."ownerId", CURRENT_TIMESTAMP,
  CURRENT_TIMESTAMP + make_interval(days => COALESCE((SELECT "trialDays" FROM "ProfessionalConfig" WHERE "id" = 'default'), 30)),
  CURRENT_TIMESTAMP, CURRENT_TIMESTAMP
FROM "Shop" s
WHERE s."status" = 'APPROVED' OR s."verificationType" IS NOT NULL
ON CONFLICT ("userId") DO NOTHING;
