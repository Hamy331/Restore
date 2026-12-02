import 'package:flutter/foundation.dart';
import 'package:geolocator/geolocator.dart';
import 'package:restore/shared/models/geo_point.dart';

enum DeviceLocationError {
  serviceDisabled,
  permissionDenied,
  permissionDeniedForever,
  unavailable,
}

class DeviceLocationException implements Exception {
  final DeviceLocationError error;
  const DeviceLocationException(this.error);
}

/// Lấy vị trí hiện tại của máy (bọc geolocator để dễ thay khi test)
class DeviceLocationService {
  /// Độ chính xác vừa phải đủ cho "gần bạn", nhanh và ít tốn pin hơn GPS cao
  static const LocationSettings _settings = LocationSettings(
    accuracy: LocationAccuracy.medium,
    timeLimit: Duration(seconds: 8),
  );

  static bool get _isAndroid =>
      !kIsWeb && defaultTargetPlatform == TargetPlatform.android;

  /// Web không mở được Cài đặt của trình duyệt: người dùng tự bật quyền ở
  /// biểu tượng ổ khoá trên thanh địa chỉ
  bool get canOpenSettings => !kIsWeb;

  Future<GeoPoint> getCurrentPosition() async {
    if (!await _serviceEnabled()) {
      throw const DeviceLocationException(DeviceLocationError.serviceDisabled);
    }
    await _ensurePermission();

    // Luôn xin vị trí mới: vị trí đã lưu của hệ điều hành có thể là chỗ cũ
    // (VD máy ảo vừa đổi vị trí nhưng vẫn trả tọa độ mặc định ở Mỹ)
    try {
      final position = await Geolocator.getCurrentPosition(
        locationSettings: _settings,
      );
      return GeoPoint(position.latitude, position.longitude);
    } on PermissionDeniedException {
      // Web: người dùng từ chối ở hộp thoại của trình duyệt
      throw const DeviceLocationException(DeviceLocationError.permissionDenied);
    } catch (_) {
      // Hết thời gian chờ (thường gặp trong nhà, máy chưa có vị trí mạng hoặc
      // máy ảo chưa đặt vị trí): dùng vị trí cũ nếu có
      final lastKnown = await _lastKnownPosition();
      if (lastKnown != null) {
        return GeoPoint(lastKnown.latitude, lastKnown.longitude);
      }
      throw const DeviceLocationException(DeviceLocationError.unavailable);
    }
  }

  Future<bool> _serviceEnabled() async {
    try {
      return await Geolocator.isLocationServiceEnabled();
    } catch (_) {
      // Không kiểm tra được thì cứ thử lấy vị trí, lỗi sẽ báo ở bước sau
      return true;
    }
  }

  Future<void> _ensurePermission() async {
    LocationPermission permission;
    try {
      permission = await Geolocator.checkPermission();
      if (permission == LocationPermission.denied) {
        permission = await Geolocator.requestPermission();
      }
    } catch (_) {
      // Trình duyệt không có Permissions API (VD Safari cũ): bỏ qua, chính
      // lệnh lấy vị trí sẽ hiện hộp thoại xin quyền
      return;
    }
    if (permission == LocationPermission.denied) {
      throw const DeviceLocationException(DeviceLocationError.permissionDenied);
    }
    if (permission == LocationPermission.deniedForever) {
      throw const DeviceLocationException(
        DeviceLocationError.permissionDeniedForever,
      );
    }
    await _askForPreciseLocation();
  }

  /// Đã hỏi nâng lên vị trí chính xác trong lần mở app này chưa (trang chủ và
  /// trang Gần bạn đều lấy vị trí, chỉ hỏi một lần)
  static bool _askedPrecise = false;

  /// Android 12+: người dùng chọn "Vị trí gần đúng" thì toạ độ bị làm mờ tới
  /// 2-3 km (VD đang ở Phú Định mà hiện Minh Phụng). Hỏi lại một lần để hệ
  /// điều hành hiện hộp thoại chuyển sang vị trí chính xác; từ chối thì vẫn
  /// dùng vị trí gần đúng.
  Future<void> _askForPreciseLocation() async {
    if (!_isAndroid || _askedPrecise) return;
    try {
      if (await Geolocator.getLocationAccuracy() !=
          LocationAccuracyStatus.reduced) {
        return;
      }
      _askedPrecise = true;
      await Geolocator.requestPermission();
    } catch (_) {
      // Không hỏi được thì dùng vị trí gần đúng
    }
  }

  /// Vị trí cũ hơn mức này coi như không còn đúng chỗ người dùng đang đứng
  static const Duration _maxLastKnownAge = Duration(hours: 6);

  Future<Position?> _lastKnownPosition() async {
    try {
      final fused = _fresh(await Geolocator.getLastKnownPosition());
      if (fused != null || !_isAndroid) return fused;
      // Fused của Google Play có thể chưa giữ vị trí nào (máy vừa khởi động,
      // mất mạng...) trong khi LocationManager của Android vẫn còn vị trí
      // mạng gần nhất
      return _fresh(
        await Geolocator.getLastKnownPosition(
          forceAndroidLocationManager: true,
        ),
      );
    } catch (_) {
      // Web không hỗ trợ vị trí đã lưu
      return null;
    }
  }

  static Position? _fresh(Position? position) {
    if (position == null) return null;
    final age = DateTime.now().difference(position.timestamp);
    return age > _maxLastKnownAge ? null : position;
  }

  Future<bool> openAppSettings() async {
    if (!canOpenSettings) return false;
    try {
      return await Geolocator.openAppSettings();
    } catch (_) {
      return false;
    }
  }
}
