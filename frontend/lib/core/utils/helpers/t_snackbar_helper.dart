import 'package:flutter/material.dart';
import '../../constants/app_colors.dart';
import '../../../l10n/app_localizations.dart';
import 'package:toastification/toastification.dart';
import 'package:restore/core/constants/app_icons.dart';

/// Thông báo nổi (toast) duy nhất của app: hộp trắng ở giữa phía trên, icon
/// màu theo loại. Dùng thay cho SnackBar để điện thoại và desktop giống nhau.
class TSnackBarHelper {
  TSnackBarHelper._();

  static void showSuccess(
    BuildContext context, {
    String? title,
    required String message,
  }) => capture(context).success(message, title: title);

  static void showError(
    BuildContext context, {
    String? title,
    required String message,
  }) => capture(context).error(message, title: title);

  static void showWarning(
    BuildContext context, {
    String? title,
    required String message,
  }) => capture(context).warning(message, title: title);

  static void showInfo(
    BuildContext context, {
    String? title,
    required String message,
  }) => capture(context).info(message, title: title);

  /// Một dòng, không tiêu đề: câu báo dùng chung cho kết quả tốt lẫn xấu
  /// (VD "Đã sao chép", "Không lưu được thay đổi")
  static void showNotice(BuildContext context, String message) =>
      capture(context).notice(message);

  /// Lấy sẵn lớp phủ gốc và chữ theo ngôn ngữ trước `await`, để vẫn báo được
  /// khi widget gọi đã đóng (giống giữ ScaffoldMessenger trước đây)
  static AppToaster capture(BuildContext context) => AppToaster._(
    Overlay.of(context, rootOverlay: true),
    AppLocalizations.of(context)!,
  );
}

class AppToaster {
  AppToaster._(this._overlay, this._l10n);

  final OverlayState _overlay;
  final AppLocalizations _l10n;

  static const _autoClose = Duration(seconds: 3);

  /// Toast vừa hiện (khoá → lúc hiện), để không hiện trùng
  static final _recent = <String, DateTime>{};

  void success(String? message, {String? title}) => _show(
    title: title ?? _l10n.successTitle,
    message: message,
    type: ToastificationType.success,
    color: AppColors.success,
    icon: AppIcons.check,
  );

  void error(String? message, {String? title}) => _show(
    title: title ?? _l10n.errorTitle,
    message: message,
    type: ToastificationType.error,
    color: AppColors.error,
    icon: AppIcons.error,
  );

  void warning(String? message, {String? title}) => _show(
    title: title ?? _l10n.warningTitle,
    message: message,
    type: ToastificationType.warning,
    color: AppColors.warning,
    icon: AppIcons.warning,
  );

  void info(String? message, {String? title}) => _show(
    title: title ?? _l10n.infoTitle,
    message: message,
    type: ToastificationType.info,
    color: AppColors.info,
    icon: AppIcons.info,
  );

  void notice(String? message) => _show(
    message: message,
    type: ToastificationType.info,
    color: AppColors.info,
    icon: AppIcons.info,
  );

  void _show({
    String? title,
    required String? message,
    required ToastificationType type,
    required Color color,
    required IconData icon,
  }) {
    if (message == null || message.isEmpty || !_overlay.mounted) return;
    // Bấm lại khi câu cũ còn đang hiện thì thôi, không chồng thêm toast
    final now = DateTime.now();
    final key = '${type.name}|${title ?? ''}|$message';
    final last = _recent[key];
    if (last != null && now.difference(last) < _autoClose) return;
    _recent
      ..removeWhere((_, at) => now.difference(at) >= _autoClose)
      ..[key] = now;
    toastification.show(
      overlayState: _overlay,
      type: type,
      style: ToastificationStyle.flat,
      primaryColor: color,
      backgroundColor: AppColors.surface,
      foregroundColor: AppColors.textPrimary,
      icon: Icon(icon, size: 24, color: color),
      // Không tiêu đề thì câu báo nằm ở dòng tiêu đề, chữ thường
      title: Text(
        title ?? message,
        style: TextStyle(
          fontWeight: title == null ? FontWeight.w500 : FontWeight.bold,
          fontSize: 14,
        ),
      ),
      description: title == null
          ? null
          : Text(message, style: const TextStyle(fontSize: 13)),
      alignment: Alignment.topCenter,
      autoCloseDuration: _autoClose,
      padding: const EdgeInsets.symmetric(horizontal: 16, vertical: 12),
      margin: const EdgeInsets.symmetric(horizontal: 16, vertical: 8),
      borderRadius: BorderRadius.circular(12),
      boxShadow: const [
        BoxShadow(
          color: AppColors.shadow,
          blurRadius: 10,
          offset: Offset(0, 4),
        ),
      ],
      showProgressBar: false,
      // ignore: deprecated_member_use
      closeButtonShowType: CloseButtonShowType.always,
      closeOnClick: true,
      animationBuilder: (context, animation, alignment, child) =>
          SlideTransition(
            position:
                Tween<Offset>(
                  begin: const Offset(0, -1.5),
                  end: Offset.zero,
                ).animate(
                  CurvedAnimation(
                    parent: animation,
                    curve: Curves.easeOutBack,
                    reverseCurve: Curves.easeIn,
                  ),
                ),
            child: child,
          ),
    );
  }
}
