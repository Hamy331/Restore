/// Một câu trả lời của trợ lý: JSON `reply` trong sự kiện SSE `done`
/// (hoặc trong lịch sử chat).
class AssistantReply {
  const AssistantReply({
    required this.text,
    this.listings = const [],
    this.sources = const [],
    this.suggestions = const [],
  });
  final String text;

  /// Thẻ tin đăng tìm được (tối đa 5)
  final List<ListingCard> listings;

  /// Tài liệu được dẫn trong câu trả lời; số [1] trong [text] là thứ tự ở đây
  final List<KnowledgeSource> sources;

  /// Gợi ý nhanh: bấm là gửi luôn câu đó
  final List<String> suggestions;

  /// Lịch sử chat cũ còn mã `[nguồn:id]` trong câu; mã này không dành cho
  /// người đọc
  static final _sourceCode = RegExp(r'\s*\[(?:nguồn|source):[^\]]+\]');

  factory AssistantReply.fromJson(Map<String, dynamic> json) => AssistantReply(
    text: (json['text'] as String).replaceAll(_sourceCode, ''),
    listings: [
      for (final item in json['listings'] as List)
        ListingCard.fromJson(item as Map<String, dynamic>),
    ],
    sources: [
      for (final item in json['sources'] as List)
        KnowledgeSource.fromJson(item as Map<String, dynamic>),
    ],
    suggestions: (json['suggestions'] as List?)?.cast<String>() ?? const [],
  );
}

/// Thẻ tin trong câu trả lời (khớp kiểu `ListingCard` ở backend).
/// Lịch sử chat cũ chỉ có id, title, price, areaLabel nên các trường còn lại
/// có thể trống.
class ListingCard {
  const ListingCard({
    required this.id,
    required this.title,
    required this.price,
    this.areaLabel = '',
    this.image,
    this.condition,
    this.isFree = false,
    this.highlights = const [],
    this.match,
  });
  final String id;
  final String title;

  /// Giá dạng chuỗi số, VD "8500000"
  final String price;
  final String areaLabel;

  /// Ảnh bìa
  final String? image;

  /// Mã tình trạng, VD "LIKE_NEW"
  final String? condition;
  final bool isFree;

  /// Tối đa 3 thông số nổi bật, VD "Dung lượng: 128 GB"
  final List<String> highlights;

  /// "exact" = đúng sản phẩm hỏi, "related" = cùng loại
  final String? match;

  bool get isRelated => match == 'related';

  factory ListingCard.fromJson(Map<String, dynamic> json) => ListingCard(
    id: json['id'] as String,
    title: json['title'] as String,
    price: '${json['price']}',
    areaLabel: json['areaLabel'] as String? ?? '',
    image: json['image'] as String?,
    condition: json['condition'] as String?,
    isFree: json['isFree'] == true,
    highlights: (json['highlights'] as List?)?.cast<String>() ?? const [],
    match: json['match'] as String?,
  );
}

/// Một tài liệu trong kho tri thức (RAG) được trích làm nguồn
class KnowledgeSource {
  const KnowledgeSource({
    required this.id,
    required this.title,
    required this.sections,
  });
  final String id;
  final String title;

  /// Các mục được dẫn trong tài liệu
  final List<SourceSection> sections;

  factory KnowledgeSource.fromJson(
    Map<String, dynamic> json,
  ) => KnowledgeSource(
    id: json['id'] as String,
    title: json['title'] as String,
    sections: [
      for (final item in json['sections'] as List? ?? const [])
        SourceSection.fromJson(item as Map<String, dynamic>),
      // Lịch sử chat cũ chỉ có một đoạn chữ, không có tên mục
      if (json['sections'] == null) SourceSection(text: json['text'] as String),
    ],
  );
}

/// Một mục được dẫn. [quotes] là những dòng của [text] mà câu trả lời dựa vào.
class SourceSection {
  const SourceSection({
    this.title = '',
    required this.text,
    this.quotes = const [],
  });
  final String title;
  final String text;
  final List<String> quotes;

  factory SourceSection.fromJson(Map<String, dynamic> json) => SourceSection(
    title: json['title'] as String,
    text: json['text'] as String,
    quotes: (json['quotes'] as List).cast<String>(),
  );
}

/// Một lượt hỏi: câu người dùng gửi và câu trả lời (null khi đang chờ hoặc lỗi)
class AssistantTurn {
  const AssistantTurn({required this.id, required this.input, this.reply});

  /// Cũng là requestId gửi lên máy chủ: thử lại dùng đúng id này
  final String id;
  final String input;
  final AssistantReply? reply;
}
