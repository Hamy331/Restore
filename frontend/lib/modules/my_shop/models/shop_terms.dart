/// Phiên bản Hợp đồng Cửa hàng; trùng `SHOP_TERMS_VERSION` ở backend
/// (my-shop.validator.ts). Đổi nội dung thì tăng ở cả hai bên.
const shopTermsVersion = '2026-12-professional';

/// Một điều khoản: tiêu đề và các đoạn
typedef ShopTermsSection = ({String title, List<String> body});

/// Nội dung Hợp đồng Shop Professional theo ngôn ngữ (vi mặc định).
/// [fee] chỉ giữ tương thích lời gọi cũ; gửi hồ sơ luôn miễn phí.
List<ShopTermsSection> shopTerms(String languageCode, int fee) =>
    languageCode == 'en' ? _en() : _vi();

List<ShopTermsSection> _vi() => [
  (
    title: 'Điều 1. Các bên và phạm vi',
    body: [
      'Hợp đồng này được giao kết giữa RoundStore (bên vận hành sàn giao dịch thương mại điện tử RoundStore) và người dùng gửi hồ sơ Shop Professional (gọi là "Chủ shop").',
      'Shop Professional cung cấp trang cửa hàng, nhãn Đối tác và các tính năng dành cho shop khi đang dùng thử hoặc còn hạn trả phí. Đăng bài Feeds, Spotlight và thống kê đầy đủ cần Shop Professional đang có hiệu lực; dịch vụ quảng bá được tính phí riêng.',
      'Gói Business độc lập với Shop Professional, áp dụng cho mọi ngành và có thời hạn riêng. Cả tài khoản Personal và Shop Professional đều mua được gói Business; bài Feeds không trừ lượt đăng tin.',
      'Chủ shop vẫn phải tuân thủ Điều khoản sử dụng và Quy chế hoạt động chung của RoundStore.',
    ],
  ),
  (
    title: 'Điều 2. Điều kiện đăng ký',
    body: [
      'Chủ shop là cá nhân từ đủ 18 tuổi có đầy đủ năng lực hành vi dân sự, hoặc hộ kinh doanh, doanh nghiệp được thành lập hợp pháp tại Việt Nam.',
      'Thông tin cung cấp trong hồ sơ, địa chỉ và giấy tờ xác minh phải chính xác, trung thực và được cập nhật khi thay đổi. Tên cửa hàng không bắt buộc; bỏ trống thì dùng tên hiển thị của chủ tài khoản.',
      'Chủ shop kinh doanh thường xuyên có trách nhiệm tự đăng ký kinh doanh và kê khai, nộp thuế theo quy định của pháp luật Việt Nam về thuế đối với hoạt động kinh doanh trên nền tảng thương mại điện tử.',
    ],
  ),
  (
    title: 'Điều 3. Dùng thử và thanh toán Shop Professional',
    body: [
      'Gửi hồ sơ miễn phí. Khi hồ sơ được duyệt, mỗi tài khoản được dùng thử Shop Professional 30 ngày một lần.',
      'Sau thời gian dùng thử, Chủ shop có thể trả trước Shop Professional bằng ví xu RoundStore (1 xu tương đương 1.000 đồng). Giá tháng, số tháng trả trước tối thiểu và tối đa, số xu phải trả và thời hạn mới được hiển thị theo cấu hình hiện hành trước khi xác nhận thanh toán.',
      'Kỳ trả phí nối tiếp sau thời gian dùng thử hoặc kỳ đã trả còn hiệu lực, theo báo giá. Hết hạn mà không gia hạn, tài khoản trở về Personal; gói Business vẫn dùng đến thời hạn riêng.',
    ],
  ),
  (
    title: 'Điều 4. Duyệt cửa hàng, nhãn Đối tác và xác minh',
    body: [
      'Sau khi gửi hồ sơ, cửa hàng ở trạng thái chờ duyệt. RoundStore kiểm tra thông tin và tên tự đặt nếu có; tên không được chứa số điện thoại, đường dẫn web, từ ngữ quảng cáo sai sự thật hoặc mạo danh thương hiệu, tổ chức khác.',
      'Cửa hàng được duyệt có nhãn "Đối tác" trên hồ sơ và tin đăng khi Shop Professional có hiệu lực. Chỉ được đăng bài Feeds và mua Spotlight trong thời gian dùng thử hoặc còn hạn trả phí Shop Professional.',
      'Chủ shop có thể gửi giấy phép kinh doanh và mã số thuế để được xác minh (dấu tick, mã chứng nhận). Việc xác minh là tự nguyện và có thể làm sau khi đăng ký.',
      'RoundStore có quyền thu hồi nhãn Đối tác hoặc nhãn xác minh nếu thông tin không còn chính xác hoặc Chủ shop vi phạm hợp đồng này.',
    ],
  ),
  (
    title: 'Điều 5. Nghĩa vụ của Chủ shop',
    body: [
      'Chỉ đăng bán hàng hóa, dịch vụ được phép kinh doanh; không đăng hàng cấm, hàng giả, hàng nhập lậu, hàng xâm phạm quyền sở hữu trí tuệ hoặc hàng không rõ nguồn gốc.',
      'Mô tả trung thực tình trạng, xuất xứ, giá bán của hàng hóa; thực hiện đúng cam kết về giao hàng, bảo hành, đổi trả với người mua.',
      'Tôn trọng quyền lợi người tiêu dùng theo Luật Bảo vệ quyền lợi người tiêu dùng; tiếp nhận và giải quyết khiếu nại của người mua kịp thời.',
      'Bài đăng trên Bảng tin phải đúng sự thật, không spam, không quấy rối, không chứa nội dung vi phạm pháp luật hoặc thuần phong mỹ tục.',
      'Bảo vệ dữ liệu cá nhân của người mua có được qua RoundStore và chỉ dùng cho mục đích giao dịch.',
    ],
  ),
  (
    title: 'Điều 6. Quyền và nghĩa vụ của RoundStore',
    body: [
      'RoundStore duy trì nền tảng, trang cửa hàng và các tính năng Shop Professional theo trạng thái duyệt và thời hạn sử dụng được hiển thị trong ứng dụng.',
      'RoundStore có quyền kiểm duyệt, ẩn tin đăng, bài viết; tạm khóa hoặc chấm dứt tài khoản Cửa hàng khi Chủ shop vi phạm hợp đồng, quy chế hoạt động hoặc pháp luật, và phối hợp với cơ quan nhà nước có thẩm quyền khi được yêu cầu.',
      'RoundStore không phải là bên bán trong giao dịch giữa Chủ shop và người mua.',
    ],
  ),
  (
    title: 'Điều 7. Dữ liệu cá nhân',
    body: [
      'Giấy tờ xác minh được lưu ở khu vực riêng, chỉ Chủ shop và nhân viên kiểm duyệt của RoundStore xem được, và chỉ dùng để xác minh cửa hàng.',
      'RoundStore xử lý dữ liệu cá nhân của Chủ shop theo quy định của pháp luật Việt Nam về bảo vệ dữ liệu cá nhân và Chính sách quyền riêng tư của RoundStore.',
    ],
  ),
  (
    title: 'Điều 8. Hiệu lực và chấm dứt',
    body: [
      'Hợp đồng có hiệu lực từ khi Chủ shop đồng ý và gửi hồ sơ miễn phí. Quyền sử dụng tính năng Shop Professional bắt đầu khi được duyệt và còn thời hạn dùng thử hoặc trả phí.',
      'Chủ shop có thể yêu cầu đóng tài khoản Cửa hàng bất kỳ lúc nào qua bộ phận hỗ trợ; các nghĩa vụ với người mua phát sinh trước đó vẫn phải được thực hiện.',
      'Khi RoundStore sửa đổi hợp đồng, phiên bản mới được thông báo trong ứng dụng; Chủ shop tiếp tục sử dụng tài khoản Cửa hàng nghĩa là đồng ý với phiên bản mới.',
    ],
  ),
  (
    title: 'Điều 9. Luật áp dụng và giải quyết tranh chấp',
    body: [
      'Hợp đồng được điều chỉnh bởi pháp luật nước Cộng hòa xã hội chủ nghĩa Việt Nam.',
      'Tranh chấp được ưu tiên giải quyết bằng thương lượng, hòa giải; nếu không thành, một trong các bên có quyền yêu cầu Tòa án có thẩm quyền tại Việt Nam giải quyết.',
    ],
  ),
];

