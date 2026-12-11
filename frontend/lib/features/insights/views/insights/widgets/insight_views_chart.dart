import 'dart:math' as math;

import 'package:flutter/material.dart';
import 'package:intl/intl.dart';
import 'package:restore/core/constants/app_colors.dart';
import 'package:restore/l10n/app_localizations.dart';

import '../../../models/seller_insights.dart';

/// Biểu đồ cột theo ngày: cột xanh là lượt xem, cột vàng là lượt lưu, chung
/// một trục. Chạm vào ngày để xem số liệu của ngày đó ở dòng phía trên; trục y
/// chỉ ghi mốc cao nhất, trục x ghi ngày đầu, giữa và cuối kỳ.
class InsightViewsChart extends StatelessWidget {
  const InsightViewsChart({
    super.key,
    required this.days,
    required this.selected,
    required this.onSelect,
  });

  final List<InsightDay> days;
  final int? selected;
  final ValueChanged<int> onSelect;

  static const double _height = 140;

  /// Mốc trục y tròn số (1, 2, 5, 10, 20, 50...) không nhỏ hơn [value]
  static int niceMax(int value) {
    if (value <= 0) return 1;
    final magnitude = math
        .pow(10, (math.log(value) / math.ln10).floor())
        .toInt();
    for (final step in const [1, 2, 5, 10]) {
      if (step * magnitude >= value) return step * magnitude;
    }
    return 10 * magnitude;
  }

  @override
  Widget build(BuildContext context) {
    final l = AppLocalizations.of(context)!;
    final format = DateFormat('dd/MM');
    final top = niceMax(
      days.fold<int>(0, (m, d) => math.max(m, math.max(d.views, d.saves))),
    );
    final pick = selected;
    final caption = pick != null && pick < days.length
        ? _dayLabel(l, format, days[pick])
        : l.insChartHint;
    final axis = const TextStyle(fontSize: 11, color: AppColors.textSecondary);
    return Column(
      crossAxisAlignment: CrossAxisAlignment.stretch,
      children: [
        Text(
          caption,
          key: const ValueKey('ins-chart-caption'),
          style: TextStyle(
            fontSize: 13,
            fontWeight: pick == null ? FontWeight.w400 : FontWeight.w600,
            color: pick == null
                ? AppColors.textSecondary
                : AppColors.textPrimary,
          ),
        ),
        const SizedBox(height: 10),
        SizedBox(
          height: _height,
          child: Row(
            crossAxisAlignment: CrossAxisAlignment.stretch,
            children: [
              SizedBox(
                width: 28,
                child: Column(
                  mainAxisAlignment: MainAxisAlignment.spaceBetween,
                  crossAxisAlignment: CrossAxisAlignment.end,
                  children: [
                    Text('$top', style: axis),
                    Text('0', style: axis),
                  ],
                ),
              ),
              const SizedBox(width: 6),
              Expanded(
                child: Stack(
                  children: [
                    // Lưới mờ: mốc cao nhất và đường gốc
                    const Positioned(
                      left: 0,
                      right: 0,
                      top: 0,
                      child: Divider(height: 1, color: AppColors.border),
                    ),
                    const Positioned(
                      left: 0,
                      right: 0,
                      bottom: 0,
                      child: Divider(height: 1, color: AppColors.border),
                    ),
                    Row(
                      crossAxisAlignment: CrossAxisAlignment.end,
                      children: [
                        for (final (index, day) in days.indexed)
                          Expanded(
                            child: _Bar(
                              key: ValueKey('ins-bar-$index'),
                              views: day.views / top,
                              saves: day.saves / top,
                              selected: index == pick,
                              label: _dayLabel(l, format, day),
                              onTap: () => onSelect(index),
                            ),
                          ),
                      ],
                    ),
                  ],
                ),
              ),
            ],
          ),
        ),
        const SizedBox(height: 6),
        if (days.isNotEmpty)
          Padding(
            padding: const EdgeInsets.only(left: 34),
            child: Row(
              children: [
                Text(format.format(days.first.date), style: axis),
                const Spacer(),
                if (days.length > 2)
                  Text(format.format(days[days.length ~/ 2].date), style: axis),
                const Spacer(),
                Text(format.format(days.last.date), style: axis),
              ],
            ),
          ),
        const SizedBox(height: 10),
        Row(
          children: [
            _Legend(color: AppColors.actionPrimary, label: l.insViews),
            const SizedBox(width: 16),
            _Legend(color: _saveColor, label: l.insSaves),
          ],
        ),
      ],
    );
  }

  static String _dayLabel(
    AppLocalizations l,
    DateFormat format,
    InsightDay day,
  ) =>
      '${l.insOpenDay(format.format(day.date), day.views)} · '
      '${l.insSaveCount(day.saves)}';
}

class _Legend extends StatelessWidget {
  const _Legend({required this.color, required this.label});

  final Color color;
  final String label;

  @override
  Widget build(BuildContext context) => Row(
    mainAxisSize: MainAxisSize.min,
    children: [
      Container(
        width: 10,
        height: 10,
        decoration: BoxDecoration(
          color: color,
          borderRadius: BorderRadius.circular(3),
        ),
      ),
      const SizedBox(width: 6),
      Text(
        label,
        style: const TextStyle(fontSize: 12, color: AppColors.textSecondary),
      ),
    ],
  );
}

class _Bar extends StatelessWidget {
  const _Bar({
    super.key,
    required this.views,
    required this.saves,
    required this.selected,
    required this.label,
    required this.onTap,
  });

  /// Chiều cao cột lượt xem và lượt lưu so với mốc cao nhất (0–1)
  final double views, saves;
  final bool selected;
  final String label;
  final VoidCallback onTap;

  @override
  Widget build(BuildContext context) => Semantics(
    button: true,
    label: label,
    selected: selected,
    child: GestureDetector(
      behavior: HitTestBehavior.opaque,
      onTap: onTap,
      child: Container(
        // Ngày đang chọn có nền nhạt; khe giữa các ngày
        margin: const EdgeInsets.symmetric(horizontal: 2),
        padding: const EdgeInsets.symmetric(horizontal: 2),
        decoration: BoxDecoration(
          color: selected ? AppColors.primarySoft : null,
          borderRadius: const BorderRadius.vertical(top: Radius.circular(6)),
        ),
        child: Row(
          crossAxisAlignment: CrossAxisAlignment.stretch,
          children: [
            Expanded(
              flex: 2,
              child: _Column(
                fraction: views,
                color: selected
                    ? AppColors.actionPrimaryDark
                    : AppColors.actionPrimary,
              ),
            ),
            const SizedBox(width: 2),
            Expanded(
              child: _Column(fraction: saves, color: _saveColor),
            ),
          ],
        ),
      ),
    ),
  );
}

class _Column extends StatelessWidget {
  const _Column({required this.fraction, required this.color});

  final double fraction;
  final Color color;

  @override
  Widget build(BuildContext context) => Align(
    alignment: Alignment.bottomCenter,
    child: FractionallySizedBox(
      heightFactor: fraction.clamp(0.0, 1.0),
      widthFactor: 1,
      child: Container(
        constraints: const BoxConstraints(minHeight: 2),
        decoration: BoxDecoration(
          color: color,
          borderRadius: const BorderRadius.vertical(top: Radius.circular(3)),
        ),
      ),
    ),
  );
}

/// Cột lượt lưu: xanh nhạt, phân biệt với cột lượt xem xanh đậm
const _saveColor = Color(0xFF8DB8FF);
