import 'package:flutter/material.dart';
import 'package:intl/intl.dart';
import 'package:restore/core/constants/app_colors.dart';
import 'package:restore/core/constants/app_icons.dart';
import 'package:restore/data/models/enums/subscription_plan.dart';
import 'package:restore/l10n/app_localizations.dart';
import 'package:restore/shared/widgets/glass/app_glass_container.dart';
import 'package:restore/shared/widgets/glass/app_glass_sheet.dart';

import '../../../models/plan_package.dart';

/// Một cột gói trong bảng so sánh. [actionLabel] là chữ trên nút, null thì
/// không có nút (cột Miễn phí chỉ để đối chiếu); [onAction] null thì nút bị
/// khoá (hạ gói khi gói cao hơn còn hạn, kỳ chưa bán).
class PlanColumn {
  const PlanColumn({
    required this.package,
    required this.price,
    required this.isCurrent,
    required this.actionLabel,
    this.onAction,
  });

  final PlanPackage package;

  /// Số xu của kỳ đang chọn đã định dạng, "—" nếu gói chưa bán theo kỳ này
  final String price;
  final bool isCurrent;
  final String? actionLabel;
  final VoidCallback? onAction;
}

/// Bảng so sánh các gói Business: mỗi gói một cột, mỗi quyền lợi một hàng,
/// hàng cuối là giá và nút mua. Gói đang dùng được tô nền vàng nhạt cả cột.
class PlanCompareTable extends StatelessWidget {
  const PlanCompareTable({
    super.key,
    required this.columns,
    required this.priceLabel,
    required this.priceUnit,
  });

  final List<PlanColumn> columns;

  /// Nhãn hàng giá ("Giá theo tháng" / "Giá theo năm") và dòng nhỏ dưới giá
  final String priceLabel, priceUnit;

  static const _labelFlex = 135, _planFlex = 100;

  @override
  Widget build(BuildContext context) {
    final l10n = AppLocalizations.of(context)!;
    final locale = Localizations.localeOf(context).toLanguageTag();
    String percent(int value) => value > 0 ? '$value%' : '—';
    final multiplier = NumberFormat('0.##', locale);
    final rows = <(String, String?, String Function(PlanPackage))>[
      (
        l10n.plansRowQuota,
        null,
        (p) => '×${multiplier.format(p.quotaMultiplierPercent / 100)}',
      ),
      (l10n.plansRowDrafts, null, (p) => '${p.draftLimit}'),
      (l10n.plansRowDisplayDays, null, (p) => '${p.displayDays}'),
      (
        l10n.plansRowServiceDiscount,
        null,
        (p) => percent(p.serviceDiscountPercent),
      ),
    ];

    final table = Table(
      columnWidths: {
        0: const FlexColumnWidth(_labelFlex / 100),
        for (var i = 0; i < columns.length; i++)
          i + 1: const FlexColumnWidth(_planFlex / 100),
      },
      defaultVerticalAlignment: TableCellVerticalAlignment.middle,
      border: const TableBorder(
        horizontalInside: BorderSide(color: AppColors.border),
      ),
      children: [
        TableRow(
          children: [
            Padding(
              padding: const EdgeInsets.fromLTRB(14, 16, 6, 14),
              child: Column(
                crossAxisAlignment: CrossAxisAlignment.start,
                children: [
                  Text(
                    l10n.plansCompareTitle,
                    style: const TextStyle(
                      fontSize: 16,
                      fontWeight: FontWeight.w600,
                      color: AppColors.textPrimary,
                    ),
                  ),
                  const SizedBox(height: 4),
                  Text(
                    l10n.plansCompareSubtitle,
                    style: const TextStyle(
                      fontSize: 12,
                      height: 1.35,
                      color: AppColors.textSecondary,
                    ),
                  ),
                ],
              ),
            ),
            for (final column in columns) _Header(column: column),
          ],
        ),
        for (final (label, note, value) in rows)
          TableRow(
            children: [
              _LabelCell(label: label, note: note),
              for (final column in columns) _ValueCell(value(column.package)),
            ],
          ),
        TableRow(
          children: [
            _LabelCell(label: priceLabel),
            // Canh trên để nút các cột thẳng hàng dù dòng đơn vị xuống dòng
            for (final column in columns)
              TableCell(
                verticalAlignment: TableCellVerticalAlignment.top,
                child: _PriceCell(column: column, unit: priceUnit),
              ),
          ],
        ),
      ],
    );

    return AppGlassContainer(
      padding: EdgeInsets.zero,
      child: Stack(
        children: [
          // Nền và viền của cột gói đang dùng, trải suốt chiều cao bảng
          Positioned.fill(
            child: Row(
              crossAxisAlignment: CrossAxisAlignment.stretch,
              children: [
                const Spacer(flex: _labelFlex),
                for (final column in columns)
                  Expanded(
                    flex: _planFlex,
                    child: column.isCurrent
                        ? Padding(
                            padding: const EdgeInsets.symmetric(vertical: 6),
                            child: DecoratedBox(
                              key: const ValueKey('business-plan-current'),
                              decoration: BoxDecoration(
                                color: AppColors.actionSoft,
                                borderRadius: BorderRadius.circular(14),
                                border: Border.all(
                                  color: AppColors.actionPrimary.withValues(
                                    alpha: 0.45,
                                  ),
                                ),
                              ),
                            ),
                          )
                        : const SizedBox.shrink(),
                  ),
              ],
            ),
          ),
          table,
        ],
      ),
    );
  }
}

