import 'package:restore/core/constants/app_icons.dart';

import 'policy_content.dart';

typedef _T = PolicyText;

/// Hai tài liệu pháp lý của trang `/legal`
enum LegalDocumentId {
  terms('terms'),
  privacy('privacy');

  const LegalDocumentId(this.slug);
  final String slug;

  static LegalDocumentId fromSlug(String? slug) =>
      values.firstWhere((d) => d.slug == slug, orElse: () => terms);
}

class LegalDocument {
  const LegalDocument({
    required this.id,
    required this.title,
    required this.sections,
  });

  final LegalDocumentId id;
  final PolicyText title;

  /// Mỗi mục là một đề mục đánh số trong mục lục "Trong trang này"
  final List<PolicySection> sections;
}

const legalEffectiveDate = policyEffectiveDate;

const termsDocument = LegalDocument(
  id: LegalDocumentId.terms,
  title: _T('Điều khoản người dùng', 'Terms of use'),
  sections: [
    PolicySection(
      id: 'account',
      icon: AppIcons.user,
      title: _T('Tài khoản của bạn', 'Your account'),
      blocks: [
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
            'RoundStore có thể tạm khoá tài khoản vi phạm Chính sách RoundStore.',
            'RoundStore may suspend accounts that break the RoundStore policies.',
          ),
        ]),
      ],
    ),
    PolicySection(
      id: 'trading',
      icon: AppIcons.listings,
      title: _T('Đăng tin và giao dịch', 'Listings and trades'),
      blocks: [
        PolicyParagraph(
          _T(
            'RoundStore kết nối người mua và người bán. Hai bên tự thoả thuận gặp mặt, giao hàng và thanh toán; RoundStore không phải bên bán và không giữ tiền hộ.',
            'RoundStore connects buyers and sellers. Both sides arrange the meet-up, delivery and payment themselves; RoundStore is not the seller and does not hold money for anyone.',
          ),
        ),
        PolicyBullets([
          _T(
            'Tin đăng phải đúng với món đồ: ảnh thật, mô tả và giá rõ ràng.',
            'Listings must match the item: real photos, a clear description and price.',
          ),
          _T(
            'Không đăng hàng cấm, hàng giả hoặc nội dung vi phạm quy tắc.',
            'Do not list banned or counterfeit goods or content that breaks the rules.',
          ),
          _T(
            'Đề nghị giá đã chấp nhận chỉ ghi nhận thoả thuận để mở quyền đánh giá.',
            'An accepted offer only records the agreement so both sides can review each other.',
          ),
        ]),
      ],
    ),
    PolicySection(
      id: 'credits',
      icon: AppIcons.wallet,
      title: _T('Xu và dịch vụ trả phí', 'Points and paid services'),
      blocks: [
        PolicyBullets([
          _T(
            'Xu được nạp qua cổng thanh toán VNPAY và chỉ dùng cho dịch vụ của RoundStore.',
            'Points are topped up via the VNPAY payment gateway and can only be spent on RoundStore services.',
          ),
          _T(
            'Xu không đổi lại thành tiền. Xu giữ khi gửi tin được hoàn nếu tin bị từ chối.',
            'Points cannot be exchanged for cash. Points held for a listing are refunded if it is rejected.',
          ),
          _T(
            'Tài khoản chuyên nghiệp và gói Business trả trước, không hoàn khi dừng giữa kỳ.',
            'Professional accounts and Business plans are prepaid and not refunded if stopped mid-term.',
          ),
        ]),
      ],
    ),
    PolicySection(
      id: 'content',
      icon: AppIcons.image,
      title: _T('Nội dung bạn đăng', 'Content you post'),
      blocks: [
        PolicyParagraph(
          _T(
            'Bạn giữ quyền với ảnh, video và mô tả mình đăng. Khi đăng, bạn cho phép RoundStore hiển thị nội dung đó trong ứng dụng và trên web. RoundStore có thể gỡ nội dung vi phạm.',
            'You keep the rights to the photos, videos and descriptions you post. By posting, you let RoundStore show that content in the app and on the web. RoundStore may remove content that breaks the rules.',
          ),
        ),
      ],
    ),
    PolicySection(
      id: 'liability',
      icon: AppIcons.shield,
      title: _T('Giới hạn trách nhiệm', 'Limitation of liability'),
      blocks: [
        PolicyParagraph(
          _T(
            'RoundStore không bảo đảm chất lượng hàng hoá giữa các thành viên. Khi có tranh chấp, hãy báo cáo hoặc gửi yêu cầu hỗ trợ để RoundStore xem xét theo Chính sách RoundStore.',
            'RoundStore does not guarantee goods traded between members. If something goes wrong, report it or send a support request and RoundStore will look into it under the RoundStore policies.',
          ),
        ),
      ],
    ),
    PolicySection(
      id: 'changes',
      icon: AppIcons.calendar,
      title: _T('Thay đổi điều khoản', 'Changes to these terms'),
      blocks: [
        PolicyParagraph(
          _T(
            'Khi điều khoản thay đổi, RoundStore báo trong ứng dụng trước ngày có hiệu lực. Tiếp tục dùng RoundStore sau ngày đó nghĩa là bạn đồng ý với điều khoản mới.',
            'When these terms change, RoundStore lets you know in the app before they take effect. Using RoundStore after that date means you accept the new terms.',
          ),
        ),
      ],
    ),
  ],
);

