// Dữ liệu giả cho test: tách từ lib/features/search/repositories/search_repository.dart
import 'package:restore/core/utils/helpers/vietnamese_text.dart';
import '../home/home_mock_data.dart';
import '../listings/mock_favorite_store.dart';
import 'search_mock_data.dart';
import 'package:restore/features/search/models/search_history_entry.dart';
import 'package:restore/features/search/models/search_user_item.dart';
import 'package:restore/features/search/repositories/search_repository.dart';
import '../shared/listing_filter_mock_data.dart';
import 'package:restore/shared/models/listing_card_item.dart';
import 'package:restore/shared/models/listing_filter.dart';
import 'package:restore/shared/models/paged_result.dart';

/// Đọc dữ liệu mẫu, có độ trễ giả lập để UI xử lý trạng thái tải.
/// Lịch sử giữ trong bộ nhớ nên còn nguyên khi mở lại trang tìm kiếm.
class MockSearchRepository implements SearchRepository {
  MockSearchRepository({this.latency = const Duration(milliseconds: 400)});

  final Duration latency;

  static const int _historyLimit = 10;
  static List<SearchHistoryEntry>? _history;
  static int _nextHistoryId = 100;

  List<SearchHistoryEntry> get _store => _history ??= [
    for (final json in SearchMockData.history(DateTime.now()))
      SearchHistoryEntry.fromJson(json),
  ];

  @override
  Future<List<String>> getTrending() async {
    await Future<void>.delayed(latency);
    return SearchMockData.trending;
  }

  @override
  Future<List<String>> getSuggestions(String query) async {
    await Future<void>.delayed(const Duration(milliseconds: 150));
    return SearchMockData.keywords
        .where((keyword) => VietnameseText.matches(keyword, query))
        .take(SearchRepository.suggestionLimit)
        .toList();
  }

  @override
  Future<List<SearchHistoryEntry>> getHistory() async => List.of(_store);

  @override
  Future<void> deleteHistory(String id) async =>
      _store.removeWhere((entry) => entry.id == id);

  @override
  Future<void> clearHistory() async => _store.clear();

  @override
  Future<PagedResult<ListingCardItem>> search(
    String query,
    ListingFilter filter, {
    int page = 1,
  }) async {
    await Future<void>.delayed(latency);
    if (page == 1) _remember(query);

    // Khớp khi tiêu đề chứa đủ mọi từ đã gõ (không phân biệt dấu)
    final words = VietnameseText.normalize(query).split(' ');
    final matches = <ListingCardItem>[];
    for (final json in HomeMockData.listings(DateTime.now())) {
      final item = ListingCardItem.fromJson(json);
      final listing = item.listing;
      final title = VietnameseText.normalize(listing.title);
      if (!words.every(title.contains)) continue;
      if (!filter.matches(listing)) continue;
      matches.add(
        item.copyWith(isFavorite: MockFavoriteStore.contains(listing.id)),
      );
    }

    // Tin không có giá xếp cuối khi sắp theo giá
    int byPrice(ListingCardItem a, ListingCardItem b, {bool desc = false}) {
      final pa = a.listing.price;
      final pb = b.listing.price;
      if (pa == null || pb == null) {
        return pa == null ? (pb == null ? 0 : 1) : -1;
      }
      return desc ? pb.compareTo(pa) : pa.compareTo(pb);
    }

    final epoch = DateTime.fromMillisecondsSinceEpoch(0);
    int byNewest(ListingCardItem a, ListingCardItem b) =>
        (b.listing.createdAt ?? epoch).compareTo(a.listing.createdAt ?? epoch);

    // Phù hợp nhất: tiêu đề bắt đầu bằng từ khoá lên trước, sau đó tin mới
    final normalizedQuery = VietnameseText.normalize(query);
    int byRelevance(ListingCardItem a, ListingCardItem b) {
      bool starts(ListingCardItem item) => VietnameseText.normalize(
        item.listing.title,
      ).startsWith(normalizedQuery);
      final diff = (starts(b) ? 1 : 0) - (starts(a) ? 1 : 0);
      return diff != 0 ? diff : byNewest(a, b);
    }

    matches.sort(switch (filter.sort) {
      ListingSort.relevance => byRelevance,
      ListingSort.newest || ListingSort.nearest => byNewest,
      ListingSort.priceLow => byPrice,
      ListingSort.priceHigh => (a, b) => byPrice(a, b, desc: true),
    });

    const size = SearchRepository.pageSize;
    final start = (page - 1) * size;
    return PagedResult(
      items: matches.skip(start).take(size).toList(),
      page: page,
      hasMore: start + size < matches.length,
    );
  }

