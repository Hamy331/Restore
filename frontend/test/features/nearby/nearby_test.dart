import 'package:dio/dio.dart';
import 'package:flutter_test/flutter_test.dart';
import 'package:restore/core/network/api_client.dart';
import 'package:restore/features/location/models/area_option.dart';
import 'package:restore/data/models/administrative_unit_model.dart';
import 'package:restore/features/location/repositories/location_repository.dart';
import 'package:restore/features/nearby/bloc/nearby_cubit.dart';
import 'package:restore/features/nearby/bloc/nearby_state.dart';
import 'package:restore/features/nearby/models/nearby_origin.dart';
import 'package:restore/features/nearby/repositories/nearby_repository.dart';
import 'package:restore/services/device_location_service.dart';
import 'package:restore/shared/models/geo_point.dart';
import 'package:restore/shared/models/listing_card_item.dart';
import 'package:restore/shared/models/listing_filter.dart';
import 'package:restore/shared/models/paged_result.dart';

/// GPS giả: trả [point] hoặc ném [error]
class _FakeLocationService extends DeviceLocationService {
  _FakeLocationService({this.point, this.error});

  GeoPoint? point;
  DeviceLocationError? error;

  @override
  Future<GeoPoint> getCurrentPosition() async {
    if (error case final error?) throw DeviceLocationException(error);
    return point!;
  }
}

/// Khu vực mặc định giả, ghi lại các điểm gốc đã dùng để tải tin
class _FakeNearbyRepository implements NearbyRepository {
  _FakeNearbyRepository({this.defaultOrigin, this.defaultFails = false});

  final NearbyOrigin? defaultOrigin;
  final bool defaultFails;
  final List<GeoPoint> queried = [];

  @override
  Future<NearbyOrigin?> getDefaultOrigin() async {
    if (defaultFails) throw Exception('network');
    return defaultOrigin;
  }

  @override
  Future<PagedResult<ListingCardItem>> getNearby(
    GeoPoint origin,
    ListingFilter filter, {
    int page = 1,
  }) async {
    queried.add(origin);
    return PagedResult(items: const [], page: page, hasMore: false);
  }

  @override
  Future<void> setFavorite(String listingId, bool favorite) async {}
}

const _device = GeoPoint(10.7769, 106.7009);
const _saved = NearbyOrigin(
  point: GeoPoint(10.7725, 106.6980),
  label: 'Phường Sài Gòn, Thành phố Hồ Chí Minh',
);

NearbyCubit _cubit(
  _FakeNearbyRepository repository,
  _FakeLocationService location,
) => NearbyCubit(
  nearbyRepository: repository,
  locationRepository: MockLocationRepository(latency: Duration.zero),
  locationService: location,
);

/// ApiNearbyRepository với Dio trả sẵn [status] và [body] cho mọi request
ApiNearbyRepository _apiRepository(int status, Object? body) {
  final client = ApiClient();
  final fixture = InterceptorsWrapper(
    onRequest: (request, handler) {
      final response = Response<dynamic>(
        requestOptions: request,
        data: body,
        statusCode: status,
      );
      status < 400
          ? handler.resolve(response)
          : handler.reject(
              DioException.badResponse(
                statusCode: status,
                requestOptions: request,
                response: response,
              ),
            );
    },
  );
  client.dio.interceptors.insert(0, fixture);
  addTearDown(() => client.dio.interceptors.remove(fixture));
  return ApiNearbyRepository(apiClient: client);
}

