import 'dart:typed_data';

import 'package:dio/dio.dart';
import 'package:restore/core/config/app_environment.dart';
import 'package:restore/core/network/api_client.dart';
import 'package:restore/services/image_upload_service.dart';

import '../models/partner_poster.dart';
import '../models/partner_poster_overview.dart';
import '../models/poster_draft.dart';

/// Lỗi nghiệp vụ backend trả về (PARTNER_REQUIRED, POSTER_SLOT_FULL...)
class PartnerPosterException implements Exception {
  const PartnerPosterException(this.code, {this.until, this.nextStartsAt});

  final String code;

  /// Hạn khóa thuê khi code = POSTER_COOLDOWN
  final DateTime? until;

  /// Ngày sớm nhất còn chỗ khi code = POSTER_SLOT_FULL
  final DateTime? nextStartsAt;

  @override
  String toString() => 'PartnerPosterException($code)';
}

/// Kết quả dừng / hủy poster: số xu được hoàn (0 khi poster đang chạy)
typedef PosterStopResult = ({PartnerPoster poster, int refunded});

/// Nguồn dữ liệu poster Đối tác
abstract class PartnerPosterRepository {
  factory PartnerPosterRepository() => AppEnvironment.useMockData
      ? MockPartnerPosterRepository()
      : ApiPartnerPosterRepository();

  Future<PartnerPosterOverview> overview();

  /// Còn chỗ trang chủ cho gói [days] bắt đầu từ [startsAt] (null = ngay)?
  Future<PosterAvailability> availability(int days, {DateTime? startsAt});

  /// Tin đang bán của mình để gắn vào poster
  Future<List<PosterListingRef>> myListings();

  /// Tải ảnh poster đã cắt lên, trả về đường dẫn lưu vào poster
  Future<String> uploadImage(Uint8List bytes);

  /// Thuê poster: giữ chỗ trang chủ và giữ xu, chờ duyệt
  Future<PartnerPoster> create(PosterDraft draft);

  /// Sửa nội dung poster đang chờ duyệt
  Future<PartnerPoster> update(String id, PosterDraft draft);

  Future<PosterStopResult> stop(String id);
}

/// `/partners/me/posters`
class ApiPartnerPosterRepository implements PartnerPosterRepository {
  ApiPartnerPosterRepository({
    ApiClient? apiClient,
    ImageUploadService? uploader,
  }) : _apiClient = apiClient ?? ApiClient(),
       _uploader = uploader;

  final ApiClient _apiClient;
  final ImageUploadService? _uploader;

  Dio get _dio => _apiClient.dio;

  Future<T> _guard<T>(Future<T> Function() work) async {
    try {
      return await work();
    } on DioException catch (error) {
      final body = error.response?.data;
      if (body is Map && body['code'] is String) {
        final details = body['details'];
        DateTime? date(String key) => details is Map
            ? DateTime.tryParse('${details[key]}')?.toLocal()
            : null;
        throw PartnerPosterException(
          body['code'] as String,
          until: date('until'),
          nextStartsAt: date('nextStartsAt'),
        );
      }
      rethrow;
    }
  }

  Map<String, dynamic> _data(Response<Map<String, dynamic>> response) {
    final data = response.data?['data'];
    if (data is! Map) throw const FormatException('Missing poster data');
    return Map<String, dynamic>.from(data);
  }

  @override
  Future<PartnerPosterOverview> overview() => _guard(() async {
    final response = await _dio.get<Map<String, dynamic>>(
      '/partners/me/posters',
    );
    return PartnerPosterOverview.fromJson(_data(response));
  });

  @override
  Future<PosterAvailability> availability(int days, {DateTime? startsAt}) =>
      _guard(() async {
        final response = await _dio.get<Map<String, dynamic>>(
          '/partners/me/posters/availability',
          queryParameters: {
            'days': days,
            if (startsAt != null)
              'startsAt': startsAt.toUtc().toIso8601String(),
          },
        );
        return PosterAvailability.fromJson(_data(response));
      });

  @override
  Future<List<PosterListingRef>> myListings() => _guard(() async {
    final response = await _dio.get<Map<String, dynamic>>(
      '/listings/promotions',
    );
    final items = _data(response)['items'] as List? ?? const [];
    return [
      for (final item in items)
        PosterListingRef.fromJson(Map<String, dynamic>.from(item as Map)),
    ];
  });

  @override
  Future<String> uploadImage(Uint8List bytes) => _guard(
    () => (_uploader ?? ImageUploadService(dio: _dio)).uploadBytes(
      bytes,
      purpose: ImagePurpose.poster,
    ),
  );