  @override
  Future<void> setFavorite(String listingId, bool favorite) async {
    MockFavoriteStore.set(listingId, favorite);
  }

  @override
  Future<PagedResult<SearchUserItem>> searchUsers(
    String query, {
    int page = 1,
    int limit = SearchRepository.accountPageSize,
  }) async {
    await Future<void>.delayed(const Duration(milliseconds: 200));
    final q = _AccountQuery(query);
    if (q.isEmpty) return q.page(const [], page, limit);
    bool byUsername(SearchUserItem user) =>
        _AccountQuery.usernameKey(user.username).contains(q.handle);
    final matches =
        [
              for (final json in SearchMockData.users)
                SearchUserItem.fromJson({
                  ...json,
                  if (_userFollowing[json['id']] case final following?)
                    'isFollowing': following,
                }),
            ]
            .where(
              (user) =>
                  byUsername(user) ||
                  (!q.usernameOnly && q.nameMatches(user.fullName)),
            )
            .toList();
    int rank(SearchUserItem user) {
      final key = _AccountQuery.usernameKey(user.username);
      if (key == q.handle) return 0;
      if (key.startsWith(q.handle)) return 1;
      return q.nameStarts(user.fullName) ? 2 : 3;
    }

    matches.sort((a, b) {
      final diff = rank(a) - rank(b);
      if (diff != 0) return diff;
      final followers = b.followerCount - a.followerCount;
      return followers != 0 ? followers : a.fullName.compareTo(b.fullName);
    });
    return q.page(matches, page, limit);
  }

  /// Người dùng mẫu đang được theo dõi (ghi đè `isFollowing` trong mock data)
  static final Map<String, bool> _userFollowing = {};

  @override
  Future<void> setUserFollowing(String userId, bool following) async =>
      _userFollowing[userId] = following;

  /// Đưa từ khoá lên đầu lịch sử, bỏ bản trùng (không phân biệt dấu)
  void _remember(String query) {
    final keyword = query.trim();
    if (keyword.isEmpty) return;
    final key = VietnameseText.normalize(keyword);
    _store
      ..removeWhere((entry) => VietnameseText.normalize(entry.keyword) == key)
      ..insert(
        0,
        SearchHistoryEntry(
          id: 'search-${_nextHistoryId++}',
          keyword: keyword,
          searchedAt: DateTime.now(),
        ),
      );
    if (_store.length > _historyLimit) _store.removeLast();
  }
}

/// Cách server so khớp tên / username, cho dữ liệu mẫu
class _AccountQuery {
  _AccountQuery(String query)
    : words = _words(query),
      usernameOnly = query.trim().startsWith('@');

  final List<String> words;
  final bool usernameOnly;

  String get phrase => words.join(' ');
  String get handle => words.join();
  bool get isEmpty => words.isEmpty;

  static List<String> _words(String query) => VietnameseText.normalize(query)
      .replaceAll(RegExp(r'[^a-z0-9]+'), ' ')
      .trim()
      .split(' ')
      .where((word) => word.isNotEmpty)
      .toList();

  /// Username bỏ ký tự đặc biệt, VD "lan.decor" → "landecor"
  static String usernameKey(String username) =>
      username.toLowerCase().replaceAll(RegExp(r'[^a-z0-9]'), '');

  bool nameMatches(String name) {
    final folded = VietnameseText.normalize(name);
    return words.every(folded.contains);
  }

  bool nameStarts(String name) =>
      VietnameseText.normalize(name).startsWith(phrase);

  PagedResult<T> page<T>(List<T> matches, int page, int limit) {
    final start = (page - 1) * limit;
    return PagedResult(
      items: matches.skip(start).take(limit).toList(),
      page: page,
      hasMore: start + limit < matches.length,
      totalItems: matches.length,
    );
  }
}
