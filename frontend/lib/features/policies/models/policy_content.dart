import 'content/community_policies.dart';
import 'content/legal_policies.dart';
import 'content/paid_policies.dart';
import 'content/trading_policies.dart';
import 'policy_models.dart';

export 'policy_models.dart';

/// Toàn bộ chính sách, theo thứ tự đọc trước / sau và thứ tự trong từng nhóm
const policies = <Policy>[
  listingsPolicy,
  prohibitedPolicy,
  offersPolicy,
  safetyPolicy,
  reviewsPolicy,
  conductPolicy,
  reportsPolicy,
  servicesPolicy,
  sellersPolicy,
  rankingPolicy,
  termsPolicy,
  privacyPolicy,
];

/// Id chủ đề cũ đã gộp vào chính sách khác; link đã gửi trước đây vẫn mở được
const _mergedIds = {
  'overview': 'terms',
  'changes': 'terms',
  'violations': 'reports',
};

/// Chính sách theo id trên link, null nếu không có (mở trang danh mục)
Policy? findPolicy(String? id) {
  final target = _mergedIds[id] ?? id;
  for (final policy in policies) {
    if (policy.id == target) return policy;
  }
  return null;
}

/// Chính sách ứng với một tài liệu trong kho của trợ lý AI. Tên tài liệu có thể
/// có thêm phần đầu, VD "Chính sách RoundStore: Trả giá".
Policy? findPolicyByTitle(String title) {
  final name = title.trim().toLowerCase();
  for (final policy in policies) {
    if (name.endsWith(policy.title.vi.toLowerCase())) return policy;
  }
  return null;
}

/// Câu hỏi hay gặp trên trang danh mục, kèm chính sách trả lời đầy đủ
class PolicyFaq {
  const PolicyFaq(this.question, this.answer, this.policyId);
  final PolicyText question;
  final PolicyText answer;
  final String policyId;
}

const policyFaqs = [
  PolicyFaq(
    PolicyText(
      'Người bán không trả lời đề nghị thì sao?',
      'What if the seller never answers my offer?',
    ),
    PolicyText(
      'Đề nghị tự hết hiệu lực sau 72 giờ. Bạn có thể gửi đề nghị mới.',
      'It expires after 72 hours. You can then send a new one.',
    ),
    'offers',
  ),
  PolicyFaq(
    PolicyText(
      'Tin bị từ chối có được hoàn xu không?',
      'Do I get points back for a rejected listing?',
    ),
    PolicyText(
      'Có. Xu đang giữ cho tin đó được hoàn về ví.',
      'Yes. Points held for that listing go back to your wallet.',
    ),
    'services',
  ),
  PolicyFaq(
    PolicyText(
      'Tôi đánh giá rồi, sao chưa thấy hiện?',
      'I left a review. Why is it not showing?',
    ),
    PolicyText(
      'Đánh giá hiện khi cả hai đã gửi, hoặc sau 7 ngày kể từ đánh giá đầu tiên.',
      'Reviews appear once both are in, or 7 days after the first one.',
    ),
    'reviews',
  ),
  PolicyFaq(
    PolicyText(
      'Tôi không đồng ý với một quyết định kiểm duyệt?',
      'What if I disagree with a moderation decision?',
    ),
    PolicyText(
      'Bạn được khiếu nại mỗi quyết định một lần, trong 14 ngày.',
      'You can appeal each decision once, within 14 days.',
    ),
    'reports',
  ),
];
