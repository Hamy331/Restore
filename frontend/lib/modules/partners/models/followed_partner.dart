import 'package:equatable/equatable.dart';
import 'package:restore/data/models/partner_model.dart';
import 'package:restore/shared/models/listing_card_item.dart';

/// Đối tác người dùng đang theo dõi (`GET /partners/following`): thẻ Đối tác
/// kèm `followedAt` và `newListingCount` (tin đăng 7 ngày qua).
class FollowedPartner extends Equatable {
  final PartnerModel partner;
  final int newListingCount;
  final DateTime? followedAt;

  const FollowedPartner({
    required this.partner,
    this.newListingCount = 0,
    this.followedAt,
  });

  factory FollowedPartner.fromJson(Map<String, dynamic> json) =>
      FollowedPartner(
        partner: PartnerModel.fromJson({...json, 'isFollowing': true}),
        newListingCount: (json['newListingCount'] as num?)?.toInt() ?? 0,
        followedAt: DateTime.tryParse('${json['followedAt'] ?? ''}'),
      );

  String get id => partner.id;

  FollowedPartner withFollowing(bool following) => FollowedPartner(
    partner: partner.withFollowing(following),
    newListingCount: newListingCount,
    followedAt: followedAt,
  );

  @override
  List<Object?> get props => [partner, newListingCount, followedAt];
}

/// Vì sao Đối tác được gợi ý theo dõi
enum PartnerSuggestionReason {
  /// Đối tác bán đúng danh mục những tin mình hay lưu
  matchesInterest,

  /// Đối tác nhiều người theo dõi
  popular;

  static PartnerSuggestionReason parse(Object? value) =>
      value == 'MATCHES_INTEREST' ? matchesInterest : popular;
}

/// Đối tác gợi ý theo dõi (`GET /partners/following/suggestions`): thẻ Đối tác
/// kèm `reason` và tối đa 3 tin xem trước (`previews`).
class PartnerSuggestion extends Equatable {
  final PartnerModel partner;
  final PartnerSuggestionReason reason;
  final List<ListingCardItem> previews;

  const PartnerSuggestion({
    required this.partner,
    this.reason = PartnerSuggestionReason.popular,
    this.previews = const [],
  });

  factory PartnerSuggestion.fromJson(Map<String, dynamic> json) =>
      PartnerSuggestion(
        partner: PartnerModel.fromJson(json),
        reason: PartnerSuggestionReason.parse(json['reason']),
        previews: [
          for (final preview in json['previews'] as List? ?? const [])
            ListingCardItem.fromJson(Map<String, dynamic>.from(preview as Map)),
        ],
      );

  String get id => partner.id;

  PartnerSuggestion withFollowing(bool following) => PartnerSuggestion(
    partner: partner.withFollowing(following),
    reason: reason,
    previews: previews,
  );

  @override
  List<Object?> get props => [partner, reason, previews];
}
