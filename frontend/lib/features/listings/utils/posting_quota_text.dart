import 'package:restore/l10n/app_localizations.dart';
import '../models/posting_quota.dart';

/// Ngày cấp lượt theo giờ Việt Nam, không phụ thuộc múi giờ của thiết bị.
String quotaResetDate(DateTime end) {
  final local = end.toUtc().add(const Duration(hours: 7));
  return '${local.day}/${local.month}';
}

String postingQuotaRemainingText(
  AppLocalizations l10n,
  CategoryPostingQuota quota,
) {
  final end = quota.cycleEndsAt;
  final name = quota.groupLabel(l10n.localeName);
  if (end != null && name != null) {
    return l10n.postingQuotaGroupRemaining(
      name,
      quota.remaining,
      quota.limit,
      quotaResetDate(end),
    );
  }
  return l10n.postingQuotaRemainingInCategory(quota.remaining, quota.limit);
}
