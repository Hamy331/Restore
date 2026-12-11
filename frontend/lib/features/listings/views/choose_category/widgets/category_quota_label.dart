import 'package:flutter/material.dart';
import 'package:restore/core/constants/app_colors.dart';
import 'package:restore/l10n/app_localizations.dart';
import 'package:restore/shared/widgets/app_quota_indicator.dart';
import '../../../models/posting_quota.dart';
import '../../../utils/posting_quota_text.dart';

/// Nhãn lượt đăng ngắn dưới một danh mục: "Còn 2/3 lượt" hoặc "Đã dùng hết 3 lượt".
/// Tên nhóm và ngày cấp lại nằm ở thẻ [GroupQuotaSummary] phía trên danh sách.
class CategoryQuotaLabel extends StatelessWidget {
  final CategoryPostingQuota quota;

  const CategoryQuotaLabel({super.key, required this.quota});

  @override
  Widget build(BuildContext context) {
    final l10n = AppLocalizations.of(context)!;
    final level = AppQuotaLevel.of(quota.used, quota.limit);

    if (quota.groupId != null) {
      return Align(
        alignment: Alignment.centerLeft,
        child: AppQuotaBadge(
          level: level,
          label: quota.isFull
              ? l10n.postingQuotaFull(quota.limit)
              : l10n.postingQuotaLeftShort(quota.remaining, quota.limit),
        ),
      );
    }
    return Row(
      children: [
        AppQuotaBadge(
          level: level,
          label: quota.isFull
              ? l10n.postingQuotaFull(quota.limit)
              : l10n.postingQuotaUsage(quota.used, quota.limit),
        ),
        const SizedBox(width: 10),
        SizedBox(
          width: 12.0 * quota.limit.clamp(1, 6),
          child: AppQuotaMeter(used: quota.used, limit: quota.limit, height: 4),
        ),
      ],
    );
  }
}

/// Thẻ lượt đăng miễn phí của các nhóm hạn mức trong một danh mục cha:
/// tên nhóm, thanh đã dùng, số lượt còn lại và ngày cấp lại (giờ Việt Nam).
class GroupQuotaSummary extends StatelessWidget {
  final List<CategoryPostingQuota> groups;

  const GroupQuotaSummary({super.key, required this.groups});

  @override
  Widget build(BuildContext context) {
    final l10n = AppLocalizations.of(context)!;
    return Container(
      key: const ValueKey('group-quota-summary'),
      margin: const EdgeInsets.fromLTRB(4, 8, 4, 4),
      padding: const EdgeInsets.fromLTRB(14, 12, 14, 12),
      decoration: BoxDecoration(
        color: AppColors.fill,
        borderRadius: BorderRadius.circular(12),
      ),
      child: Column(
        crossAxisAlignment: CrossAxisAlignment.stretch,
        children: [
          Text(
            l10n.postingQuotaFreeTitle,
            style: const TextStyle(
              fontSize: 12,
              fontWeight: FontWeight.w600,
              color: AppColors.textSecondary,
            ),
          ),
          for (final (index, group) in groups.indexed) ...[
            SizedBox(height: index == 0 ? 8 : 14),
            _GroupRow(quota: group),
          ],
        ],
      ),
    );
  }
}

class _GroupRow extends StatelessWidget {
  final CategoryPostingQuota quota;

  const _GroupRow({required this.quota});

  @override
  Widget build(BuildContext context) {
    final l10n = AppLocalizations.of(context)!;
    final level = AppQuotaLevel.of(quota.used, quota.limit);
    final end = quota.cycleEndsAt;
    return Column(
      crossAxisAlignment: CrossAxisAlignment.stretch,
      children: [
        Row(
          crossAxisAlignment: CrossAxisAlignment.start,
          children: [
            Expanded(
              child: Text(
                quota.groupLabel(l10n.localeName) ?? '',
                style: const TextStyle(
                  fontSize: 13,
                  fontWeight: FontWeight.w600,
                  color: AppColors.textPrimary,
                  height: 1.3,
                ),
              ),
            ),
            const SizedBox(width: 12),
            Text(
              quota.isFull
                  ? l10n.postingQuotaFull(quota.limit)
                  : l10n.postingQuotaLeftShort(quota.remaining, quota.limit),
              style: TextStyle(
                fontSize: 13,
                fontWeight: FontWeight.w700,
                color: level.color,
              ),
            ),
          ],
        ),
        const SizedBox(height: 6),
        AppQuotaMeter(used: quota.used, limit: quota.limit, height: 4),
        if (end != null) ...[
          const SizedBox(height: 4),
          Text(
            l10n.postingQuotaResetShort(quotaResetDate(end)),
            style: const TextStyle(
              fontSize: 11,
              color: AppColors.textSecondary,
            ),
          ),
        ],
      ],
    );
  }
}
