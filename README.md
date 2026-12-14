# RoundStore (Restore)

RoundStore là nền tảng C2C để mua, bán và trao đổi đồ đã qua sử dụng. Người dùng có thể tìm tin theo khu vực, đăng bán, nhắn tin và gửi đề nghị giá hoặc trao đổi.

## Thành phần

| Thư mục | Vai trò | Công nghệ |
| --- | --- | --- |
| [`frontend/`](frontend/README.md) | Ứng dụng mua bán cho Android và web | Flutter, BLoC/Cubit, GoRouter, Dio, Firebase |
| [`backend/`](backend/README.md) | REST API, chat thời gian thực và xử lý nghiệp vụ | Node.js, Express 5, TypeScript, Prisma, PostgreSQL trên Supabase, Socket.IO |
| [`admin-web/`](admin-web/README.md) | Web quản trị thành viên, tin đăng, báo cáo, danh mục và nội dung hỗ trợ | React, TypeScript, Ant Design, Vite |
| [`deploy/`](deploy/) | Script triển khai và cấu hình Nginx | GitHub Actions, AWS Lightsail, Nginx |

## Tính năng chính

- Đăng, tìm kiếm và lưu tin. Đặt thông báo khi có món phù hợp và xem tin gần vị trí đã chọn.
- Nhắn tin thời gian thực, thương lượng giá và đề nghị trao đổi. Theo dõi người bán và chia sẻ ảnh hoặc video trên bảng tin.
- Quản lý gói cửa hàng, đẩy tin, xu và thanh toán. Xem hồ sơ và gian hàng đối tác.
- Dùng AI để soạn tin và hỗ trợ tìm hoặc so sánh món đồ. Tính năng AI dùng Gemini và tìm kiếm ngữ nghĩa qua Qdrant. [Tài liệu AI](backend/src/modules/ai/README.md)

## Chạy local

1. Trong `backend/`, chạy `npm ci`, sao chép `.env.example` thành `.env` và cấu hình PostgreSQL, `DATABASE_URL`, `DIRECT_URL` cùng các biến môi trường cần thiết. Trên database phát triển, chạy `npm run db:migrate`, `npm run db:seed` rồi `npm run dev`. API mặc định ở `http://localhost:3000/api/v1` và Swagger ở `http://localhost:3000/api-docs` ngoài môi trường production. [Hướng dẫn backend](backend/README.md#3-biến-môi-trường)
2. Trong `frontend/`, chạy `flutter pub get` và `flutter gen-l10n`. Tạo `env/dev.json` từ `env/env.example.json`, rồi chạy `flutter run --dart-define-from-file=env/dev.json`. API mặc định dùng `10.0.2.2` trên Android emulator và `localhost` trên web. Đặt `API_BASE_URL` theo địa chỉ máy chạy backend khi thử trên điện thoại thật. [Hướng dẫn Flutter](frontend/README.md#development)
3. Trong `admin-web/`, chạy `npm ci` rồi `npm run dev`. Mở `http://localhost:5173` và đăng nhập bằng tài khoản quản trị của môi trường phát triển. Vite chuyển yêu cầu `/api` sang backend ở cổng `3000`. [Hướng dẫn quản trị](admin-web/README.md#chạy-web-quản-trị)

## Kiểm thử và triển khai

- Backend dùng `npm test` cho unit test, `npm run build` để kiểm tra bản build và `npm run test:api` với `TEST_DATABASE_URL` trỏ tới database thử nghiệm riêng. [CI backend](.github/workflows/backend_ci.yml)
- Flutter dùng `flutter analyze` và `flutter test`. GitHub Actions dùng Flutter `3.47.5` để tạo APK release `restore-test-apk` trỏ đến `https://api.roundstore.app/api/v1`. [CI Flutter](.github/workflows/frontend_ci.yml)
- Web quản trị dùng `npm test` và `npm run build`. Workflow triển khai đưa backend, web quản trị và Flutter web lên Lightsail. [CI web quản trị](.github/workflows/admin_web_ci.yml), [workflow triển khai](.github/workflows/deploy.yml)

