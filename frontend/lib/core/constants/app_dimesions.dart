import 'dart:io' show Platform;

import 'package:flutter/foundation.dart';

class AppDimesions {
  AppDimesions._();

  /// Dưới mốc này là điện thoại
  static const double mobileWidth = 600;

  /// Từ mốc này dùng bố cục web desktop (header, footer, nội dung 1120px)
  static const double desktopWidth = 768;

  /// Bề rộng tối đa của nội dung trên desktop, hai bên để trống như Shopee
  static const double desktopContentWidth = 1120;

  /// Thiết bị Android hoặc iOS / iPadOS: app cài trên máy, hoặc bản web mở
  /// bằng trình duyệt trên điện thoại, máy tính bảng (Galaxy Tab, iPad).
  /// Safari trên iPad tự nhận là Mac, Flutter web nhận ra iPad nhờ màn cảm
  /// ứng. Test đặt [debugMobileOsOverride] để giả lập.
  static bool get isMobileOsDevice =>
      debugMobileOsOverride ??
      (kIsWeb
          ? defaultTargetPlatform == TargetPlatform.android ||
                defaultTargetPlatform == TargetPlatform.iOS
          : Platform.isAndroid || Platform.isIOS);

  @visibleForTesting
  static bool? debugMobileOsOverride;

  /// Dùng bố cục desktop với bề rộng [width]: máy tính từ [desktopWidth] trở
  /// lên. Thiết bị Android / iOS (kể cả máy tính bảng như iPad) luôn dùng bố
  /// cục điện thoại / máy tính bảng, dù màn hình rộng cỡ nào.
  static bool isDesktopWidth(double width) =>
      !isMobileOsDevice && width >= desktopWidth;
}
