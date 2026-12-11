import 'package:equatable/equatable.dart';

/// Độ dài tiêu đề / nội dung khớp `ticketBody` ở backend
const supportSubjectMin = 5;
const supportSubjectMax = 160;
const supportContentMin = 5;
const supportContentMax = 4000;

/// Ảnh đính kèm tối đa khi gửi yêu cầu, khớp `TICKET_IMAGES_MAX` ở backend
const supportImagesMax = 5;

DateTime _date(Object? value) =>
    (value is String ? DateTime.tryParse(value) : null) ??
    DateTime.fromMillisecondsSinceEpoch(0);

class SupportMessage extends Equatable {
  const SupportMessage({
    required this.id,
    required this.isAdmin,
    required this.content,
    required this.createdAt,
    this.images = const [],
  });

  final String id;
  final bool isAdmin;
  final String content;
  final DateTime createdAt;

  /// Ảnh người dùng đính kèm (`/api/v1/media/support/...`, chỉ chủ yêu cầu và admin xem được)
  final List<String> images;

  factory SupportMessage.fromJson(Map<String, dynamic> json) => SupportMessage(
    id: '${json['id']}',
    isAdmin: json['isAdmin'] == true,
    content: json['content'] as String? ?? '',
    createdAt: _date(json['createdAt']),
    images: [
      for (final image in json['images'] as List? ?? const [])
        if (image is String && image.isNotEmpty) image,
    ],
  );

  @override
  List<Object?> get props => [id, isAdmin, content, createdAt, images];
}

/// Yêu cầu hỗ trợ của người dùng (`GET /content/tickets`), tin nhắn cũ trước mới
class SupportTicket extends Equatable {
  const SupportTicket({
    required this.id,
    required this.subject,
    required this.resolved,
    required this.messages,
    required this.updatedAt,
  });

  final String id;
  final String subject;
  final bool resolved;
  final List<SupportMessage> messages;
  final DateTime updatedAt;

  DateTime get createdAt =>
      messages.isEmpty ? updatedAt : messages.first.createdAt;

  /// Lần RoundStore trả lời gần nhất, null nếu chưa trả lời
  DateTime? get lastReplyAt {
    for (final message in messages.reversed) {
      if (message.isAdmin) return message.createdAt;
    }
    return null;
  }

  factory SupportTicket.fromJson(Map<String, dynamic> json) => SupportTicket(
    id: '${json['id']}',
    subject: json['subject'] as String? ?? '',
    resolved: json['status'] == 'RESOLVED',
    messages: [
      for (final item in json['messages'] as List? ?? const [])
        if (item is Map)
          SupportMessage.fromJson(Map<String, dynamic>.from(item)),
    ],
    updatedAt: _date(json['updatedAt']),
  );

  @override
  List<Object?> get props => [id, subject, resolved, messages, updatedAt];
}

/// Một tài liệu hướng dẫn khớp từ khoá (`GET /content/knowledge/search`)
class HelpArticle extends Equatable {
  const HelpArticle({required this.title, required this.content});

  final String title;
  final String content;

  factory HelpArticle.fromJson(Map<String, dynamic> json) => HelpArticle(
    title: json['title'] as String? ?? '',
    content: json['content'] as String? ?? '',
  );

  @override
  List<Object?> get props => [title, content];
}
