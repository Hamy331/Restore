import 'package:equatable/equatable.dart';
import 'package:restore/features/account/models/profile_models.dart';
import 'package:restore/features/feeds/models/feed_models.dart';
import 'package:restore/features/partners/models/followed_partner.dart';
import 'package:restore/shared/models/listing_card_item.dart';

enum FollowingHubStatus { loading, ready, failure }

class FollowingHubState extends Equatable {
  const FollowingHubState({
    this.status = FollowingHubStatus.loading,
    this.partners = const [],
    this.partnerTotal = 0,
    this.people = const [],
    this.peopleTotal = 0,
    this.myId,
    this.suggestions = const [],
    this.posts = const [],
    this.selectedPartnerId,
    this.listings = const [],
    this.page = 0,
    this.hasMore = false,
    this.isLoadingListings = false,
    this.isLoadingMore = false,
  });

  final FollowingHubStatus status;

  /// Đối tác đang theo dõi (trang đầu), dùng cho hàng lọc theo Đối tác
  final List<FollowedPartner> partners;
  final int partnerTotal;

  /// Người đang theo dõi (trang đầu) và tổng số
  final List<FollowUser> people;
  final int peopleTotal;

  /// Id của mình, để mở trang danh sách theo dõi
  final String? myId;

  /// Đối tác gợi ý theo dõi
  final List<PartnerSuggestion> suggestions;

  /// Bài đăng mới trên Bảng tin của những người mình theo dõi
  final List<FeedPost> posts;

  /// Đối tác đang lọc, null là mọi Đối tác
  final String? selectedPartnerId;

  final List<ListingCardItem> listings;
  final int page;
  final bool hasMore, isLoadingListings, isLoadingMore;

  /// Chưa theo dõi Đối tác nào: trang chuyển sang màn gợi ý
  bool get isOnboarding => partners.isEmpty;

  /// Số Đối tác đã bấm theo dõi ngay trên màn gợi ý
  int get followedFromSuggestions =>
      suggestions.where((s) => s.partner.isFollowing).length;

  /// Tổng tin mới trong 7 ngày của các Đối tác đang theo dõi
  int get newListingCount =>
      partners.fold(0, (sum, item) => sum + item.newListingCount);

  FollowedPartner? get selectedPartner {
    for (final item in partners) {
      if (item.id == selectedPartnerId) return item;
    }
    return null;
  }

  FollowingHubState copyWith({
    FollowingHubStatus? status,
    List<FollowedPartner>? partners,
    int? partnerTotal,
    List<FollowUser>? people,
    int? peopleTotal,
    String? myId,
    List<PartnerSuggestion>? suggestions,
    List<FeedPost>? posts,
    String? Function()? selectedPartnerId,
    List<ListingCardItem>? listings,
    int? page,
    bool? hasMore,
    bool? isLoadingListings,
    bool? isLoadingMore,
  }) => FollowingHubState(
    status: status ?? this.status,
    partners: partners ?? this.partners,
    partnerTotal: partnerTotal ?? this.partnerTotal,
    people: people ?? this.people,
    peopleTotal: peopleTotal ?? this.peopleTotal,
    myId: myId ?? this.myId,
    suggestions: suggestions ?? this.suggestions,
    posts: posts ?? this.posts,
    selectedPartnerId: selectedPartnerId == null
        ? this.selectedPartnerId
        : selectedPartnerId(),
    listings: listings ?? this.listings,
    page: page ?? this.page,
    hasMore: hasMore ?? this.hasMore,
    isLoadingListings: isLoadingListings ?? this.isLoadingListings,
    isLoadingMore: isLoadingMore ?? this.isLoadingMore,
  );

  @override
  List<Object?> get props => [
    status,
    partners,
    partnerTotal,
    people,
    peopleTotal,
    myId,
    suggestions,
    posts,
    selectedPartnerId,
    listings,
    page,
    hasMore,
    isLoadingListings,
    isLoadingMore,
  ];
}
