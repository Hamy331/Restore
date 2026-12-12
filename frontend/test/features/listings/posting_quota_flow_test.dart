import 'package:dio/dio.dart';
import 'package:flutter_test/flutter_test.dart';
import 'package:restore/data/models/administrative_unit_model.dart';
import 'package:restore/data/models/category_model.dart';
import 'package:restore/data/models/enums/listing_status.dart';
import 'package:restore/features/listings/bloc/create_listing/create_listing_bloc.dart';
import 'package:restore/features/listings/bloc/create_listing/create_listing_event.dart';
import 'package:restore/features/listings/bloc/create_listing/create_listing_state.dart';
import 'package:restore/features/listings/models/listing_draft.dart';
import 'package:restore/features/listings/models/posting_quota.dart';
import 'package:restore/features/listings/repositories/category_repository.dart';
import 'package:restore/features/listings/repositories/listings_repository.dart';
import 'package:restore/features/listings/repositories/posting_quota_repository.dart';
import 'package:restore/features/location/models/address_info.dart';
import 'package:restore/shared/models/localized_text.dart';
import '../../fakes/listings/mock_listings_repository.dart';

const _category = CategoryModel(
  id: 'vehicles',
  name: LocalizedText({'vi': 'Xe cộ'}),
  description: LocalizedText({}),
  hasCondition: false,
  subcategories: [
    SubcategoryModel(
      id: 'phu-tung-xe',
      name: LocalizedText({'vi': 'Phụ tùng xe'}),
    ),
  ],
);

const _draft = ListingDraft(
  id: 'draft-parts',
  categoryId: 'vehicles',
  subcategoryId: 'phu-tung-xe',
  attributes: {'part_type': 'car'},
  title: 'Bộ phụ tùng ô tô',
  images: ['https://example.test/parts.png'],
  price: 200000,
  address: AddressInfo(
    province: AdministrativeUnitModel(
      code: '79',
      name: 'TP. Hồ Chí Minh',
      level: AdministrativeLevel.province,
    ),
    ward: AdministrativeUnitModel(
      code: '26734',
      name: 'Bến Thành',
      level: AdministrativeLevel.ward,
    ),
  ),
);

PostingQuota _quota({int carUsed = 2}) => PostingQuota.fromJson({
  'categories': [
    {'categoryId': 'vehicles', 'used': 1, 'limit': 1, 'extraCredits': 99},
  ],
  'wallet': {'available': 30},
  'groups': [
    {
      'groupId': 'other-vehicle-parts',
      'name': 'Phụ tùng xe còn lại',
      'used': 12,
      'limit': 12,
      'freeAvailable': false,
      'extraCredits': 20,
      'cycleMonths': 3,
      'cycleEndsAt': '2026-12-31T17:00:00Z',
      'members': [
        {'subcategoryId': 'phu-tung-xe'},
      ],
    },
    {
      'groupId': 'car-parts',
      'name': 'Phụ tùng ô tô',
      'used': carUsed,
      'limit': 25,
      'freeAvailable': carUsed < 25,
      'extraCredits': 20,
      'cycleEndsAt': '2026-11-30T17:00:00Z',
      'members': [
        {
          'subcategoryId': 'phu-tung-xe',
          'attributeKey': 'part_type',
          'attributeValue': 'car',
        },
      ],
    },
  ],
});

class _Categories implements CategoryRepository {
  @override
  Future<List<CategoryModel>> getCategories() async => [_category];
}

class _Quota implements PostingQuotaRepository {
  _Quota(this.value);
  final PostingQuota value;
  bool fail = false;
  @override
  Future<PostingQuota> getQuota() async {
    if (fail) throw StateError('offline');
    return value;
  }
}

class _Listings extends MockListingsRepository {
  _Listings() : super(latency: Duration.zero);
  int publishes = 0;
  ListingDraft? sent;
  ListingDraft? savedOnError;
  Object? error;
  @override
  Future<ListingDraft> getDraft(String id) async => _draft;
  @override
  Future<ListingDraft> publish(
    ListingDraft draft,
    CategoryModel? category, {
    bool payWithCredits = false,
    bool allowDuplicate = false,
    bool acceptFlags = false,
  }) async {
    publishes++;
    sent = draft;
    final failure = error;
    if (failure != null) {
      throw ListingSaveException(savedOnError ?? draft, failure);
    }
    return draft.copyWith(status: ListingStatus.pending);
  }
}

Future<CreateListingState> _until(
  CreateListingBloc bloc,
  bool Function(CreateListingState) predicate,
) => predicate(bloc.state)
    ? Future.value(bloc.state)
    : bloc.stream.firstWhere(predicate);