void main() {
  TestWidgetsFlutterBinding.ensureInitialized();

  group('NearbyCubit', () {
    test('có GPS: tải tin quanh vị trí của máy', () async {
      final repository = _FakeNearbyRepository(defaultOrigin: _saved);
      final cubit = _cubit(repository, _FakeLocationService(point: _device));
      await cubit.start();
      expect(cubit.state.status, NearbyStatus.ready);
      expect(cubit.state.origin!.isFromDevice, isTrue);
      expect(cubit.state.origin!.locationError, isNull);
      expect(repository.queried, [_device]);
      await cubit.close();
    });

    test('không có GPS: dùng khu vực đã lưu và ghi lý do', () async {
      final repository = _FakeNearbyRepository(defaultOrigin: _saved);
      final cubit = _cubit(
        repository,
        _FakeLocationService(error: DeviceLocationError.permissionDenied),
      );
      await cubit.start();
      expect(cubit.state.status, NearbyStatus.ready);
      expect(cubit.state.origin!.point, _saved.point);
      expect(cubit.state.origin!.label, _saved.label);
      expect(
        cubit.state.origin!.locationError,
        DeviceLocationError.permissionDenied,
      );
      expect(repository.queried, [_saved.point]);
      await cubit.close();
    });

    test(
      'không có GPS lẫn khu vực đã lưu: chờ chọn khu vực, không báo lỗi tải',
      () async {
        for (final repository in [
          _FakeNearbyRepository(),
          _FakeNearbyRepository(defaultFails: true),
        ]) {
          final cubit = _cubit(
            repository,
            _FakeLocationService(error: DeviceLocationError.unavailable),
          );
          await cubit.start();
          expect(cubit.state.status, NearbyStatus.noLocation);
          expect(cubit.state.origin, isNull);
          expect(cubit.state.locationError, DeviceLocationError.unavailable);
          expect(repository.queried, isEmpty);
          await cubit.close();
        }
      },
    );

    test('chưa có vị trí: chọn khu vực hoặc bật lại GPS thì tải tin', () async {
      final repository = _FakeNearbyRepository();
      final location = _FakeLocationService(
        error: DeviceLocationError.serviceDisabled,
      );
      final cubit = _cubit(repository, location);
      await cubit.start();
      expect(cubit.state.status, NearbyStatus.noLocation);

      const area = AreaOption(
        code: '26740',
        name: 'Phường Sài Gòn',
        level: AdministrativeLevel.ward,
        center: GeoPoint(10.7756, 106.7019),
      );
      await cubit.setArea(area);
      expect(cubit.state.status, NearbyStatus.ready);
      expect(cubit.state.locationError, isNull);
      expect(repository.queried.last, area.center);

      // Bật định vị rồi bấm "Dùng vị trí của tôi"
      location
        ..error = null
        ..point = _device;
      await cubit.relocate();
      expect(cubit.state.origin!.isFromDevice, isTrue);
      expect(repository.queried.last, _device);
      await cubit.close();
    });

    test('lấy lại GPS không được: giữ khu vực đang xem, hiện lý do', () async {
      final repository = _FakeNearbyRepository(defaultOrigin: _saved);
      final location = _FakeLocationService(point: _device);
      final cubit = _cubit(repository, location);
      await cubit.start();

      location.error = DeviceLocationError.permissionDeniedForever;
      await cubit.relocate();
      expect(cubit.state.isRelocating, isFalse);
      expect(cubit.state.origin!.point, _device);
      expect(
        cubit.state.origin!.locationError,
        DeviceLocationError.permissionDeniedForever,
      );
      expect(repository.queried, [_device]);
      await cubit.close();
    });
  });

  group('ApiNearbyRepository.getDefaultOrigin', () {
    test('trả khu vực đã lưu', () async {
      final origin = await _apiRepository(200, {
        'data': {
          'addressId': 'a1',
          'label': 'Phường Sài Gòn, Thành phố Hồ Chí Minh',
          'latitude': 10.7725,
          'longitude': 106.698,
        },
      }).getDefaultOrigin();
      expect(origin!.point, const GeoPoint(10.7725, 106.698));
      expect(origin.label, 'Phường Sài Gòn, Thành phố Hồ Chí Minh');
      expect(origin.isFromDevice, isFalse);
    });

    test('chưa có địa chỉ (data null) hoặc server cũ (404): null', () async {
      expect(
        await _apiRepository(200, {'data': null}).getDefaultOrigin(),
        null,
      );
      expect(
        await _apiRepository(404, {
          'error': {'code': 'NOT_FOUND'},
        }).getDefaultOrigin(),
        isNull,
      );
    });

    test('lỗi khác vẫn báo cho cubit xử lý', () async {
      expect(
        _apiRepository(500, {'error': 'boom'}).getDefaultOrigin(),
        throwsA(isA<DioException>()),
      );
    });
  });
}
