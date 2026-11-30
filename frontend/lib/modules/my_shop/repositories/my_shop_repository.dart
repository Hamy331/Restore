import 'dart:typed_data';

import 'package:dio/dio.dart';
import 'package:restore/core/config/app_environment.dart';
import 'package:restore/core/network/api_client.dart';
import 'package:restore/data/models/shop_model.dart';
import 'package:restore/data/models/shop_opening_hours.dart';
import 'package:restore/services/image_upload_service.dart';

import '../models/my_shop_overview.dart';
import '../models/shop_terms.dart';
import '../models/professional_subscription.dart';

/// Lỗi nghiệp vụ backend trả về (SHOP_NAME_LOCKED, NOT_ENOUGH_CREDITS...)
class MyShopException implements Exception {
  const MyShopException(this.code);

  final String code;

  @override
  String toString() => 'MyShopException($code)';
}

/// Trang Quản lý shop: `/shops/me`
abstract class MyShopRepository {
  factory MyShopRepository() => AppEnvironment.useMockData
      ? MockMyShopRepository()
      : ApiMyShopRepository();

  Future<MyShopOverview> load();

  /// Gửi hồ sơ miễn phí, đồng ý [shopTermsVersion]. Tên được bỏ trống;
  /// [categoryId] là ngành hàng chính để giới thiệu shop.
  Future<MyShopOverview> create({
    required String name,
    required String categoryId,
    String? tagline,
    String? address,
  });

  /// Chỉ gửi trường đổi; giá trị null = xoá (logo, ảnh bìa, địa chỉ...)
  Future<MyShopOverview> update(Map<String, dynamic> changes);

  /// Tải logo / ảnh bìa đã cắt lên, trả về đường dẫn để lưu vào shop
  Future<String> uploadImage(Uint8List bytes);

  /// Tải ảnh giấy phép kinh doanh lên khu riêng (chỉ chủ shop và admin xem được)
  Future<String> uploadDocument(Uint8List bytes);

  /// Gửi hồ sơ xin xác minh shop
  Future<MyShopOverview> requestVerification({
    required String businessName,
    required String taxCode,
    required List<String> documentUrls,
  });
}

class ApiMyShopRepository implements MyShopRepository {
  ApiMyShopRepository({ApiClient? apiClient, ImageUploadService? uploader})
    : _apiClient = apiClient ?? ApiClient(),
      _uploader = uploader;

  final ApiClient _apiClient;
  final ImageUploadService? _uploader;

  Dio get _dio => _apiClient.dio;

  Future<MyShopOverview> _overview(
    Future<Response<Map<String, dynamic>>> Function() request,
  ) => _guard(() async {
    final data = (await request()).data?['data'];
    if (data is! Map) throw const FormatException('Missing shop data');
    return MyShopOverview.fromJson(Map<String, dynamic>.from(data));
  });

  Future<T> _guard<T>(Future<T> Function() work) async {
    try {
      return await work();
    } on DioException catch (error) {
      final body = error.response?.data;
      if (body is Map && body['code'] is String) {
        throw MyShopException(body['code'] as String);
      }
      rethrow;
    }
  }

  @override
  Future<MyShopOverview> load() =>
      _overview(() => _dio.get<Map<String, dynamic>>('/shops/me'));

  @override
  Future<MyShopOverview> create({
    required String name,
    required String categoryId,
    String? tagline,
    String? address,
  }) => _overview(
    () => _dio.post<Map<String, dynamic>>(
      '/shops/me',
      data: {
        'name': name,
        'categoryId': categoryId,
        if (tagline != null && tagline.isNotEmpty) 'tagline': tagline,
        if (address != null && address.isNotEmpty) 'address': address,
        'termsVersion': shopTermsVersion,
      },
    ),
  );

  @override
  Future<MyShopOverview> update(Map<String, dynamic> changes) => _overview(
    () => _dio.patch<Map<String, dynamic>>('/shops/me', data: changes),
  );

  @override
  Future<String> uploadImage(Uint8List bytes) => _guard(
    () => (_uploader ?? ImageUploadService(dio: _dio)).uploadBytes(
      bytes,
      purpose: ImagePurpose.shop,
    ),
  );

  @override
  Future<String> uploadDocument(Uint8List bytes) => _guard(
    () => (_uploader ?? ImageUploadService(dio: _dio)).uploadBytes(
      bytes,
      purpose: ImagePurpose.verification,
    ),
  );

  @override
  Future<MyShopOverview> requestVerification({
    required String businessName,
    required String taxCode,
    required List<String> documentUrls,
  }) => _overview(
    () => _dio.post<Map<String, dynamic>>(
      '/shops/me/verification',
      data: {
        'businessName': businessName,
        'taxCode': taxCode,
        'documentUrls': documentUrls,
      },
    ),
  );
}

