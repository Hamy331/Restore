import 'package:restore/core/constants/app_icons.dart';

import '../policy_models.dart';

typedef _T = PolicyText;

const termsPolicy = Policy(
  id: 'terms',
  group: PolicyGroup.legal,
  icon: AppIcons.info,
  title: _T('Điều khoản sử dụng', 'Terms of use'),
  summary: _T(
    'Vai trò của RoundStore, tài khoản và trách nhiệm các bên.',
    'What RoundStore does, your account and who is responsible.',
  ),
  lead: _T(
    'RoundStore kết nối người mua và người bán đồ cũ. Hai bên tự thỏa thuận gặp mặt, giao hàng và thanh toán. RoundStore không phải bên bán và không giữ tiền hộ.',
    'RoundStore connects people buying and selling pre-loved items. Both sides arrange the meet-up, delivery and payment themselves. RoundStore is not the seller and does not hold money for anyone.',
  ),
  sections: [
    PolicySection(_T('RoundStore hoạt động thế nào', 'How RoundStore works'), [
      PolicySteps([
        (
          _T('Xem tin và nhắn tin', 'Browse and chat'),
          _T(
            'Hỏi thêm về sản phẩm trong chat của tin đăng.',
            'Ask about the item in the listing\'s chat.',
          ),
        ),
        (
          _T('Gửi đề nghị giá', 'Make an offer'),
          _T(
            'Người mua đề nghị một mức giá, có thể bằng giá niêm yết.',
            'The buyer offers a price, which can be the listed price.',
          ),
        ),
        (
          _T('Người bán chấp nhận', 'Seller accepts'),
          _T(
            'RoundStore ghi nhận thỏa thuận và mở quyền đánh giá cho cả hai.',
            'RoundStore records the agreement and opens reviews for both sides.',
          ),
        ),
        (
          _T('Hai bên tự giao dịch', 'Meet and trade'),
          _T(
            'Gặp mặt, giao hàng và thanh toán theo thỏa thuận riêng.',
            'Meet, hand over and pay as you agreed.',
          ),
        ),
        (
          _T('Đánh giá nhau', 'Review each other'),
          _T(
            'Đánh giá được giữ kín cho đến khi cả hai gửi hoặc đủ 7 ngày.',
            'Reviews stay hidden until both are in or 7 days have passed.',
          ),
        ),
      ]),
      PolicyNote(
        _T(
          'Chấp nhận đề nghị là ghi nhận thỏa thuận về giá để mở quyền đánh giá. Đây không phải hợp đồng mua bán và không xác nhận hàng đã được giao.',
          'Accepting an offer records a price agreement so both sides can review each other. It is not a sales contract and does not confirm the item was handed over.',
        ),
      ),
    ]),
    PolicySection(_T('Tài khoản của bạn', 'Your account'), [
      PolicyBullets([
        _T(
          'Dùng thông tin thật khi đăng ký và xác minh số điện thoại của chính bạn.',
          'Sign up with real details and verify a phone number that is yours.',
        ),
        _T(
          'Giữ bí mật mật khẩu. RoundStore không bao giờ hỏi mật khẩu hay mã OTP.',
          'Keep your password secret. RoundStore never asks for your password or OTP.',
        ),
        _T(
          'Mỗi người dùng một tài khoản. Tài khoản không được bán hay cho người khác dùng.',
          'One account per person. Accounts cannot be sold or handed to someone else.',
        ),
        _T(
          'RoundStore có thể tạm khóa tài khoản vi phạm chính sách.',
          'RoundStore may suspend accounts that break the policies.',
        ),
      ]),
    ]),
    PolicySection(_T('Nội dung bạn đăng', 'Content you post'), [
      PolicyParagraph(
        _T(
          'Bạn giữ quyền với ảnh, video và mô tả mình đăng. Khi đăng, bạn cho phép RoundStore hiển thị nội dung đó trong ứng dụng và trên web. RoundStore có thể gỡ nội dung vi phạm.',
          'You keep the rights to the photos, videos and descriptions you post. By posting, you let RoundStore show that content in the app and on the web. RoundStore may remove content that breaks the rules.',
        ),
      ),
    ]),
    PolicySection(_T('Giới hạn trách nhiệm', 'Limitation of liability'), [
      PolicyParagraph(
        _T(
          'RoundStore không bảo đảm chất lượng hàng hóa giữa các thành viên. Khi có tranh chấp, hãy báo cáo hoặc gửi yêu cầu hỗ trợ để RoundStore xem xét.',
          'RoundStore does not guarantee goods traded between members. If something goes wrong, report it or send a support request and RoundStore will look into it.',
        ),
      ),
    ]),
    PolicySection(_T('Thay đổi chính sách', 'Policy changes'), [
      PolicyBullets([
        _T(
          'Chính sách được cập nhật trên trang này kèm ngày áp dụng hoặc ngày cập nhật.',
          'Updates are posted here with their effective or revision date.',
        ),
        _T(
          'Thay đổi lớn được thông báo trong ứng dụng ít nhất 7 ngày trước khi áp dụng.',
          'Major changes are announced in the app at least 7 days before they apply.',
        ),
        _T(
          'Tiếp tục dùng RoundStore sau ngày áp dụng nghĩa là bạn đồng ý với nội dung mới.',
          'Using RoundStore after that date means you accept the new terms.',
        ),
      ]),
    ]),
  ],
  related: ['privacy', 'services', 'reports'],
);

