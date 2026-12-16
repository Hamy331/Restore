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

  /// Đoạn tài liệu trong kho tri thức đã dùng để trả lời
  final List<KnowledgeSource> sources;

  /// Gợi ý nhanh: bấm là gửi luôn câu đó
  final List<String> suggestions;

  factory AssistantReply.fromJson(Map<String, dynamic> json) => AssistantReply(
    text: json['text'] as String,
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

/// Một đoạn tài liệu trong kho tri thức (RAG) được trích làm nguồn
class KnowledgeSource {
  const KnowledgeSource({
    required this.id,
    required this.title,
    required this.text,
  });
  final String id;
  final String title;
  final String text;

  factory KnowledgeSource.fromJson(Map<String, dynamic> json) =>
      KnowledgeSource(
        id: json['id'] as String,
        title: json['title'] as String,
        text: json['text'] as String,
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