Future<CreateListingBloc> _open(_Listings listings, _Quota quota) async {
  final bloc = CreateListingBloc(
    listingsRepository: listings,
    categoryRepository: _Categories(),
    postingQuotaRepository: quota,
  );
  addTearDown(bloc.close);
  bloc.add(const CategoriesRequested());
  await _until(bloc, (s) => s.categoriesStatus == RequestStatus.success);
  bloc.add(const PostingQuotaRequested());
  await _until(bloc, (s) => s.quotaStatus == RequestStatus.success);
  bloc.add(const DraftOpened('draft-parts'));
  await _until(bloc, (s) => s.openDraftStatus == RequestStatus.success);
  return bloc;
}

void main() {
  test(
    'đăng phụ tùng ô tô dùng nhóm thuộc tính dù nhóm chung đã hết',
    () async {
      final listings = _Listings();
      final bloc = await _open(listings, _Quota(_quota()));
      expect(bloc.state.categoryQuota?.groupId, 'car-parts');
      expect(bloc.state.categoryQuota?.remaining, 23);
      bloc.add(const PublishRequested());
      await _until(bloc, (s) => s.publishStatus == RequestStatus.success);
      expect(listings.publishes, 1);
      expect(listings.sent?.subcategoryId, 'phu-tung-xe');
      expect(listings.sent?.attributes, {'part_type': 'car'});
    },
  );

  test('đổi loại phụ tùng cập nhật nhóm và chặn trước khi gửi', () async {
    final listings = _Listings();
    final bloc = await _open(listings, _Quota(_quota()));
    bloc.add(const AttributeChanged('part_type', 'motorbike'));
    await _until(bloc, (s) => s.draft.attributes['part_type'] == 'motorbike');
    expect(bloc.state.categoryQuota?.groupId, 'other-vehicle-parts');
    bloc.add(const PublishRequested());
    await _until(bloc, (s) => s.postingLimitHits == 1);
    expect(listings.publishes, 0);
  });

  test('lỗi máy chủ cập nhật nhóm, giá và ví khi tải lại thất bại', () async {
    final listings = _Listings();
    final quota = _Quota(_quota());
    final bloc = await _open(listings, quota);
    quota.fail = true;
    final request = RequestOptions(
      path: '/listings/drafts/draft-parts/publish',
    );
    listings.error = DioException(
      requestOptions: request,
      response: Response(
        requestOptions: request,
        statusCode: 409,
        data: {
          'code': 'POSTING_LIMIT_REACHED',
          'details': {
            'categoryId': 'vehicles',
            'groupId': 'car-parts',
            'groupName': 'Phụ tùng ô tô',
            'used': 25,
            'limit': 25,
            'extraCredits': 17,
            'available': 3,
            'cycleEndsAt': '2026-11-30T17:00:00Z',
          },
        },
      ),
    );
    bloc.add(const PublishRequested());
    final state = await _until(bloc, (s) => s.postingLimitHits == 1);
    expect(state.publishStatus, RequestStatus.idle);
    expect(state.categoryQuota?.isFull, isTrue);
    expect(state.categoryQuota?.extraCredits, 17);
    expect(state.quota?.walletAvailable, 3);
    expect(state.draft.id, 'draft-parts');
    expect(state.draft.attributes, {'part_type': 'car'});
  });

  test('thiếu xu mua ngày hiển thị vẫn giữ nháp và ảnh đã lưu', () async {
    final listings = _Listings();
    final bloc = await _open(listings, _Quota(_quota()));
    bloc.add(const DisplayDaysChanged(days: 75));
    await _until(bloc, (s) => s.draft.displayDays == 75);
    listings.savedOnError = _draft.copyWith(
      id: 'saved-before-conflict',
      images: ['https://example.test/uploaded.png'],
    );
    final request = RequestOptions(path: '/listings');
    listings.error = DioException(
      requestOptions: request,
      response: Response(
        requestOptions: request,
        statusCode: 409,
        data: {
          'code': 'NOT_ENOUGH_CREDITS',
          'details': {'missing': 8, 'available': 0},
        },
      ),
    );
    bloc.add(const PublishRequested());
    final state = await _until(bloc, (s) => s.creditsShortHits == 1);
    expect(state.creditsMissing, 8);
    expect(state.draft.id, 'saved-before-conflict');
    expect(state.draft.images, ['https://example.test/uploaded.png']);
    expect(state.draft.displayDays, 75);
    expect(state.postingLimitHits, 0);
  });
}
