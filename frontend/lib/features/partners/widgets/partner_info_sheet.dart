import 'package:flutter/material.dart';
import 'package:intl/intl.dart';
import 'package:restore/core/constants/app_colors.dart';
import 'package:restore/core/constants/app_icons.dart';
import 'package:restore/data/models/partner_policy.dart';
import 'package:restore/l10n/app_localizations.dart';
import 'package:restore/shared/widgets/glass/app_glass_sheet.dart';

/// Sheet giải thích ba nhãn người bán: Đã xác minh (số điện thoại),
/// Người bán chuyên nghiệp và Đối tác. Truyền [policy] / [partnerSince] của
/// một Đối tác để hiện cam kết của người bán đó ở đầu sheet.
Future<void> showPartnerInfoSheet(
  BuildContext context, {
  String? name,
  PartnerPolicy? policy,
  DateTime? partnerSince,
}) {
  final l10n = AppLocalizations.of(context)!;
  return showAppGlassSheet<void>(
    context,
    title: l10n.sellerBadgesTitle,
    subtitle: l10n.sellerBadgesSubtitle,
    icon: AppIcons.shield,
    builder: (_) => SingleChildScrollView(
      padding: const EdgeInsets.fromLTRB(20, 4, 20, 20),
      child: Column(
        crossAxisAlignment: CrossAxisAlignment.stretch,
        children: [
          if (policy != null) ...[
            _PartnerCommitment(
              name: name,
              policy: policy,
              partnerSince: partnerSince,
            ),
            const SizedBox(height: 16),
          ],
          _BadgeTile(
            icon: AppIcons.verified,
            color: AppColors.success,
            title: l10n.sellerBadgeVerifiedTitle,
            body: l10n.sellerBadgeVerifiedBody,
          ),
          const SizedBox(height: 10),
          _BadgeTile(
            icon: AppIcons.pro,
            color: AppColors.primaryDark,
            title: l10n.sellerProfessionalBadge,
            body: l10n.sellerBadgeProfessionalBody,
          ),
          const SizedBox(height: 10),
          _BadgeTile(
            icon: AppIcons.shield,
            color: const Color(0xFF2563EB),
            title: l10n.sellerPartnerBadge,
            body: l10n.sellerBadgePartnerBody,
          ),
          const SizedBox(height: 16),
          Row(
            crossAxisAlignment: CrossAxisAlignment.start,
            children: [
              const Icon(
                AppIcons.info,
                size: 16,
                color: AppColors.textSecondary,
              ),
              const SizedBox(width: 8),
              Expanded(
                child: Text(
                  l10n.sellerBadgesNote,
                  style: const TextStyle(
                    fontSize: 12.5,
                    height: 1.45,
                    color: AppColors.textSecondary,
                  ),
                ),
              ),
            ],
          ),
        ],
      ),
    ),
  );
}

class _BadgeTile extends StatelessWidget {
  final IconData icon;
  final Color color;
  final String title;
  final String body;

  const _BadgeTile({
    required this.icon,
    required this.color,
    required this.title,
    required this.body,
  });

  @override
  Widget build(BuildContext context) {
    return Container(
      padding: const EdgeInsets.all(14),
      decoration: BoxDecoration(
        color: Colors.white.withValues(alpha: 0.72),
        borderRadius: BorderRadius.circular(18),
        border: Border.all(color: color.withValues(alpha: 0.16)),
      ),
      child: Row(
        crossAxisAlignment: CrossAxisAlignment.start,
        children: [
          Container(
            width: 36,
            height: 36,
            decoration: BoxDecoration(
              color: color.withValues(alpha: 0.1),
              borderRadius: BorderRadius.circular(12),
            ),
            child: Icon(icon, size: 18, color: color),
          ),
          const SizedBox(width: 12),
          Expanded(
            child: Column(
              crossAxisAlignment: CrossAxisAlignment.start,
              children: [
                Text(
                  title,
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
                    fontSize: 13,
                    height: 1.4,
                    color: AppColors.textSecondary,
                  ),
                ),
              ],
            ),
          ),
        ],
      ),
    );
  }
}

/// Cam kết của một Đối tác: bảo hành, đổi trả và ngày được duyệt
class _PartnerCommitment extends StatelessWidget {
  final String? name;
  final PartnerPolicy policy;
  final DateTime? partnerSince;

  const _PartnerCommitment({
    this.name,
    required this.policy,
    this.partnerSince,
  });

  @override
  Widget build(BuildContext context) {
    final l10n = AppLocalizations.of(context)!;
    final locale = Localizations.localeOf(context).toLanguageTag();
    const accent = Color(0xFF2563EB);
    final since = partnerSince;
    return Container(
      padding: const EdgeInsets.fromLTRB(14, 12, 14, 12),
      decoration: BoxDecoration(
        borderRadius: BorderRadius.circular(18),
        color: accent.withValues(alpha: 0.06),
        border: Border.all(color: accent.withValues(alpha: 0.22)),
      ),
      child: Column(
        crossAxisAlignment: CrossAxisAlignment.start,
        children: [
          Row(
            children: [
              const Icon(AppIcons.shield, size: 18, color: accent),
              const SizedBox(width: 8),
              Expanded(
                child: Text(
                  name ?? l10n.sellerPartnerBadge,
                  maxLines: 1,
                  overflow: TextOverflow.ellipsis,
                  style: const TextStyle(
                    fontSize: 14,
                    fontWeight: FontWeight.w700,
                    color: AppColors.textPrimary,
                  ),
                ),
              ),
            ],
          ),
          const SizedBox(height: 6),
          Text(
            l10n.partnerPolicyLine(policy.warrantyMonths, policy.returnDays),
            style: const TextStyle(fontSize: 13, color: AppColors.textPrimary),
          ),
          if (since != null) ...[
            const SizedBox(height: 4),
            Text(
              l10n.partnerSinceLabel(
                DateFormat.yMd(locale).format(since.toLocal()),
              ),
              style: const TextStyle(
                fontSize: 12.5,
                color: AppColors.textSecondary,
              ),
            ),
          ],
        ],
      ),
    );
  }
}
