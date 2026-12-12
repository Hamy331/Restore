// Dữ liệu giả cho test: tách từ lib/features/listings/repositories/listings_repository.dart
import 'package:restore/core/config/dev_plan_override.dart';
import 'package:restore/data/models/category_model.dart';
import 'package:restore/data/models/enums/listing_status.dart';
import 'package:restore/data/models/listing_model.dart';
import 'package:restore/data/models/listing_revision_model.dart';
import '../home/home_mock_data.dart';
import 'mock_posting_quota_store.dart';
import 'package:restore/features/listings/models/draft_quota.dart';
import 'package:restore/features/listings/models/listing_draft.dart';
import 'package:restore/features/listings/models/posting_quota.dart';
import 'package:restore/features/listings/repositories/listings_repository.dart';
import 'package:restore/shared/models/geo_point.dart';
import 'package:restore/shared/models/paged_result.dart';

/// Bản giả lập lưu trong bộ nhớ để làm UI trước khi có API
class MockListingsRepository implements ListingsRepository {
  MockListingsRepository({this.latency = const Duration(milliseconds: 600)});

  final Duration latency;
  static final Map<String, ListingDraft> _store = {};

  /// Bản sửa chờ duyệt của tin đã duyệt (giống ListingRevision ở backend)
  static final Map<String, ListingDraft> _edits = {};
  static final Set<String> _favorites = {};
  static int _nextId = 0;
  ListingModel _model(ListingDraft draft, {bool withEdit = true}) =>
      ListingModel(
        id: draft.id!,
        ownerId: 'mock-user',
        title: draft.title,
        description: draft.description,
        price: draft.price,
        images: draft.images,
        categoryId: draft.categoryId,
        condition: draft.condition,
        status: draft.status,
        isFree: draft.isFree,
        isNegotiable: !draft.isFree && !draft.fixedPrice,
        multipleUnits: draft.multipleUnits,
        meetUp: draft.meetUp,
        address: draft.address,
        attributes: draft.attributes,
        sellerName: 'Bạn',
        sellerType: draft.sellerType.name.toUpperCase(),
        updatedAt: draft.updatedAt,
        pendingEdit: !withEdit || _edits[draft.id] == null
            ? null
            : ListingRevisionModel(
                status: ListingRevisionStatus.pending,
                submittedAt: _edits[draft.id]!.updatedAt,
                content: _model(
                  _edits[draft.id]!.copyWith(status: draft.status),
                  withEdit: false,
                ),
              ),
      );
  @override
  Future<PagedResult<ListingModel>> mine({int page = 1, String? status}) async {
    // Tin mẫu chưa có hạn hiển thị nên bộ lọc EXPIRED (tin ẩn đã quá hạn) luôn rỗng
    final rows =
        _store.values
            .where(
              (draft) =>
                  status == null ||
                  (status != 'EXPIRED' && draft.status.apiValue == status),
            )
            .map(_model)
            .toList()
          // Giống API: mới sửa trước
          ..sort(
            (a, b) => (b.updatedAt ?? DateTime(0)).compareTo(
              a.updatedAt ?? DateTime(0),
            ),
          );
    return PagedResult(
      items: rows.skip((page - 1) * 20).take(20).toList(),
      page: page,
      hasMore: page * 20 < rows.length,
    );
  }

  @override
  Future<ListingModel> detail(String id) async => _store[id] != null
      ? _model(_store[id]!)
      : ListingModel.fromJson(
          HomeMockData.listings(
            DateTime.now(),
          ).firstWhere((item) => item['id'] == id),
        );
  @override
  Future<void> changeStatus(
    String id,
    ListingStatus status, {
    bool payWithCredits = false,
  }) async {
    _store[id] = (await getDraft(id)).copyWith(status: status);
  }

  @override
  Future<void> extend(String id, int days) async {}

  @override
  Future<BoostResult> boost(String id, {int days = 1}) async =>
      const BoostResult(free: false, credits: 4, freeLeft: 0);

  @override
  Future<DateTime?> feature(String id, String packageId) async =>
      DateTime.now().add(const Duration(days: 1));

  @override
  Future<void> deleteDraft(String id) async {
    _store.remove(id);
  }

  @override
  Future<PagedResult<ListingModel>> browse({
    int page = 1,
    String q = '',
    String categoryId = '',
    GeoPoint? nearby,
  }) async {
    final rows = HomeMockData.listings(DateTime.now())
        .map(ListingModel.fromJson)
        .where(
          (item) =>
              item.title.toLowerCase().contains(q.toLowerCase()) &&
              (categoryId.isEmpty || item.categoryId == categoryId),
        )
        .toList();
    return PagedResult(
      items: rows.skip((page - 1) * 20).take(20).toList(),
      page: page,
      hasMore: page * 20 < rows.length,
    );
  }