const privacyDocument = LegalDocument(
  id: LegalDocumentId.privacy,
  title: _T('Chính sách dữ liệu cá nhân', 'Personal data policy'),
  sections: [
    PolicySection(
      id: 'stored',
      icon: AppIcons.lock,
      title: _T('Dữ liệu RoundStore lưu', 'Data RoundStore keeps'),
      blocks: [
        PolicyBullets([
          _T(
            'Tài khoản: tên hiển thị, ảnh đại diện, số điện thoại để xác minh.',
            'Account: display name, profile photo and a phone number for verification.',
          ),
          _T(
            'Tin đăng: ảnh, video, mô tả, giá và khu vực bạn chọn.',
            'Listings: photos, videos, description, price and the area you choose.',
          ),
          _T(
            'Tin nhắn chat giữa bạn và người mua hoặc người bán.',
            'Chat messages between you and buyers or sellers.',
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
      ],
    ),
    PolicySection(
      id: 'visibility',
      icon: AppIcons.user,
      title: _T('Ai xem được', 'Who can see it'),
      blocks: [
        PolicyTable(
          (_T('Ai', 'Who'), _T('Thấy gì', 'What they see')),
          [
            (
              _T('Mọi người', 'Everyone'),
              _T(
                'Tên hiển thị, ảnh, tin đăng, đánh giá đã công khai, ngày tham gia.',
                'Display name, photo, listings, published reviews and join date.',
              ),
            ),
            (
              _T('Người bạn chat', 'People you chat with'),
              _T('Nội dung cuộc chat với bạn.', 'The chat they have with you.'),
            ),
            (
              _T('Quản trị viên', 'Administrators'),
              _T(
                'Đoạn chat liên quan khi xử lý báo cáo; giấy tờ khi duyệt hồ sơ Đối tác.',
                'Related chats when handling a report; documents when reviewing a Partner application.',
              ),
            ),
          ],
        ),
      ],
    ),
    PolicySection(
      id: 'use',
      icon: AppIcons.info,
      title: _T('RoundStore dùng dữ liệu để', 'How RoundStore uses data'),
      blocks: [
        PolicyBullets([
          _T(
            'Hiện tin đăng, gợi ý tin gần bạn và tìm kiếm.',
            'Show listings, suggest items near you and power search.',
          ),
          _T(
            'Xác minh số điện thoại và duyệt hồ sơ Đối tác.',
            'Verify phone numbers and review Partner applications.',
          ),
          _T('Xử lý báo cáo và vi phạm.', 'Handle reports and violations.'),
          _T(
            'Ghi nhận xu và dịch vụ bạn đã mua.',
            'Record your points and the services you bought.',
          ),
        ]),
      ],
    ),
    PolicySection(
      id: 'rights',
      icon: AppIcons.shield,
      title: _T('Quyền của bạn', 'Your rights'),
      blocks: [
        PolicyBullets([
          _T(
            'Sửa hồ sơ, ẩn hoặc xoá tin đăng bất cứ lúc nào.',
            'Edit your profile, hide or delete listings at any time.',
          ),
          _T(
            'Tắt quyền vị trí trong cài đặt của thiết bị.',
            'Turn off location access in your device settings.',
          ),
          _T(
            'Gửi yêu cầu hỗ trợ để hỏi về dữ liệu của bạn hoặc yêu cầu xoá tài khoản.',
            'Send a support request to ask about your data or to delete your account.',
          ),
        ]),
      ],
    ),
  ],
);

const legalDocuments = [termsDocument, privacyDocument];

LegalDocument legalDocument(LegalDocumentId id) =>
    legalDocuments.firstWhere((d) => d.id == id);