const privacyPolicy = Policy(
  id: 'privacy',
  group: PolicyGroup.legal,
  icon: AppIcons.lock,
  title: _T('Dữ liệu cá nhân', 'Personal data'),
  summary: _T(
    'RoundStore lưu gì, ai xem được và cách yêu cầu xóa.',
    'What RoundStore keeps, who can see it and how to ask for deletion.',
  ),
  lead: _T(
    'Trang này cho biết RoundStore lưu dữ liệu gì, dùng vào việc gì, ai xem được và quyền của bạn với dữ liệu đó.',
    'This page explains what data RoundStore keeps, what it is used for, who can see it and your rights over it.',
  ),
  sections: [
    PolicySection(_T('Dữ liệu RoundStore lưu', 'Data RoundStore keeps'), [
      PolicyBullets([
        _T(
          'Tài khoản: tên hiển thị, ảnh đại diện, email, số điện thoại và địa chỉ nếu bạn nhập.',
          'Account: display name, profile photo, email, phone number, and address if you add one.',
        ),
        _T(
          'Tin đăng: ảnh, video, mô tả, giá và khu vực bạn chọn.',
          'Listings: photos, videos, description, price and the area you choose.',
        ),
        _T(
          'Tin nhắn chat giữa bạn và người mua hoặc người bán, cùng hội thoại với trợ lý AI.',
          'Chat messages between you and buyers or sellers, and conversations with the AI assistant.',
        ),
        _T(
          'Lịch sử tìm kiếm, tin đã lưu và tin đã xem.',
          'Search history, saved listings and viewed listings.',
        ),
        _T(
          'Vị trí gần đúng, chỉ khi bạn cho phép, để hiện tin gần bạn.',
          'Approximate location, only if you allow it, to show listings near you.',
        ),
        _T(
          'Lịch sử nạp và dùng xu, gói đã mua.',
          'Point top-ups and spending, and the plans you bought.',
        ),
        _T(
          'Hồ sơ Đối tác: tên doanh nghiệp, mã số thuế và ảnh giấy phép.',
          'Partner applications: business name, tax code and licence photos.',
        ),
      ]),
    ]),
    PolicySection(_T('RoundStore dùng dữ liệu để', 'How data is used'), [
      PolicyBullets([
        _T(
          'Hiện tin đăng, gợi ý tin phù hợp và tìm kiếm.',
          'Show listings, suggest relevant items and power search.',
        ),
        _T(
          'Xác minh số điện thoại và duyệt hồ sơ Đối tác.',
          'Verify phone numbers and review Partner applications.',
        ),
        _T(
          'Kiểm tra tin đăng, xử lý báo cáo và vi phạm.',
          'Check listings and handle reports and violations.',
        ),
        _T(
          'Ghi nhận xu và dịch vụ bạn đã mua.',
          'Record your points and the services you bought.',
        ),
      ]),
    ]),
    PolicySection(_T('Ai xem được', 'Who can see it'), [
      PolicyTable(
        flex: [2, 3],
        header: [_T('Ai', 'Who'), _T('Thấy gì', 'What they see')],
        rows: [
          [
            _T('Mọi người', 'Everyone'),
            _T(
              'Tên hiển thị, ảnh, tin đăng, đánh giá đã công khai, ngày tham gia',
              'Display name, photo, listings, published reviews and join date',
            ),
          ],
          [
            _T('Người bạn chat', 'People you chat with'),
            _T('Nội dung cuộc chat với bạn', 'The chat they have with you'),
          ],
          [
            _T('Quản trị viên', 'Administrators'),
            _T(
              'Đoạn chat liên quan khi xử lý báo cáo; giấy tờ khi duyệt hồ sơ Đối tác',
              'Related chats when handling a report; documents when reviewing a Partner application',
            ),
          ],
        ],
      ),
      PolicyParagraph(
        _T(
          'Chỉ chia sẻ số điện thoại hoặc địa chỉ trong chat khi bạn đã sẵn sàng giao dịch.',
          'Only share your phone number or address in chat once you are ready to trade.',
        ),
      ),
    ]),
    PolicySection(_T('Dịch vụ bên thứ ba', 'Third-party services'), [
      PolicyTable(
        flex: [2, 3],
        header: [
          _T('Dịch vụ', 'Service'),
          _T('Dữ liệu được gửi', 'Data that is sent'),
        ],
        rows: [
          [
            _T.same('Google Gemini'),
            _T(
              'Ảnh, tiêu đề, mô tả khi kiểm tra hoặc soạn tin; câu hỏi bạn gửi trợ lý AI',
              'Photos, title and description when checking or drafting a listing; questions you send to the AI assistant',
            ),
          ],
          [
            _T.same('Google Firebase'),
            _T(
              'Số điện thoại khi xác minh, tài khoản Google khi đăng nhập, mã thiết bị để gửi thông báo',
              'Phone number for verification, Google account at sign-in, device token for notifications',
            ),
          ],
          [
            _T.same('VNPAY'),
            _T('Thông tin đơn nạp xu', 'Your top-up order details'),
          ],
        ],
      ),
    ]),
    PolicySection(_T('Quyền của bạn', 'Your rights'), [
      PolicyBullets([
        _T(
          'Sửa hồ sơ, ẩn hoặc xóa tin đăng bất cứ lúc nào.',
          'Edit your profile, hide or delete listings at any time.',
        ),
        _T('Xóa lịch sử tìm kiếm.', 'Clear your search history.'),
        _T(
          'Tắt quyền vị trí trong cài đặt của thiết bị.',
          'Turn off location access in your device settings.',
        ),
        _T(
          'Gửi yêu cầu hỗ trợ để hỏi về dữ liệu của bạn hoặc yêu cầu xóa tài khoản.',
          'Send a support request to ask about your data or to delete your account.',
        ),
      ]),
    ]),
  ],
  related: ['terms', 'safety', 'conduct'],
);
