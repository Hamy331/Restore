import 'package:equatable/equatable.dart';
import 'package:restore/shared/models/listing_card_item.dart';

import '../../models/followed_partner.dart';

enum FollowingFeedStatus { loading, ready, failure }

class FollowingFeedState extends Equatable {
  const FollowingFeedState({
    this.status = FollowingFeedStatus.loading,
    this.partners = const [],
    this.partnerTotal = 0,
    this.listings = const [],
    this.page = 0,
    this.hasMore = false,
    this.isLoadingMore = false,
  });

  final FollowingFeedStatus status;

  /// Trang đầu các Đối tác đang theo dõi, hiện thành một dải ở đầu trang
  final List<FollowedPartner> partners;
  final int partnerTotal;

  /// Tin mới nhất của các Đối tác đó
  final List<ListingCardItem> listings;
  final int page;
  final bool hasMore, isLoadingMore;

  FollowingFeedState copyWith({
    FollowingFeedStatus? status,
    List<FollowedPartner>? partners,
    int? partnerTotal,
    List<ListingCardItem>? listings,
    int? page,
    bool? hasMore,
    bool? isLoadingMore,
  }) => FollowingFeedState(
    status: status ?? this.status,
    partners: partners ?? this.partners,
    partnerTotal: partnerTotal ?? this.partnerTotal,
    listings: listings ?? this.listings,
    page: page ?? this.page,
    hasMore: hasMore ?? this.hasMore,
    isLoadingMore: isLoadingMore ?? this.isLoadingMore,
  );

  @override
  List<Object?> get props => [
    status,
    partners,
    partnerTotal,
    listings,
    page,
    hasMore,
    isLoadingMore,
  ];
}
