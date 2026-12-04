import 'package:equatable/equatable.dart';
import 'package:restore/core/network/media_url.dart';

/// Poster Đối tác đang chạy (`GET /partners/posters`, trang cá nhân Đối tác):
/// hiện ở banner trang chủ sau banner admin (nhãn "Tài trợ"), đầu mục Đối Tác
/// RoundStore và dải poster trên trang cá nhân. Bấm thì mở [listingId], không
/// có tin thì mở trang cá nhân của Đối tác.
class RunningPosterModel extends Equatable {
  final String id;
  final String title;
  final String imageUrl;
  final DateTime? startsAt;
  final DateTime? endsAt;
  final String? listingId;
  final String partnerId;
  final String partnerName;
  final String? partnerUsername;
  final String? partnerAvatarUrl;

  const RunningPosterModel({
    required this.id,
    required this.title,
    required this.imageUrl,
    this.startsAt,
    this.endsAt,
    this.listingId,
    required this.partnerId,
    this.partnerName = '',
    this.partnerUsername,
    this.partnerAvatarUrl,
  });

  factory RunningPosterModel.fromJson(Map<String, dynamic> json) {
    final partner = json['partner'] is Map
        ? Map<String, dynamic>.from(json['partner'] as Map)
        : const <String, dynamic>{};
    final image = json['imageUrl'] as String? ?? '';
    return RunningPosterModel(
      id: '${json['id']}',
      title: json['title'] as String? ?? '',
      // Ảnh mẫu trong assets của app giữ nguyên đường dẫn
      imageUrl: image.startsWith('assets/')
          ? image
          : resolveMediaUrl(image) ?? image,
      startsAt: DateTime.tryParse('${json['startsAt'] ?? ''}'),
      endsAt: DateTime.tryParse('${json['endsAt'] ?? ''}'),
      listingId: json['listingId'] as String?,
      partnerId: '${partner['id'] ?? ''}',
      partnerName: partner['fullName'] as String? ?? '',
      partnerUsername: partner['username'] as String?,
      partnerAvatarUrl: resolveMediaUrl(partner['avatarUrl'] as String?),
    );
  }

  static List<RunningPosterModel> listFromJson(Object? json) => [
    if (json is List)
      for (final item in json)
        if (item is Map)
          RunningPosterModel.fromJson(Map<String, dynamic>.from(item)),
  ];

  @override
  List<Object?> get props => [
    id,
    title,
    imageUrl,
    startsAt,
    endsAt,
    listingId,
    partnerId,
    partnerName,
    partnerUsername,
    partnerAvatarUrl,
  ];
}
