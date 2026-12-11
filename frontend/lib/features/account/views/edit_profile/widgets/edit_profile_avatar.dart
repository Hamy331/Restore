import 'dart:typed_data';

import 'package:flutter/material.dart';

import '../../../../../core/constants/app_colors.dart';
import '../../../../../l10n/app_localizations.dart';
import '../../../../../shared/widgets/app_action_buttons.dart';
import '../../../../../shared/widgets/app_local_image.dart';
import '../../../../../shared/widgets/loading/app_loading_indicator.dart';

/// Ảnh đại diện tròn ở giữa, bên dưới là link "Đổi ảnh đại diện"; bấm ảnh
/// hoặc link đều gọi [onTap]. [bytes] là ảnh vừa chọn đang tải lên (hiện
/// ngay cho người dùng thấy). Chưa có ảnh thì hiện hình người xám.
class EditProfileAvatar extends StatelessWidget {
  const EditProfileAvatar({
    super.key,
    required this.onTap,
    this.bytes,
    this.url,
    this.busy = false,
  });

  static const double size = 112;
  final Uint8List? bytes;
  final String? url;
  final bool busy;
  final VoidCallback onTap;

  @override
  Widget build(BuildContext context) {
    final l = AppLocalizations.of(context)!;
    final Widget image = bytes != null
        ? Image.memory(bytes!, fit: BoxFit.cover, gaplessPlayback: true)
        : url != null
        ? AppLocalImage(path: url!, cacheWidth: 400)
        : const Center(
            child: Icon(Icons.person, size: 64, color: Colors.white),
          );
    return Center(
      child: Column(
        mainAxisSize: MainAxisSize.min,
        children: [
          Semantics(
            button: true,
            label: l.accChangeProfilePhoto,
            child: GestureDetector(
              key: const ValueKey('edit-profile-avatar'),
              onTap: busy ? null : onTap,
              child: Container(
                width: size,
                height: size,
                decoration: BoxDecoration(
                  shape: BoxShape.circle,
                  color: const Color(0xFFD9D9D9),
                  // viền cùng màu nền trang để tách khỏi ảnh bìa phía sau
                  border: Border.all(color: AppColors.surface, width: 4),
                ),
                child: ClipOval(
                  child: Stack(
                    fit: StackFit.expand,
                    children: [
                      image,
                      if (busy)
                        const ColoredBox(
                          color: Color(0x55000000),
                          child: Center(child: AppLoadingIndicator()),
                        ),
                    ],
                  ),
                ),
              ),
            ),
          ),
          const SizedBox(height: 8),
          AppLinkButton(
            key: const ValueKey('edit-profile-upload'),
            icon: Icons.photo_camera_outlined,
            label: l.accChangeProfilePhoto,
            onPressed: busy ? null : onTap,
          ),
        ],
      ),
    );
  }
}
