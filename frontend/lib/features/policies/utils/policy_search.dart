import 'package:restore/core/utils/helpers/vietnamese_text.dart';

import '../models/policy_content.dart';

/// Chính sách khớp [query], không phân biệt dấu. Ưu tiên tên và mô tả: mỗi từ
/// gõ vào phải là đầu của một từ ("dang tin" ra Đăng bán và quản lý tin).
/// Không có thì tìm nguyên cụm trong nội dung bài ("thuốc lá").
List<Policy> searchPolicies(String query, bool vi) {
  final phrase = VietnameseText.normalize(query);
  if (phrase.isEmpty) return policies;
  final keys = phrase.split(' ');
  final byTitle = [
    for (final policy in policies)
      if (_matchesWords(
        '${policy.title.of(vi)} ${policy.summary.of(vi)}',
        keys,
      ))
        policy,
  ];
  if (byTitle.isNotEmpty) return byTitle;
  return [
    for (final policy in policies)
      if (_plainText(policy, vi).contains(phrase)) policy,
  ];
}

bool _matchesWords(String text, List<String> keys) {
  final words = VietnameseText.normalize(text).split(RegExp('[^a-z0-9]+'));
  return keys.every((key) => words.any((word) => word.startsWith(key)));
}

String _plainText(Policy policy, bool vi) => VietnameseText.normalize(
  [
    policy.lead,
    for (final section in policy.sections) ...[
      section.title,
      for (final block in section.blocks) ..._texts(block),
    ],
  ].map((text) => text.of(vi)).join(' '),
);

Iterable<PolicyText> _texts(PolicyBlock block) => switch (block) {
  PolicyParagraph(:final text) ||
  PolicySubheading(:final text) ||
  PolicyNote(:final text) => [text],
  PolicyBullets(:final items) => items,
  PolicyTable(:final header, :final rows) => [
    ...header,
    for (final row in rows) ...row,
  ],
  PolicySteps(:final steps) => [
    for (final (title, body) in steps) ...[title, body],
  ],
};
