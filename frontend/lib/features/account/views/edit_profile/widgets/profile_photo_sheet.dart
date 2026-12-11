import 'package:flutter/material.dart';

import '../../../../../core/constants/app_colors.dart';
import '../../../../../core/constants/app_icons.dart';
import '../../../../../l10n/app_localizations.dart';

enum ProfilePhotoAction { camera, gallery, remove }

/// Bảng chọn ảnh như các ứng dụng quen thuộc: chụp ảnh, chọn từ thư viện,
/// và xoá ảnh khi đang có ảnh ([canRemove]). Trả về null nếu đóng.
Future<ProfilePhotoAction?> showProfilePhotoSheet(
  BuildContext context, {
  required String title,
  required bool canRemove,
}) {
  final l = AppLocalizations.of(context)!;
  return showModalBottomSheet<ProfilePhotoAction>(
    context: context,
    backgroundColor: AppColors.surface,
    showDragHandle: true,
    builder: (sheetContext) {
      Widget item(
        ProfilePhotoAction action,
        IconData icon,
        String label, {
        bool danger = false,
      }) {
        final color = danger ? AppColors.error : AppColors.textPrimary;
        return ListTile(
          key: ValueKey('profile-photo-${action.name}'),
          leading: Icon(icon, color: color, size: 22),
          title: Text(label, style: TextStyle(fontSize: 15, color: color)),
          onTap: () => Navigator.of(sheetContext).pop(action),
        );
      }

      return SafeArea(
        top: false,
        child: Column(
          mainAxisSize: MainAxisSize.min,
          crossAxisAlignment: CrossAxisAlignment.stretch,
          children: [
            Padding(
              padding: const EdgeInsets.fromLTRB(20, 0, 20, 8),
              child: Text(
                title,
                style: const TextStyle(
                  fontSize: 16,
                  fontWeight: FontWeight.w600,
                  color: AppColors.textPrimary,
                ),
              ),
            ),
            item(ProfilePhotoAction.camera, AppIcons.camera, l.takePhoto),
            item(
              ProfilePhotoAction.gallery,
              AppIcons.gallery,
              l.chooseFromGallery,
            ),
            if (canRemove)
              item(
                ProfilePhotoAction.remove,
                AppIcons.delete,
                l.accRemoveAvatar,
                danger: true,
              ),
            const SizedBox(height: 12),
          ],
        ),
      );
    },
  );
}
