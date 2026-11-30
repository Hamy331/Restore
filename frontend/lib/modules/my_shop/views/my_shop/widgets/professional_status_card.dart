import 'package:flutter/material.dart';
import 'package:intl/intl.dart';
import 'package:restore/core/constants/app_colors.dart';
import 'package:restore/core/constants/app_icons.dart';
import 'package:restore/l10n/app_localizations.dart';
import '../../../models/professional_subscription.dart';
import 'my_shop_status_card.dart';

/// Trạng thái Professional tách khỏi gói Business và trạng thái duyệt hồ sơ.
class ProfessionalStatusCard extends StatelessWidget {
  const ProfessionalStatusCard({
    super.key,
    this.access,
    this.hasShop = false,
    this.now,
    required this.onOpen,
  });

  final ProfessionalAccess? access;
  final bool hasShop;
  final DateTime? now;
  final VoidCallback onOpen;

  @override
  Widget build(BuildContext context) {
    final l = AppLocalizations.of(context)!;
    final value = access ?? const ProfessionalAccess();
    final current = now ?? DateTime.now();
    final active = value.activeAt(current);
    final status = value.statusAt(current);
    final expired =
        status == ProfessionalStatus.expired ||
        (!active && value.endsAt != null && !value.endsAt!.isAfter(current));
    final String body;
    if (active && status == ProfessionalStatus.trial) {
      body = l.professionalTrialRemaining(value.trialDaysLeftAt(current));
    } else if (active && status == ProfessionalStatus.paid) {
      final date = DateFormat(
        'dd/MM/yyyy',
      ).format(value.endsAt!.toUtc().add(const Duration(hours: 7)));
      body = l.professionalPaidUntil(date);
    } else {
      body = expired
          ? l.professionalExpiredPersonal
          : l.professionalFreeRegistration;
    }
    return MyShopStatusCard(
      icon: AppIcons.store,
      title: 'Shop Professional',
      body: body,
      color: expired ? AppColors.warning : AppColors.primaryDark,
      background: expired ? AppColors.warningBg : AppColors.primarySoft,
      action: TextButton.icon(
        key: const ValueKey('professional-status-action'),
        onPressed: onOpen,
        icon: const Icon(AppIcons.chevronRight, size: 16),
        label: Text(
          expired
              ? l.professionalRenew
              : active || hasShop
              ? l.professionalManage
              : l.professionalActivate,
        ),
      ),
    );
  }
}
