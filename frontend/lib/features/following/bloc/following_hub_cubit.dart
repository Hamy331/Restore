import 'package:flutter_bloc/flutter_bloc.dart';
import 'package:restore/features/account/models/profile_models.dart';
import 'package:restore/features/account/repositories/profile_repository.dart';
import 'package:restore/features/feeds/models/feed_models.dart';
import 'package:restore/features/feeds/repositories/feeds_repository.dart';
import 'package:restore/features/partners/models/followed_partner.dart';
import 'package:restore/features/partners/repositories/partner_following_repository.dart';
import 'package:restore/shared/models/listing_card_item.dart';
import 'package:restore/shared/models/paged_result.dart';

import 'following_hub_state.dart';

/// Trang "Đang theo dõi" (lối tắt ở trang chủ): tin mới của Đối tác đang theo
/// dõi, lọc theo từng Đối tác, người đang theo dõi và gợi ý Đối tác. Chưa theo
/// dõi Đối tác nào thì là màn gợi ý.
class FollowingHubCubit extends Cubit<FollowingHubState> {
  FollowingHubCubit(
    this._partners, {
    ProfileRepository? profiles,
    FeedsRepository? feeds,
  }) : _profiles = profiles,
       _feeds = feeds,
       super(const FollowingHubState());

  /// Số bài đăng của người mình theo dõi hiện trên trang
  static const int postCount = 6;

  final PartnerFollowingRepository _partners;

  /// Null thì bỏ qua khu "Người bạn theo dõi"
  final ProfileRepository? _profiles;

  /// Null thì bỏ qua khu bài đăng của người mình theo dõi
  final FeedsRepository? _feeds;
  final Set<String> _pending = {};

  /// Tăng mỗi lần tải lưới tin để bỏ kết quả về muộn
  int _requestId = 0;

  @override
  void emit(FollowingHubState state) {
    if (!isClosed) super.emit(state);
  }

  /// [showLoading] false khi kéo để làm mới. Giữ Đối tác đang lọc nếu vẫn còn
  /// theo dõi.
  Future<void> load({bool showLoading = true}) async {
    if (showLoading) emit(state.copyWith(status: FollowingHubStatus.loading));
    final requestId = ++_requestId;
    try {
      final (partners, suggestions, people, posts) = await (
        _partners.followedPartners(),
        _partners.suggestions().catchError((_) => const <PartnerSuggestion>[]),
        _loadPeople(),
        _loadPosts(),
      ).wait;
      final selected =
          partners.items.any((s) => s.id == state.selectedPartnerId)
          ? state.selectedPartnerId
          : null;
      final listings = partners.items.isEmpty
          ? const PagedResult<ListingCardItem>.empty()
          : await _listings(selected, 1);
      if (requestId != _requestId) return;
      emit(
        FollowingHubState(
          status: FollowingHubStatus.ready,
          partners: partners.items,
          partnerTotal: partners.totalItems ?? partners.items.length,
          people: people?.items ?? const [],
          peopleTotal: people?.total ?? 0,
          myId: people?.myId,
          suggestions: suggestions,
          posts: posts,
          selectedPartnerId: selected,
          listings: listings.items,
          page: listings.page,
          hasMore: listings.hasMore,
        ),
      );
    } catch (_) {
      if (requestId != _requestId) return;
      if (showLoading || state.status != FollowingHubStatus.ready) {
        emit(state.copyWith(status: FollowingHubStatus.failure));
      }
    }
  }

  Future<({List<FollowUser> items, int total, String myId})?>
  _loadPeople() async {
    final profiles = _profiles;
    if (profiles == null) return null;
    try {
      final me = await profiles.getMe();
      final page = await profiles.follows(me.id, FollowListKind.following);
      return (items: page.items, total: me.followingCount, myId: me.id);
    } catch (_) {
      return null;
    }
  }

  /// Lỗi bảng tin không làm hỏng cả trang, chỉ ẩn khu bài đăng
  Future<List<FeedPost>> _loadPosts() async {
    final feeds = _feeds;
    if (feeds == null) return const [];
    try {
      final page = await feeds.posts(following: true);
      return page.items.take(postCount).toList();
    } catch (_) {
      return const [];
    }
  }

  Future<PagedResult<ListingCardItem>> _listings(String? partnerId, int page) =>
      partnerId == null
      ? _partners.followedListings(page: page)
      : _partners.partnerListings(partnerId, page: page);

  /// Lọc lưới tin theo Đối tác [partnerId], null là mọi Đối tác
  Future<void> selectPartner(String? partnerId) async {
    if (partnerId == state.selectedPartnerId) return;
    final requestId = ++_requestId;
    emit(
      state.copyWith(
        selectedPartnerId: () => partnerId,
        isLoadingListings: true,
        isLoadingMore: false,
      ),
    );
    try {
      final result = await _listings(partnerId, 1);
      if (requestId != _requestId) return;
      emit(
        state.copyWith(
          listings: result.items,
          page: result.page,
          hasMore: result.hasMore,
          isLoadingListings: false,
        ),
      );
    } catch (_) {
      if (requestId == _requestId) {
        emit(state.copyWith(isLoadingListings: false));
      }
    }
  }

  Future<void> loadMore() async {
    if (!state.hasMore ||
        state.isLoadingMore ||
        state.isLoadingListings ||
        state.status != FollowingHubStatus.ready) {
      return;
    }
    final requestId = _requestId;
    emit(state.copyWith(isLoadingMore: true));
    try {
      final result = await _listings(state.selectedPartnerId, state.page + 1);
      if (requestId != _requestId) return;
      emit(
        state.copyWith(
          listings: [...state.listings, ...result.items],
          page: result.page,
          hasMore: result.hasMore,
          isLoadingMore: false,
        ),
      );
    } catch (_) {
      if (requestId == _requestId) emit(state.copyWith(isLoadingMore: false));
    }
  }

  /// Theo dõi / bỏ theo dõi một Đối tác gợi ý ngay trên thẻ
  Future<void> toggleSuggestion(PartnerSuggestion suggestion) async {
    if (!_pending.add(suggestion.id)) return;
    final following = !suggestion.partner.isFollowing;
    syncSuggestion(suggestion.id, following);
    try {
      await _partners.setFollowing(suggestion.id, following);
    } catch (_) {
      syncSuggestion(suggestion.id, !following);
    } finally {
      _pending.remove(suggestion.id);
    }
  }

  /// Cập nhật thẻ gợi ý khi đổi theo dõi ở nơi khác (VD trang cá nhân)
  void syncSuggestion(String partnerId, bool following) => emit(
    state.copyWith(
      suggestions: [
        for (final s in state.suggestions)
          s.id == partnerId ? s.withFollowing(following) : s,
      ],
    ),
  );

  Future<void> toggleFavorite(ListingCardItem item) async {
    final id = item.listing.id;
    final favorite = !item.isFavorite;
    syncFavorite(id, favorite);
    try {
      await _partners.setFavorite(id, favorite);
    } catch (_) {
      syncFavorite(id, !favorite);
    }
  }

  void syncFavorite(String listingId, bool favorite) => emit(
    state.copyWith(
      listings: [
        for (final item in state.listings)
          item.listing.id == listingId
              ? item.copyWith(isFavorite: favorite)
              : item,
      ],
    ),
  );
}
