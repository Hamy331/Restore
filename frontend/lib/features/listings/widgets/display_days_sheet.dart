import 'package:flutter/material.dart';
import 'package:intl/intl.dart';
import 'package:restore/core/constants/app_colors.dart';
import 'package:restore/core/constants/app_icons.dart';
import 'package:restore/l10n/app_localizations.dart';
import 'package:restore/shared/widgets/app_action_buttons.dart';
import 'package:restore/shared/widgets/glass/app_glass_sheet.dart';
import '../models/display_pricing.dart';
import '../models/posting_quota.dart';

/// Chọn ngày bắt đầu lúc đăng tin ([posting]) hay mua thêm ngày cho tin đang hiển thị ([extend])
enum DisplayDaysMode { posting, extend }

/// Kết quả chọn: [days] là số ngày hiển thị theo gói (đăng tin) hoặc số ngày thêm 15 / 30 (gia hạn)
class DisplayDaysChoice {
  final int days;
  final DateTime? startsAt;
  const DisplayDaysChoice({required this.days, this.startsAt});
}

DateTime _day(DateTime value) => DateTime(value.year, value.month, value.day);

/// Sheet thời gian hiển thị.
///
/// - Đăng tin: thời hạn ban đầu theo gói Business (không mua thêm lúc đăng), chỉ chọn ngày bắt đầu
///   (hôm nay tới [DisplayPricing.maxStartDelayDays] ngày tới).
/// - Gia hạn: thêm đúng 15 hoặc 30 ngày sau hạn hiện tại, giá theo chuyên mục và ưu đãi gói;
///   không giới hạn số lần. Backend tính lại giá khi gia hạn.
Future<DisplayDaysChoice?> showDisplayDaysSheet(
  BuildContext context, {
  required DisplayDaysMode mode,
  required CategoryPostingQuota rule,
  required DisplayPricing pricing,
  required int walletAvailable,
  int? initialDays,
  DateTime? initialStart,
  DateTime? currentEnd,
  String? subtitle,
  Widget? footer,
  DateTime? now,
}) {
  final l = AppLocalizations.of(context)!;
  return showAppGlassSheet<DisplayDaysChoice>(
    context,
    title: mode == DisplayDaysMode.posting ? l.displayDaysTitle : l.accExtend,
    subtitle: subtitle,
    icon: AppIcons.clock,
    builder: (_) => DisplayDaysPicker(
      mode: mode,
      rule: rule,
      pricing: pricing,
      walletAvailable: walletAvailable,
      initialDays: initialDays,
      initialStart: initialStart,
      currentEnd: currentEnd,
      footer: footer,
      now: now,
    ),
  );
}

/// Nội dung sheet chọn ngày (tách riêng để test)
class DisplayDaysPicker extends StatefulWidget {
  const DisplayDaysPicker({
    super.key,
    required this.mode,
    required this.rule,
    required this.pricing,
    required this.walletAvailable,
    this.initialDays,
    this.initialStart,
    this.currentEnd,
    this.footer,
    this.now,
  });

  final DisplayDaysMode mode;
  final CategoryPostingQuota rule;
  final DisplayPricing pricing;
  final int walletAvailable;
  final int? initialDays;
  final DateTime? initialStart;
  final DateTime? currentEnd;
  final Widget? footer;
  final DateTime? now;

  @override
  State<DisplayDaysPicker> createState() => _DisplayDaysPickerState();
}

class _DisplayDaysPickerState extends State<DisplayDaysPicker> {
  late final DateTime _now = widget.now ?? DateTime.now();
  late int _days;
  DateTime? _start;

  bool get _posting => widget.mode == DisplayDaysMode.posting;

  /// Mốc gia hạn có giá của chuyên mục (15 / 30 ngày)
  List<DisplayDayPack> get _packs =>
      widget.pricing.packsFor(widget.rule.dayPacks);

  /// Hạn hiện tại còn hiệu lực (gia hạn cộng tiếp từ đây), theo giờ máy để
  /// ngày hiện ra khớp với dòng tin (API trả giờ UTC)
  DateTime? get _activeEnd {
    final end = widget.currentEnd?.toLocal();
    return end != null && end.isAfter(_now) ? end : null;
  }

  int get _credits => _posting
      ? 0
      : widget.pricing.creditsFor(_days, categoryPacks: widget.rule.dayPacks) ??
            0;

