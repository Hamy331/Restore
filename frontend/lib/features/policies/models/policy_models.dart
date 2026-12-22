import 'package:flutter/widgets.dart';
import 'package:restore/core/utils/helpers/vietnamese_text.dart';

/// Một câu chữ hai ngôn ngữ
class PolicyText {
  const PolicyText(this.vi, this.en);

  /// Chữ giống nhau ở cả hai ngôn ngữ (số tiền, tên gói)
  const PolicyText.same(String text) : vi = text, en = text;

  final String vi;
  final String en;

  String of(bool vi) => vi ? this.vi : en;
}

sealed class PolicyBlock {
  const PolicyBlock();
}

class PolicyParagraph extends PolicyBlock {
  const PolicyParagraph(this.text);
  final PolicyText text;
}

class PolicySubheading extends PolicyBlock {
  const PolicySubheading(this.text);
  final PolicyText text;
}

class PolicyBullets extends PolicyBlock {
  const PolicyBullets(this.items);
  final List<PolicyText> items;
}

/// Bảng: ô đầu mỗi dòng là tên dòng. [flex] là tỉ lệ bề rộng các cột,
/// [numeric] canh phải các cột sau cột đầu (bảng giá).
class PolicyTable extends PolicyBlock {
  const PolicyTable({
    required this.flex,
    required this.header,
    required this.rows,
    this.numeric = false,
  });
  final List<int> flex;
  final List<PolicyText> header;
  final List<List<PolicyText>> rows;
  final bool numeric;
}

/// Các bước nối tiếp nhau (luồng mua bán, ví dụ đánh giá)
class PolicySteps extends PolicyBlock {
  const PolicySteps(this.steps);
  final List<(PolicyText, PolicyText)> steps;
}

class PolicyNote extends PolicyBlock {
  const PolicyNote(this.text, {this.warning = false});
  final PolicyText text;
  final bool warning;
}

/// Một đề mục trong bài, cũng là một dòng của "Trong bài này"
class PolicySection {
  const PolicySection(this.title, this.blocks);
  final PolicyText title;
  final List<PolicyBlock> blocks;

  /// Tên mục trên link (`&at=khi-nao-duoc-hoan-xu`), giống nhau ở hai ngôn ngữ
  String get slug => slugOf(title.vi);

  static String slugOf(String title) => VietnameseText.normalize(
    title,
  ).replaceAll(RegExp('[^a-z0-9]+'), '-').replaceAll(RegExp(r'^-|-$'), '');
}

/// Nhóm chính sách trên trang danh mục, theo đúng thứ tự hiển thị
enum PolicyGroup {
  trading(PolicyText('Mua bán', 'Buying and selling')),
  community(PolicyText('An toàn và cộng đồng', 'Safety and community')),
  paid(PolicyText('Dịch vụ trả phí', 'Paid services')),
  legal(PolicyText('Pháp lý và dữ liệu', 'Legal and data'));

  const PolicyGroup(this.title);
  final PolicyText title;
}

/// Một chính sách, mở bằng `/policies?section=<id>`
class Policy {
  const Policy({
    required this.id,
    required this.group,
    required this.icon,
    required this.title,
    required this.summary,
    required this.lead,
    required this.sections,
    required this.related,
    this.facts = const [],
    this.revised = true,
    this.revisedDate = policyRevisedDate,
  });

  final String id;
  final PolicyGroup group;
  final IconData icon;
  final PolicyText title;

  /// Một dòng mô tả trên trang danh mục
  final PolicyText summary;

  /// Đoạn mở đầu của bài
  final PolicyText lead;

  /// Con số cần nhớ (số, giải thích) ngay dưới đoạn mở đầu
  final List<(PolicyText, PolicyText)> facts;
  final List<PolicySection> sections;

  /// Id các chính sách liên quan
  final List<String> related;

  /// Nội dung được soạn lại ngày [revisedDate]; false = giữ nguyên bản
  /// có hiệu lực từ [policyEffectiveDate]
  final bool revised;

  /// Ngày soạn lại gần nhất; bài sửa sau đợt chung thì ghi ngày riêng
  final PolicyText revisedDate;
}

const policyEffectiveDate = PolicyText('28/11/2026', '28 Nov 2026');
const policyRevisedDate = PolicyText('22/12/2026', '22 Dec 2026');