/// Dữ liệu trong bộ nhớ: tài khoản đã lên Cửa hàng, shop đã duyệt, chưa xác minh
class MockMyShopRepository implements MyShopRepository {
  MockMyShopRepository({
    MyShopOverview? initial,
    this.ownerDisplayName = 'Nguyễn Hoàng Huy',
    this.latency = const Duration(milliseconds: 300),
  }) : _overview =
           initial ??
           MyShopOverview(
             reviewStatus: 'APPROVED',
             professional: ProfessionalAccess(
               status: ProfessionalStatus.trial,
               active: true,
               endsAt: DateTime.now().add(const Duration(days: 30)),
               trialEndsAt: DateTime.now().add(const Duration(days: 30)),
             ),
             shop: const ShopModel(
               id: 'shop-mock',
               ownerId: 'me',
               name: 'Góc Nhà Decor',
               tagline: 'Đồ trang trí, đèn ngủ thủ công',
               description:
                   'Chuyên đồ decor handmade, đèn ngủ và kệ gỗ nhỏ. '
                   'Nhận đặt theo yêu cầu.',
               accentColor: '#C2410C',
               address: 'Quận 3, TP. Hồ Chí Minh',
             ),
             stats: const MyShopStats(
               followerCount: 128,
               listingCount: 24,
               runningPosters: 1,
               pendingPosters: 1,
             ),
           );

  final Duration latency;
  final String ownerDisplayName;
  MyShopOverview _overview;
  int _uploads = 0;

  Future<void> _wait() => Future<void>.delayed(latency);

  @override
  Future<MyShopOverview> load() async {
    await _wait();
    return _overview;
  }

  @override
  Future<MyShopOverview> create({
    required String name,
    required String categoryId,
    String? tagline,
    String? address,
  }) async {
    await _wait();
    if (_overview.shop != null) throw const MyShopException('SHOP_EXISTS');
    return _overview = MyShopOverview(
      reviewStatus: 'PENDING',
      shop: ShopModel(
        id: 'shop-mock',
        ownerId: 'me',
        name: name.trim().isEmpty ? ownerDisplayName : name.trim(),
        nameOverride: name.trim(),
        tagline: tagline ?? '',
        address: address == null || address.isEmpty ? null : address,
      ),
      stats: const MyShopStats(),
    );
  }

  @override
  Future<MyShopOverview> update(Map<String, dynamic> changes) async {
    await _wait();
    final shop = _overview.shop;
    if (shop == null) throw const MyShopException('SHOP_REQUIRED');
    if (_overview.nameLocked &&
        changes.containsKey('name') &&
        changes['name'] != (shop.nameOverride ?? shop.name)) {
      throw const MyShopException('SHOP_NAME_LOCKED');
    }
    String? pick(String key, String? old) =>
        changes.containsKey(key) ? changes[key] as String? : old;
    return _overview = MyShopOverview(
      // shop bị từ chối: lưu là gửi duyệt lại
      reviewStatus: _overview.reviewStatus == 'REJECTED'
          ? 'PENDING'
          : _overview.reviewStatus,
      rejectNote: _overview.reviewStatus == 'REJECTED'
          ? null
          : _overview.rejectNote,
      verificationStatus: _overview.verificationStatus,
      verificationNote: _overview.verificationNote,
      nameLocked: _overview.nameLocked,
      professional: _overview.professional,
      stats: _overview.stats,
      shop: ShopModel(
        id: shop.id,
        ownerId: shop.ownerId,
        name:
            (pick('name', shop.nameOverride ?? shop.name) ?? '').trim().isEmpty
            ? ownerDisplayName
            : pick('name', shop.nameOverride ?? shop.name)!.trim(),
        nameOverride:
            pick('name', shop.nameOverride ?? shop.name)?.trim() ?? '',
        tagline: pick('tagline', shop.tagline) ?? '',
        description: pick('description', shop.description) ?? '',
        address: pick('address', shop.address),
        logoUrl: pick('logoUrl', shop.logoUrl),
        coverUrl: pick('coverUrl', shop.coverUrl),
        accentColor: pick('accentColor', shop.accentColor),
        openingHours: changes.containsKey('openingHours')
            ? ShopOpeningDay.listFromJson(changes['openingHours'])
            : shop.openingHours,
        verificationType: shop.verificationType,
        verifiedAt: shop.verifiedAt,
        certificateCode: shop.certificateCode,
      ),
    );
  }

  @override
  Future<String> uploadImage(Uint8List bytes) async {
    await _wait();
    // chế độ mock không có server: dùng ảnh có sẵn trong app
    _uploads++;
    return _uploads.isOdd
        ? 'assets/images/shops/ikea.png'
        : 'assets/images/banners/banner-kodo-week.jpg';
  }

  @override
  Future<String> uploadDocument(Uint8List bytes) async {
    await _wait();
    return '/api/v1/media/verifications/me_mock-${++_uploads}.jpg';
  }

  @override
  Future<MyShopOverview> requestVerification({
    required String businessName,
    required String taxCode,
    required List<String> documentUrls,
  }) async {
    await _wait();
    if (_overview.shop == null) throw const MyShopException('SHOP_REQUIRED');
    if (!_overview.canRequestVerification) {
      throw const MyShopException('VERIFICATION_PENDING');
    }
    return _overview = MyShopOverview(
      shop: _overview.shop,
      reviewStatus: _overview.reviewStatus,
      rejectNote: _overview.rejectNote,
      verificationStatus: 'PENDING',
      nameLocked: _overview.nameLocked,
      professional: _overview.professional,
      stats: _overview.stats,
    );
  }
}
