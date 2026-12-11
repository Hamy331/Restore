import 'package:flutter/material.dart';
import 'package:intl/intl.dart';
import 'package:restore/core/constants/app_colors.dart';
import 'package:restore/core/constants/app_icons.dart';
import 'package:restore/l10n/app_localizations.dart';
import 'package:restore/shared/widgets/desktop/desktop_layout.dart';

import '../models/professional.dart';

/// Thẻ Người bán Professional ở tab Tài khoản: còn hạn tới ngày nào, hết hạn
/// (nhãn tạm ẩn) hoặc lời mời chuyển sang Professional. Độc lập với gói Business.
class ProfessionalStatusCard extends StatelessWidget {
  const ProfessionalStatusCard({
    super.key,
    this.access,
    this.now,
    required this.onOpen,
  });

  final ProfessionalAccess? access;
  final DateTime? now;
  final VoidCallback onOpen;

  @override
  Widget build(BuildContext context) {
    final l = AppLocalizations.of(context)!;
    final value = access ?? const ProfessionalAccess();
    final current = now ?? DateTime.now();
    final status = value.statusAt(current);
    final expired = status == ProfessionalStatus.expired;
    final body = switch (status) {
      ProfessionalStatus.active => l.professionalPaidUntil(
        DateFormat('dd/MM/yyyy').format(value.endsAt!.toLocal()),
      ),
      ProfessionalStatus.expired => l.professionalExpiredPersonal,
      ProfessionalStatus.none => l.professionalInvite,
    };
    final color = expired ? AppColors.warning : AppColors.primaryDark;
    // Desktop: một dòng, nút thao tác bên phải để không chiếm chỗ danh sách tin
    final desktop = isDesktopLayout(context);
    final action = TextButton.icon(
      key: const ValueKey('professional-status-action'),
      onPressed: onOpen,
      icon: const Icon(AppIcons.chevronRight, size: 16),
      label: Text(switch (status) {
        ProfessionalStatus.active => l.professionalManage,
        ProfessionalStatus.expired => l.professionalRenew,
        ProfessionalStatus.none => l.professionalActivate,
      }),
    );
    return Container(
      key: const ValueKey('professional-status-card'),
      margin: const EdgeInsets.only(bottom: 16),
      padding: desktop
          ? const EdgeInsets.fromLTRB(14, 8, 8, 8)
          : const EdgeInsets.all(14),
      decoration: BoxDecoration(
        color: expired ? AppColors.warningBg : AppColors.primarySoft,
        borderRadius: isDesktopLayout(context)
            ? desktopContentRadius
            : BorderRadius.circular(16),
        border: Border.all(color: color.withValues(alpha: 0.2)),
      ),
      child: Row(
        crossAxisAlignment: desktop
            ? CrossAxisAlignment.center
            : CrossAxisAlignment.start,
        children: [
          Icon(AppIcons.pro, size: 20, color: color),
          const SizedBox(width: 10),
          Expanded(
            child: Column(
              crossAxisAlignment: CrossAxisAlignment.start,
              children: [
                Text(
                  l.sellerProfessionalBadge,
                  style: TextStyle(
                    fontSize: 14,
                    fontWeight: FontWeight.w700,
                    color: color,
                  ),
                ),
                const SizedBox(height: 3),
                Text(
                  body,
                  style: const TextStyle(
                    fontSize: 12.5,
                    height: 1.45,
                    color: AppColors.textPrimary,
                  ),
                ),
                if (!desktop) ...[const SizedBox(height: 8), action],
              ],
            ),
          ),
          if (desktop) ...[const SizedBox(width: 12), action],
        ],
      ),
    );
  }
}