  @override
  Future<List<ListingModel>> favorites() async => (await browse()).items
      .where((item) => _favorites.contains(item.id))
      .toList();
  @override
  Future<void> setFavorite(String id, bool favorite) async {
    favorite ? _favorites.add(id) : _favorites.remove(id);
  }

  @override
  Future<bool> isFavorite(String id) async => _favorites.contains(id);

  @override
  Future<ListingDraft> getDraft(String id) async =>
      _store[id] ?? (throw StateError('Không tìm thấy nháp.'));

  @override
  Future<ListingModel> getOwned(String id) async {
    await Future<void>.delayed(latency);
    final stored = _store[id];
    if (stored != null) return _model(stored);
    // Tin mẫu trên trang chủ: coi như tin của tôi để thử luồng sửa tin
    final sample = await detail(id);
    _store[id] = ListingDraft.fromListing(sample);
    return _model(_store[id]!);
  }

  @override
  Future<void> discardEdit(String id) async {
    await Future<void>.delayed(latency);
    _edits.remove(id);
  }

  @override
  Future<void> deleteListing(String id) async {
    await Future<void>.delayed(latency);
    _store.remove(id);
    _edits.remove(id);
  }

  @override
  Future<DraftQuota> draftQuota() async => DraftQuota(
    used: _store.values
        .where((draft) => draft.status == ListingStatus.draft)
        .length,
    limit: DraftQuota.mockLimitFor(DevPlanOverride.plan.value),
  );

  String _newId() =>
      'listing_${DateTime.now().microsecondsSinceEpoch}_${_nextId++}';

  @override
  Future<ListingDraft> saveDraft(
    ListingDraft draft,
    CategoryModel? category,
  ) async {
    await Future<void>.delayed(latency);
    // Backend cũng chặn khi đã giữ đủ số tin nháp của gói
    if (_store[draft.id]?.status != ListingStatus.draft &&
        (await draftQuota()).isFull) {
      throw ListingSaveException(draft, const DraftLimitReachedException());
    }
    final saved = draft.copyWith(
      id: draft.id ?? _newId(),
      status: ListingStatus.draft,
      updatedAt: DateTime.now(),
    );
    _store[saved.id!] = saved;
    return saved;
  }

  @override
  Future<ListingDraft> publish(
    ListingDraft draft,
    CategoryModel? category, {
    bool payWithCredits = false,
    bool allowDuplicate = false,
    bool acceptFlags = false,
  }) async {
    await Future<void>.delayed(latency);
    // Sửa tin đã duyệt: lưu bản sửa chờ duyệt, tin vẫn giữ bản cũ
    final current = _store[draft.id];
    if (current != null && current.status.isApproved) {
      _edits[draft.id!] = draft.copyWith(updatedAt: DateTime.now());
      return draft.copyWith(status: current.status);
    }
    final categoryId = draft.categoryId;
    var alreadyCounted = _store[draft.id]?.status == ListingStatus.pending;
    // Dùng đúng nhóm mặt hàng; tin trả xu không chiếm lượt miễn phí.
    if (categoryId.isNotEmpty && !alreadyCounted) {
      final quota = MockPostingQuotaStore.quota();
      final group = quota.groupFor(draft.subcategoryId, draft.attributes);
      if (group?.isFull == true) {
        if (!payWithCredits) {
          throw ListingSaveException(
            draft,
            PostingLimitReachedException(
              details: {
                'categoryId': categoryId,
                'groupId': group!.groupId,
                'groupName': group.name,
                'used': group.used,
                'limit': group.limit,
                'cycleEndsAt': group.cycleEndsAt?.toIso8601String(),
                'extraCredits': group.extraCredits,
                'available': quota.walletAvailable,
              },
            ),
          );
        }
        alreadyCounted = true;
      }
    }
    // Tin mới cần admin duyệt trước khi hiển thị (SRS 4.2)
    final published = draft.copyWith(
      id: draft.id ?? _newId(),
      status: ListingStatus.pending,
      updatedAt: DateTime.now(),
    );
    _store[published.id!] = published;
    if (categoryId.isNotEmpty && !alreadyCounted) {
      MockPostingQuotaStore.recordPublished(
        categoryId,
        subcategoryId: draft.subcategoryId,
        attributes: draft.attributes,
      );
    }
    return published;
  }
}