  DateTime get _startDay => _start ?? _now;
  DateTime get _endDate => _posting
      ? _startDay.add(Duration(days: widget.rule.displayDays))
      : (_activeEnd ?? _now).add(Duration(days: _days));

  @override
  void initState() {
    super.initState();
    _start = widget.initialStart != null && widget.initialStart!.isAfter(_now)
        ? widget.initialStart
        : null;
    final packs = _packs;
    _days = _posting
        ? widget.rule.displayDays
        : packs.any((pack) => pack.days == widget.initialDays)
        ? widget.initialDays!
        : packs.isEmpty
        ? 0
        : packs.last.days;
  }

  Future<void> _pickStart() async {
    final today = _day(_now);
    final picked = await showDatePicker(
      context: context,
      initialDate: _day(_startDay),
      firstDate: today,
      lastDate: today.add(Duration(days: widget.pricing.maxStartDelayDays)),
    );
    if (picked == null || !mounted) return;
    setState(() => _start = picked == today ? null : picked);
  }

  @override
  Widget build(BuildContext context) {
    final l = AppLocalizations.of(context)!;
    final date = DateFormat('dd/MM/yyyy');
    final credits = _credits;
    final missing = credits - widget.walletAvailable;

    if (_posting) {
      return _Padded(
        children: [
          Row(
            children: [
              Expanded(
                child: _DateTile(
                  label: l.displayDaysStart,
                  value: _start == null
                      ? l.displayDaysToday
                      : date.format(_start!),
                  onTap: _pickStart,
                ),
              ),
              const SizedBox(width: 10),
              Expanded(
                child: _DateTile(
                  label: l.displayDaysEnd,
                  value: date.format(_endDate),
                ),
              ),
            ],
          ),
          const SizedBox(height: 14),
          _PriceBox(
            headline: l.displayDaysNoCharge,
            lines: [
              l.displayDaysIncluded(widget.rule.displayDays),
              l.displayDaysExtendLater,
            ],
            warn: false,
          ),
          const SizedBox(height: 16),
          AppPrimaryActionButton(
            label: l.displayDaysDone,
            icon: AppIcons.check,
            onPressed: () => Navigator.of(context).pop(
              DisplayDaysChoice(
                days: widget.rule.displayDays,
                startsAt: _start,
              ),
            ),
          ),
        ],
      );
    }

    if (_packs.isEmpty) {
      return _Padded(
        children: [
          _Note(l.extendUnavailable),
          const SizedBox(height: 16),
          AppSecondaryActionButton(
            label: l.postingLater,
            onPressed: () => Navigator.of(context).pop(),
          ),
        ],
      );
    }

    return _Padded(
      children: [
        if (_activeEnd != null) ...[
          _Note(l.extendCurrentEnd(date.format(_activeEnd!))),
          const SizedBox(height: 10),
        ],
        Wrap(
          spacing: 8,
          runSpacing: 8,
          children: [
            for (final pack in _packs)
              _DayChip(
                label: l.displayDaysPlus(pack.days),
                selected: _days == pack.days,
                onTap: () => setState(() => _days = pack.days),
              ),
          ],
        ),
        const SizedBox(height: 14),
        _PriceBox(
          headline: l.displayDaysExtraPrice(_days, credits),
          lines: [
            l.extendNewEnd(date.format(_endDate)),
            if (widget.pricing.extendDiscountPercent > 0)
              l.displayDaysPlanDiscount(widget.pricing.extendDiscountPercent),
            missing > 0
                ? '${l.postingPayBalance(widget.walletAvailable)} · '
                      '${l.postingPayMissing(missing)}'
                : l.postingPayBalance(widget.walletAvailable),
          ],
          warn: missing > 0,
        ),
        const SizedBox(height: 6),
        Text(
          l.extendChargeNote,
          style: const TextStyle(fontSize: 12, color: AppColors.textSecondary),
        ),
        if (widget.footer != null) ...[
          const SizedBox(height: 12),
          widget.footer!,
        ],
        const SizedBox(height: 16),
        AppPrimaryActionButton(
          label: missing > 0 ? l.postingTopUp : l.accExtendPay(credits),
          icon: AppIcons.coin,
          onPressed: () =>
              Navigator.of(context).pop(DisplayDaysChoice(days: _days)),
        ),
      ],
    );
  }
}

class _Padded extends StatelessWidget {
  const _Padded({required this.children});
  final List<Widget> children;