List<ShopTermsSection> _en() => [
  (
    title: '1. Parties and scope',
    body: [
      'This agreement is between RoundStore (the operator of the RoundStore e-commerce marketplace) and the user submitting a Shop Professional application (the "Shop owner").',
      'Shop Professional provides a shop page, the Partner badge and shop features during an active trial or paid period. Posting on Feeds, Spotlight and full analytics require active Shop Professional access; promotion services are charged separately.',
      'Business plans are independent of Shop Professional, apply to all categories and have their own expiry dates. Both Personal and Shop Professional accounts can buy Business plans; Feeds posts do not use listing allowances.',
      'The Shop owner must also follow the RoundStore Terms of Use and operating rules.',
    ],
  ),
  (
    title: '2. Eligibility',
    body: [
      'The Shop owner is an individual aged 18 or over with full legal capacity, or a household business or company lawfully established in Vietnam.',
      'Application details, addresses and verification documents must be accurate, truthful and kept up to date. A shop name is optional; leaving it blank uses the account owner\'s display name.',
      'A Shop owner who trades regularly is responsible for registering the business and declaring and paying taxes under Vietnamese law on e-commerce businesses.',
    ],
  ),
  (
    title: '3. Shop Professional trial and payment',
    body: [
      'Submitting an application is free. Each account receives one 30-day Shop Professional trial when its application is approved.',
      'After the trial, the Shop owner may prepay for Shop Professional with the RoundStore points wallet (1 point equals VND 1,000). The monthly price, minimum and maximum prepaid months, amount due and new expiry date are shown using the current configuration before payment is confirmed.',
      'The paid period follows any active trial or paid period, as shown in the quote. Without renewal, the account returns to Personal when Shop Professional expires; its Business plan continues until its own expiry date.',
    ],
  ),
  (
    title: '4. Review, Partner badge and verification',
    body: [
      'After submission, the application waits for review. RoundStore checks the details and any custom shop name; names must not contain phone numbers, web links, misleading claims or impersonate other brands or organisations.',
      'An approved shop shows the "Partner" badge on its profile and listings while Shop Professional is active. Posting on Feeds and buying Spotlight require an active Shop Professional trial or paid period.',
      'The Shop owner may send a business licence and tax code to get verified (tick and certificate code). Verification is optional and can be done later.',
      'RoundStore may remove the Partner or verification badge if the details are no longer accurate or the Shop owner breaches this agreement.',
    ],
  ),
  (
    title: '5. Shop owner obligations',
    body: [
      'Only sell goods and services that may lawfully be traded; no prohibited, counterfeit, smuggled, infringing or untraceable goods.',
      'Describe condition, origin and price truthfully and honour delivery, warranty and return commitments to buyers.',
      'Respect consumer rights under the Law on Protection of Consumer Rights and handle buyer complaints promptly.',
      'Feed posts must be truthful, not spam or harass, and not contain unlawful or offensive content.',
      'Protect buyers\' personal data obtained through RoundStore and use it only for the transaction.',
    ],
  ),
  (
    title: '6. RoundStore rights and obligations',
    body: [
      'RoundStore keeps the platform running and provides the shop page and Shop Professional features according to the approval status and active period shown in the app.',
      'RoundStore may moderate or hide listings and posts, and suspend or close a Shop account that breaches this agreement, the operating rules or the law, and cooperates with competent authorities when required.',
      'RoundStore is not the seller in transactions between the Shop owner and buyers.',
    ],
  ),
  (
    title: '7. Personal data',
    body: [
      'Verification documents are stored privately, visible only to the Shop owner and RoundStore moderators, and used only to verify the shop.',
      'RoundStore processes the Shop owner\'s personal data under Vietnamese personal data protection law and the RoundStore Privacy Policy.',
    ],
  ),
  (
    title: '8. Term and termination',
    body: [
      'This agreement takes effect when the Shop owner accepts it and submits the free application. Shop Professional features become available upon approval for the duration of the trial or paid period.',
      'The Shop owner may ask support to close the Shop account at any time; obligations to buyers that arose earlier still apply.',
      'When RoundStore amends this agreement the new version is announced in the app; continuing to use the Shop account means accepting it.',
    ],
  ),
  (
    title: '9. Governing law and disputes',
    body: [
      'This agreement is governed by the laws of the Socialist Republic of Vietnam.',
      'Disputes are first resolved by negotiation or mediation; failing that, either party may bring the dispute to a competent court in Vietnam.',
    ],
  ),
];