  @override
  Future<PartnerPoster> create(PosterDraft draft) => _guard(() async {
    final response = await _dio.post<Map<String, dynamic>>(
      '/partners/me/posters',
      data: draft.toJson(),
    );
    return PartnerPoster.fromJson(_data(response));
  });

  @override
  Future<PartnerPoster> update(String id, PosterDraft draft) =>
      _guard(() async {
        final response = await _dio.patch<Map<String, dynamic>>(
          '/partners/me/posters/$id',
          data: draft.toUpdateJson(),
        );
        return PartnerPoster.fromJson(_data(response));
      });

  @override
  Future<PosterStopResult> stop(String id) => _guard(() async {
    final response = await _dio.post<Map<String, dynamic>>(
      '/partners/me/posters/$id/stop',
    );
    final data = _data(response);
    return (
      poster: PartnerPoster.fromJson(
        Map<String, dynamic>.from(data['poster'] as Map),
      ),
      refunded: (data['refunded'] as num?)?.toInt() ?? 0,
    );
  });
}

/// Dữ liệu mẫu trong bộ nhớ, theo đúng luật của backend (2 poster cùng lúc,
/// 4 poster/tháng, [homeSlots] chỗ trang chủ, gói 3/7/14 ngày)
class MockPartnerPosterRepository implements PartnerPosterRepository {
  MockPartnerPosterRepository({
    this.latency = const Duration(milliseconds: 300),
    List<PartnerPoster>? posters,
    this.activeLimit = 2,
    this.monthlyLimit = 4,
    this.homeSlots = 5,
    this.isPartner = true,
    this.otherSlotsTaken = 0,
    this.credits = 1000,
  }) : _posters = posters ?? _seed();

  final Duration latency;
  final int activeLimit;
  final int monthlyLimit;
  final int homeSlots;
  final bool isPartner;

  /// Chỗ trang chủ Đối tác khác đang giữ (để thử hết chỗ)
  final int otherSlotsTaken;
  int credits;
  final List<PartnerPoster> _posters;
  var _next = 0;

  static const packages = [
    PosterPackage(days: 3, price: 150),
    PosterPackage(days: 7, price: 315),
    PosterPackage(days: 14, price: 560),
  ];

  static List<PartnerPoster> _seed() {
    final now = DateTime.now();
    return [
      PartnerPoster(
        id: 'poster-running',
        title: 'Tuần lễ điện thoại giảm tới 20%',
        imageUrl: 'assets/images/banners/shop-samsung.jpg',
        state: PartnerPosterState.running,
        startsAt: now.subtract(const Duration(days: 2)),
        endsAt: now.add(const Duration(days: 5)),
        days: 7,
        priceCredits: 315,
        createdAt: now.subtract(const Duration(days: 3)),
      ),
      PartnerPoster(
        id: 'poster-rejected',
        title: 'Thu cũ đổi mới',
        imageUrl: 'assets/images/banners/shop-vinfast.jpg',
        state: PartnerPosterState.rejected,
        startsAt: now.add(const Duration(days: 1)),
        endsAt: now.add(const Duration(days: 8)),
        days: 7,
        priceCredits: 315,
        rejectReason: PosterRejectReason.tooMuchText,
        createdAt: now.subtract(const Duration(days: 1)),
      ),
    ];
  }

  static const _listings = [
    PosterListingRef(id: 'l1', title: 'Samsung Galaxy S24 Ultra 256GB'),
    PosterListingRef(id: 'l2', title: 'Galaxy Tab S9 FE'),
  ];

  bool _holding(PartnerPoster poster) =>
      poster.state == PartnerPosterState.pending ||
      poster.state == PartnerPosterState.scheduled ||
      poster.state == PartnerPosterState.running;

  bool _overlaps(PartnerPoster poster, DateTime from, DateTime to) =>
      _holding(poster) &&
      (poster.endsAt?.isAfter(from) ?? true) &&
      (poster.startsAt?.isBefore(to) ?? true);

  int _price(int days) =>
      packages.where((item) => item.days == days).firstOrNull?.price ?? 0;

  PosterLimits _limits() {
    final now = DateTime.now();
    final monthStart = DateTime(now.year, now.month);
    return PosterLimits(
      activeLimit: activeLimit,
      monthlyLimit: monthlyLimit,
      homeSlots: homeSlots,
      usedThisMonth: _posters
          .where(
            (p) => p.createdAt != null && !p.createdAt!.isBefore(monthStart),
          )
          .length,
      slotsInUse: _posters.where(_holding).length,
    );
  }

