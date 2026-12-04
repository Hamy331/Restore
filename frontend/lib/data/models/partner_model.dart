import 'package:equatable/equatable.dart';
import 'package:restore/core/network/media_url.dart';

import 'partner_policy.dart';

/// Thẻ Đối tác RoundStore (`GET /partners/overview`, `/partners/following`):
/// người bán Professional có hồ sơ giấy phép kinh doanh đã duyệt. Không có
/// trang cửa hàng riêng, bấm thẻ mở trang cá nhân `/users/:id`.
class PartnerModel extends Equatable {
  final String id;
  final String fullName;
  final String username;
  final String? avatarUrl;

  /// Ảnh bìa trang cá nhân (chỉ người bán Professional)
  final String? coverUrl;
  final double ratingAverage;
  final int ratingCount;
  final int followerCount;

  /// Số tin đang bán
  final int listingCount;
  final bool isFollowing;
  final bool isProfessional;
  final bool isPartner;
  final PartnerPolicy? partnerPolicy;

  /// Lần được duyệt Đối tác gần nhất (mục "Đối tác mới")
  final DateTime? partnerSince;

  const PartnerModel({
    required this.id,
    required this.fullName,
    this.username = '',
    this.avatarUrl,
    this.coverUrl,
    this.ratingAverage = 0,
    this.ratingCount = 0,
    this.followerCount = 0,
    this.listingCount = 0,
    this.isFollowing = false,
    this.isProfessional = true,
    this.isPartner = true,
    this.partnerPolicy,
    this.partnerSince,
  });

  factory PartnerModel.fromJson(Map<String, dynamic> json) => PartnerModel(
    id: '${json['id']}',
    fullName: json['fullName'] as String? ?? '',
    username: json['username'] as String? ?? '',
    avatarUrl: resolveMediaUrl(json['avatarUrl'] as String?),
    coverUrl: resolveMediaUrl(json['coverUrl'] as String?),
    ratingAverage: (json['ratingAverage'] as num?)?.toDouble() ?? 0,
    ratingCount: (json['ratingCount'] as num?)?.toInt() ?? 0,
    followerCount: (json['followerCount'] as num?)?.toInt() ?? 0,
    listingCount: (json['listingCount'] as num?)?.toInt() ?? 0,
    isFollowing: json['isFollowing'] == true,
    isProfessional: json['isProfessional'] != false,
    isPartner: json['isPartner'] != false,
    partnerPolicy: PartnerPolicy.fromJson(json['partnerPolicy']),
    partnerSince: DateTime.tryParse('${json['partnerSince'] ?? ''}'),
  );

  /// Đổi trạng thái theo dõi, số người theo dõi tăng / giảm theo
  PartnerModel withFollowing(bool following) {
    if (following == isFollowing) return this;
    final count = followerCount + (following ? 1 : -1);
    return copyWith(
      isFollowing: following,
      followerCount: count < 0 ? 0 : count,
    );
  }

  PartnerModel copyWith({bool? isFollowing, int? followerCount}) =>
      PartnerModel(
        id: id,
        fullName: fullName,
        username: username,
        avatarUrl: avatarUrl,
        coverUrl: coverUrl,
        ratingAverage: ratingAverage,
        ratingCount: ratingCount,
        followerCount: followerCount ?? this.followerCount,
        listingCount: listingCount,
        isFollowing: isFollowing ?? this.isFollowing,
        isProfessional: isProfessional,
        isPartner: isPartner,
        partnerPolicy: partnerPolicy,
        partnerSince: partnerSince,
      );

  @override
  List<Object?> get props => [
    id,
    fullName,
    username,
    avatarUrl,
    coverUrl,
    ratingAverage,
    ratingCount,
    followerCount,
    listingCount,
    isFollowing,
    isProfessional,
    isPartner,
    partnerPolicy,
    partnerSince,
  ];
}