class _Header extends StatelessWidget {
  const _Header({required this.column});

  final PlanColumn column;

  IconData get _icon => switch (column.package.plan) {
    SubscriptionPlan.personal => AppIcons.user,
    SubscriptionPlan.basic => AppIcons.pro,
    SubscriptionPlan.growing => AppIcons.activity,
    SubscriptionPlan.shop => AppIcons.store,
  };

  @override
  Widget build(BuildContext context) {
    final l10n = AppLocalizations.of(context)!;
    return Padding(
      key: ValueKey('business-plan-${column.package.tier}'),
      padding: const EdgeInsets.fromLTRB(4, 16, 4, 14),
      child: Column(
        children: [
          AppGlassIconBadge(icon: _icon, size: 38),
          const SizedBox(height: 8),
          FittedBox(
            fit: BoxFit.scaleDown,
            child: Text(
              column.package.plan.label(l10n),
              maxLines: 1,
              style: const TextStyle(
                fontSize: 16,
                fontWeight: FontWeight.w600,
                color: AppColors.textPrimary,
              ),
            ),
          ),
          // Giữ chỗ dòng "Đang dùng" ở mọi cột để biểu tượng thẳng hàng
          const SizedBox(height: 4),
          SizedBox(
            height: 15,
            child: column.isCurrent
                ? Text(
                    l10n.plansInUse,
                    style: const TextStyle(
                      fontSize: 11,
                      fontWeight: FontWeight.w500,
                      color: AppColors.actionPrimary,
                    ),
                  )
                : null,
          ),
        ],
      ),
    );
  }
}

class _LabelCell extends StatelessWidget {
  const _LabelCell({required this.label, this.note});

  final String label;
  final String? note;

  @override
  Widget build(BuildContext context) => Padding(
    padding: const EdgeInsets.fromLTRB(14, 12, 6, 12),
    child: Column(
      crossAxisAlignment: CrossAxisAlignment.start,
      children: [
        Text(
          label,
          style: const TextStyle(
            fontSize: 13,
            height: 1.3,
            color: AppColors.textPrimary,
          ),
        ),
        if (note != null) ...[
          const SizedBox(height: 2),
          Text(
            note!,
            style: const TextStyle(
              fontSize: 11,
              height: 1.3,
              color: AppColors.textSecondary,
            ),
          ),
        ],
      ],
    ),
  );
}

class _ValueCell extends StatelessWidget {
  const _ValueCell(this.value);

  final String value;

  @override
  Widget build(BuildContext context) => Padding(
    padding: const EdgeInsets.symmetric(horizontal: 4, vertical: 12),
    child: Text(
      value,
      textAlign: TextAlign.center,
      style: const TextStyle(fontSize: 14, color: AppColors.textPrimary),
    ),
  );
}

class _PriceCell extends StatelessWidget {
  const _PriceCell({required this.column, required this.unit});

  final PlanColumn column;
  final String unit;

  @override
  Widget build(BuildContext context) {
    // Gia hạn gói đang dùng là nút viền xanh (nền cột đã xanh nhạt), mua /
    // nâng gói là nút xanh
    final tonal = column.isCurrent;
    return Padding(
      padding: const EdgeInsets.fromLTRB(6, 14, 6, 16),
      child: Column(
        children: [
          // Cao cố định: số dài bị thu nhỏ vẫn giữ nút các cột thẳng hàng
          SizedBox(
            height: 27,
            child: FittedBox(
              fit: BoxFit.scaleDown,
              child: Text(
                column.price,
                style: const TextStyle(
                  fontSize: 24,
                  height: 1.1,
                  fontWeight: FontWeight.w600,
                  color: AppColors.textPrimary,
                ),
              ),
            ),
          ),
          const SizedBox(height: 2),
          // Một dòng ở mọi cột (thu nhỏ nếu hẹp) để nút các cột thẳng hàng
          SizedBox(
            height: 14,
            child: FittedBox(
              fit: BoxFit.scaleDown,
              child: Text(
                unit,
                maxLines: 1,
                style: const TextStyle(
                  fontSize: 11,
                  color: AppColors.textSecondary,
                ),
              ),
            ),
          ),
          const SizedBox(height: 10),
          SizedBox(
            width: double.infinity,
            height: 34,
            child: column.actionLabel == null
                ? null
                : FilledButton(
                    onPressed: column.onAction,
                    style: FilledButton.styleFrom(
                      padding: const EdgeInsets.symmetric(horizontal: 6),
                      minimumSize: Size.zero,
                      tapTargetSize: MaterialTapTargetSize.shrinkWrap,
                      backgroundColor: tonal
                          ? AppColors.surface
                          : AppColors.actionPrimary,
                      side: tonal
                          ? const BorderSide(color: AppColors.actionPrimary)
                          : null,
                      foregroundColor: tonal
                          ? AppColors.actionPrimary
                          : AppColors.onAction,
                      disabledBackgroundColor: AppColors.fill,
                      disabledForegroundColor: AppColors.textSecondary,
                      shape: RoundedRectangleBorder(
                        borderRadius: BorderRadius.circular(8),
                      ),
                      textStyle: const TextStyle(
                        fontSize: 13,
                        fontWeight: FontWeight.w500,
                      ),
                    ),
                    child: FittedBox(
                      fit: BoxFit.scaleDown,
                      child: Text(column.actionLabel!, maxLines: 1),
                    ),
                  ),
          ),
        ],
      ),
    );
  }
}