  @override
  Future<PartnerPosterOverview> overview() async {
    await Future<void>.delayed(latency);
    return PartnerPosterOverview(
      isPartner: isPartner,
      paidUntil: DateTime.now().add(const Duration(days: 60)),
      packages: packages,
      limits: _limits(),
      posters: List.unmodifiable(_posters),
    );
  }

  bool _slotFree(DateTime from, DateTime to) =>
      otherSlotsTaken + _posters.where((p) => _overlaps(p, from, to)).length <
      homeSlots;

  @override
  Future<PosterAvailability> availability(
    int days, {
    DateTime? startsAt,
  }) async {
    await Future<void>.delayed(latency);
    final start = startsAt ?? DateTime.now();
    final end = start.add(Duration(days: days));
    final free = _slotFree(start, end);
    return PosterAvailability(
      startsAt: start,
      endsAt: end,
      price: _price(days),
      available: free,
      nextStartsAt: free ? start : start.add(Duration(days: days)),
    );
  }

  @override
  Future<List<PosterListingRef>> myListings() async {
    await Future<void>.delayed(latency);
    return _listings;
  }

  @override
  Future<String> uploadImage(Uint8List bytes) async {
    await Future<void>.delayed(latency);
    return 'assets/images/banners/shop-samsung.jpg';
  }

  PartnerPoster _build(String id, PosterDraft draft) {
    final now = DateTime.now();
    final start = draft.startsAt ?? now;
    return PartnerPoster(
      id: id,
      title: draft.title,
      imageUrl: draft.imageUrl,
      state: PartnerPosterState.pending,
      startsAt: start,
      endsAt: start.add(Duration(days: draft.days)),
      days: draft.days,
      priceCredits: _price(draft.days),
      listing: _listings
          .where((listing) => listing.id == draft.listingId)
          .firstOrNull,
      createdAt: now,
    );
  }

  @override
  Future<PartnerPoster> create(PosterDraft draft) async {
    await Future<void>.delayed(latency);
    if (!isPartner) throw const PartnerPosterException('PARTNER_REQUIRED');
    if (activeLimit <= 0 || monthlyLimit <= 0) {
      throw const PartnerPosterException('POSTER_DISABLED');
    }
    final limits = _limits();
    if (limits.usedThisMonth >= monthlyLimit) {
      throw const PartnerPosterException('POSTER_MONTHLY_LIMIT');
    }
    final poster = _build('poster-new-${_next++}', draft);
    if (_posters
            .where((p) => _overlaps(p, poster.startsAt!, poster.endsAt!))
            .length >=
        activeLimit) {
      throw const PartnerPosterException('POSTER_ACTIVE_LIMIT');
    }
    if (!_slotFree(poster.startsAt!, poster.endsAt!)) {
      throw PartnerPosterException(
        'POSTER_SLOT_FULL',
        nextStartsAt: poster.endsAt,
      );
    }
    if (credits < poster.priceCredits) {
      throw const PartnerPosterException('NOT_ENOUGH_CREDITS');
    }
    credits -= poster.priceCredits;
    _posters.insert(0, poster);
    return poster;
  }

  @override
  Future<PartnerPoster> update(String id, PosterDraft draft) async {
    await Future<void>.delayed(latency);
    final index = _posters.indexWhere((poster) => poster.id == id);
    if (index < 0) throw const PartnerPosterException('POSTER_NOT_FOUND');
    final old = _posters[index];
    if (!old.state.editable) {
      throw const PartnerPosterException('POSTER_NOT_EDITABLE');
    }
    final updated = PartnerPoster(
      id: id,
      title: draft.title,
      imageUrl: draft.imageUrl,
      state: old.state,
      startsAt: old.startsAt,
      endsAt: old.endsAt,
      days: old.days,
      priceCredits: old.priceCredits,
      listing: _listings
          .where((listing) => listing.id == draft.listingId)
          .firstOrNull,
      createdAt: old.createdAt,
    );
    _posters[index] = updated;
    return updated;
  }

  @override
  Future<PosterStopResult> stop(String id) async {
    await Future<void>.delayed(latency);
    final index = _posters.indexWhere((poster) => poster.id == id);
    if (index < 0) throw const PartnerPosterException('POSTER_NOT_FOUND');
    final old = _posters[index];
    if (!old.state.stoppable) {
      throw const PartnerPosterException('POSTER_NOT_STOPPABLE');
    }
    final refunded = old.state.refundable ? old.priceCredits : 0;
    credits += refunded;
    final stopped = old.copyWith(
      state: PartnerPosterState.stopped,
      endsAt: old.state == PartnerPosterState.running ? DateTime.now() : null,
    );
    _posters[index] = stopped;
    return (poster: stopped, refunded: refunded);
  }
}