  @override
  Widget build(BuildContext context) {
    return SingleChildScrollView(
      padding: const EdgeInsets.fromLTRB(20, 4, 20, 20),
      child: Column(
        mainAxisSize: MainAxisSize.min,
        crossAxisAlignment: CrossAxisAlignment.stretch,
        children: children,
      ),
    );
  }
}

class _Note extends StatelessWidget {
  const _Note(this.text);
  final String text;

  @override
  Widget build(BuildContext context) => Text(
    text,
    style: const TextStyle(
      fontSize: 14,
      height: 1.45,
      color: AppColors.textSecondary,
    ),
  );
}

class _DateTile extends StatelessWidget {
  const _DateTile({required this.label, required this.value, this.onTap});
  final String label;
  final String value;

  /// null = chỉ hiển thị (ngày kết thúc tính theo gói)
  final VoidCallback? onTap;

  @override
  Widget build(BuildContext context) {
    return Material(
      color: AppColors.surface,
      borderRadius: BorderRadius.circular(14),
      child: InkWell(
        borderRadius: BorderRadius.circular(14),
        onTap: onTap,
        child: Container(
          padding: const EdgeInsets.symmetric(horizontal: 12, vertical: 10),
          decoration: BoxDecoration(
            borderRadius: BorderRadius.circular(14),
            border: Border.all(color: AppColors.border),
          ),
          child: Row(
            children: [
              Expanded(
                child: Column(
                  crossAxisAlignment: CrossAxisAlignment.start,
                  children: [
                    Text(
                      label.trim().replaceAll(RegExp(r'[:\s]+$'), ''),
                      style: const TextStyle(
                        fontSize: 12,
                        color: AppColors.textSecondary,
                      ),
                    ),
                    const SizedBox(height: 2),
                    Text(
                      value,
                      maxLines: 1,
                      overflow: TextOverflow.ellipsis,
                      style: const TextStyle(
                        fontSize: 14,
                        fontWeight: FontWeight.w600,
                        color: AppColors.textPrimary,
                      ),
                    ),
                  ],
                ),
              ),
              if (onTap != null)
                const Icon(
                  AppIcons.calendar,
                  size: 18,
                  color: AppColors.primaryDark,
                ),
            ],
          ),
        ),
      ),
    );
  }
}

class _DayChip extends StatelessWidget {
  const _DayChip({
    required this.label,
    required this.selected,
    required this.onTap,
  });
  final String label;
  final bool selected;
  final VoidCallback onTap;

  @override
  Widget build(BuildContext context) {
    return Semantics(
      button: true,
      selected: selected,
      child: GestureDetector(
        behavior: HitTestBehavior.opaque,
        onTap: onTap,
        child: AnimatedContainer(
          duration: const Duration(milliseconds: 160),
          padding: const EdgeInsets.symmetric(horizontal: 12, vertical: 8),
          decoration: BoxDecoration(
            color: selected ? AppColors.primary : AppColors.surface,
            borderRadius: BorderRadius.circular(20),
            border: Border.all(
              color: selected ? AppColors.primary : AppColors.border,
            ),
          ),
          child: Text(
            label,
            style: TextStyle(
              fontSize: 13,
              fontWeight: selected ? FontWeight.w600 : FontWeight.w500,
              color: selected ? Colors.white : AppColors.textPrimary,
            ),
          ),
        ),
      ),
    );
  }
}

class _PriceBox extends StatelessWidget {
  const _PriceBox({
    required this.headline,
    required this.lines,
    required this.warn,
  });
  final String headline;
  final List<String> lines;
  final bool warn;

  @override
  Widget build(BuildContext context) {
    return Container(
      padding: const EdgeInsets.all(12),
      decoration: BoxDecoration(
        color: AppColors.cream,
        borderRadius: BorderRadius.circular(14),
        border: Border.all(color: AppColors.border),
      ),
      child: Column(
        crossAxisAlignment: CrossAxisAlignment.start,
        children: [
          Text(
            headline,
            style: const TextStyle(
              fontSize: 15,
              fontWeight: FontWeight.w700,
              color: AppColors.primaryDark,
            ),
          ),
          for (final (index, line) in lines.indexed) ...[
            const SizedBox(height: 4),
            Text(
              line,
              style: TextStyle(
                fontSize: 12.5,
                height: 1.4,
                color: warn && index == lines.length - 1
                    ? AppColors.error
                    : AppColors.textSecondary,
              ),
            ),
          ],
        ],
      ),
    );
  }
}
