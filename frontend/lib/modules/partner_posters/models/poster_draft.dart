import 'package:equatable/equatable.dart';

/// Nội dung thuê poster (tạo mới) hoặc sửa poster đang chờ duyệt
class PosterDraft extends Equatable {
  const PosterDraft({
    required this.title,
    required this.imageUrl,
    required this.days,
    this.listingId,
    this.startsAt,
  });

  final String title;

  /// Đường dẫn ảnh đã tải lên (`/api/v1/media/posters/...`)
  final String imageUrl;

  /// Gói 3 / 7 / 14 ngày
  final int days;

  /// null = bấm poster mở trang cá nhân Đối tác
  final String? listingId;

  /// null = chạy ngay khi được duyệt
  final DateTime? startsAt;

  Map<String, dynamic> toJson() => {
    'title': title,
    'imageUrl': imageUrl,
    'days': days,
    'listingId': ?listingId,
    if (startsAt != null) 'startsAt': startsAt!.toUtc().toIso8601String(),
  };

  /// Sửa poster đang chờ duyệt: chỉ nội dung, lịch và gói giữ nguyên
  Map<String, dynamic> toUpdateJson() => {
    'title': title,
    'imageUrl': imageUrl,
    'listingId': listingId,
  };

  @override
  List<Object?> get props => [title, imageUrl, days, listingId, startsAt];
}
