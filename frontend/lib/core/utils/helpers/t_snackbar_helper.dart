import 'package:flutter/material.dart';
import '../../constants/app_colors.dart';
import '../../../l10n/app_localizations.dart';
import 'package:toastification/toastification.dart';
import 'package:restore/core/constants/app_icons.dart';

class TSnackBarHelper {
  TSnackBarHelper._();

  static void showSuccess(
    BuildContext context, {
    String? title,
    required String message,
  }) {
    final l10n = AppLocalizations.of(context)!;
    _showToast(
      context: context,
      title: title ?? l10n.successTitle,
      message: message,
      type: ToastificationType.success,
      primaryColor: AppColors.success,
      icon: AppIcons.check,
    );
  }

  static void showError(
    BuildContext context, {
    String? title,
    required String message,
  }) {
    final l10n = AppLocalizations.of(context)!;
    _showToast(
      context: context,
      title: title ?? l10n.errorTitle,
      message: message,
      type: ToastificationType.error,
      primaryColor: AppColors.error,
      icon: AppIcons.error,
    );
  }

  static void showWarning(
    BuildContext context, {
    String? title,
    required String message,
  }) {
    final l10n = AppLocalizations.of(context)!;
    _showToast(
      context: context,
      title: title ?? l10n.warningTitle,
      message: message,
      type: ToastificationType.warning,
      primaryColor: AppColors.warning,
      icon: AppIcons.warning,
    );
  }

  static void showInfo(
    BuildContext context, {
    String? title,
    required String message,
  }) {
    final l10n = AppLocalizations.of(context)!;
    _showToast(
      context: context,
      title: title ?? l10n.infoTitle,
      message: message,
      type: ToastificationType.info,
      primaryColor: AppColors.info,
      icon: AppIcons.info,
    );
  }

  static void _showToast({
    required BuildContext context,
    required String title,
    required String message,
    required ToastificationType type,
    required Color primaryColor,
    required IconData icon,
  }) {
    toastification.show(
      context: context,
      type: type,
      style: ToastificationStyle.flat,
      primaryColor: primaryColor,
      backgroundColor: AppColors.surface,
      foregroundColor: AppColors.textPrimary,
      icon: Icon(icon, size: 24, color: primaryColor),
      title: Text(
        title,
        style: TextStyle(fontWeight: FontWeight.bold, fontSize: 14),
      ),
      description: Text(message, style: TextStyle(fontSize: 13)),
      alignment: Alignment.topCenter,
      autoCloseDuration: const Duration(seconds: 3),
      padding: EdgeInsets.symmetric(horizontal: 16, vertical: 12),
      margin: EdgeInsets.symmetric(horizontal: 16, vertical: 8),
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
      animationBuilder: (context, animation, alignment, child) {
        return SlideTransition(
          position:
              Tween<Offset>(
                begin: const Offset(0, -1.5),
                end: const Offset(0, 0),
              ).animate(
                CurvedAnimation(
                  parent: animation,
                  curve: Curves.easeOutBack,
                  reverseCurve: Curves.easeIn,
                ),
              ),
          child: child,
        );
      },
    );
  }
}
