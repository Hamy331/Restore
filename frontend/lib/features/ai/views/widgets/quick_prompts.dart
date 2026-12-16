import 'package:flutter/material.dart';

import '../../../../l10n/app_localizations.dart';

/// Hàng nút gợi ý nhanh phía trên ô nhập (Điện thoại, Laptop, Máy ảnh):
/// bấm thì điền câu mẫu vào ô nhập, chưa gửi đi
class QuickPrompts extends StatelessWidget {
  const QuickPrompts({super.key, required this.enabled, required this.onPick});
  final bool enabled;

  /// Nhận câu mẫu của nút được bấm
  final ValueChanged<String> onPick;

  @override
  Widget build(BuildContext context) {
    final l10n = AppLocalizations.of(context)!;
    final prompts = [
      (Icons.phone_iphone, l10n.aiPhoneShortcut, l10n.aiSampleIphoneQuery),
      (
        Icons.laptop_mac,
        l10n.aiLaptopShortcut,
        l10n.aiSampleStudentLaptopQuery,
      ),
      (
        Icons.photo_camera_outlined,
        l10n.aiCameraShortcut,
        l10n.aiSampleCameraQuery,
      ),
    ];
    return SizedBox(
      height: 40,
      child: ListView(
        scrollDirection: Axis.horizontal,
        padding: const EdgeInsets.symmetric(horizontal: 16),
        children: [
          for (final (icon, label, prompt) in prompts)
            Padding(
              padding: const EdgeInsets.only(right: 8),
              child: OutlinedButton.icon(
                style: OutlinedButton.styleFrom(
                  foregroundColor: Colors.black87,
                  side: const BorderSide(color: Color(0xFFE8E8E8)),
                  shape: RoundedRectangleBorder(
                    borderRadius: BorderRadius.circular(12),
                  ),
                ),
                onPressed: enabled ? () => onPick(prompt) : null,
                icon: Icon(icon, size: 17),
                label: Text(label),
              ),
            ),
        ],
      ),
    );
  }
}
