import 'package:flutter/material.dart';
import 'package:flutter_bloc/flutter_bloc.dart';
import 'package:intl/intl.dart';
import 'package:restore/core/constants/app_colors.dart';
import 'package:restore/core/constants/app_icons.dart';
import 'package:restore/l10n/app_localizations.dart';
import 'package:restore/shared/widgets/app_choice_chips.dart';
import 'package:restore/shared/widgets/loading/app_loading_indicator.dart';

import '../../../bloc/poster_editor_cubit.dart';

/// Gói thuê (3 / 7 / 14 ngày, giá xu), ngày bắt đầu (ngay khi duyệt hoặc hẹn
/// ngày, tối đa 14 ngày tới), ngày kết thúc và còn chỗ trang chủ hay không.
/// Poster đang chờ duyệt đã giữ chỗ và trả xu nên chỉ xem, không đổi lịch.
class PosterScheduleField extends StatelessWidget {
  const PosterScheduleField({super.key});

  Future<void> _pickDate(BuildContext context) async {
    final cubit = context.read<PosterEditorCubit>();
    final now = DateTime.now();
    final today = DateTime(now.year, now.month, now.day);
    final current = cubit.state.startsAt;
    final picked = await showDatePicker(
      context: context,
      firstDate: today,
      lastDate: today.add(Duration(days: cubit.state.limits.maxLeadDays)),
      initialDate: current ?? today.add(const Duration(days: 1)),
    );
    if (picked == null) return;
    // hẹn ngày hôm nay = chạy ngay khi duyệt
    cubit.setStartsAt(picked.isAfter(today) ? picked : null);
  }

  @override
  Widget build(BuildContext context) {
    final l = AppLocalizations.of(context)!;
    final state = context.watch<PosterEditorCubit>().state;
    final cubit = context.read<PosterEditorCubit>();
    final start = state.startsAt;
    final format = DateFormat('dd/MM/yyyy');
    final now = DateTime.now();
    final label = TextStyle(fontSize: 13, color: AppColors.textSecondary);
    if (state.editing) {
      return Text(
        l.spScheduleLocked(
          format.format(start ?? now),
          format.format(state.endsAt(now)),
          state.days,
        ),
        key: const ValueKey('poster-schedule-locked'),
        style: label,
      );
    }
    final availability = state.availability;
    final next = availability?.nextStartsAt;
    return Column(
      crossAxisAlignment: CrossAxisAlignment.stretch,
      children: [
        Text(l.spPackage, style: label),
        const SizedBox(height: 8),
        AppChoiceChips<int>(
          key: const ValueKey('poster-package'),
          alignment: WrapAlignment.start,
          items: [
            for (final package in state.packages)
              AppChoiceItem(
                package.days,
                l.spPackagePrice(package.days, package.price),
              ),
          ],
          selected: state.days,
          onSelected: cubit.setDays,
        ),
        const SizedBox(height: 18),
        Text(l.spStart, style: label),
        const SizedBox(height: 8),
        AppChoiceChips<bool>(
          key: const ValueKey('poster-start'),
          alignment: WrapAlignment.start,
          items: [
            AppChoiceItem(false, l.spStartNow),
            AppChoiceItem(
              true,
              start == null ? l.spStartOn : format.format(start),
            ),
          ],
          selected: start != null,
          onSelected: (scheduled) =>
              scheduled ? _pickDate(context) : cubit.setStartsAt(null),
        ),
        const SizedBox(height: 12),
        Row(
          children: [
            const Icon(
              AppIcons.calendar,
              size: 15,
              color: AppColors.textSecondary,
            ),
            const SizedBox(width: 6),
            Expanded(
              child: Text(
                l.spEndsOn(format.format(state.endsAt(now))),
                style: label,
              ),
            ),
          ],
        ),
        const SizedBox(height: 12),
        if (state.afterProfessional(now))
          _Status(
            key: const ValueKey('poster-after-professional'),
            text: l.spErrAfterProfessional(format.format(state.paidUntil!)),
            color: AppColors.error,
            background: AppColors.errorBg,
          )
        else if (state.checking)
          const Align(
            alignment: Alignment.centerLeft,
            child: AppLoadingIndicator(dotSize: 5),
          )
        else if (availability != null && availability.available)
          _Status(
            key: const ValueKey('poster-slot-free'),
            text: l.spSlotFree,
            color: AppColors.success,
            background: AppColors.successBg,
          )
        else if (availability != null)
          _Status(
            key: const ValueKey('poster-slot-full'),
            text: next == null
                ? l.spErrSlotFull
                : l.spSlotFullNext(format.format(next)),
            color: AppColors.error,
            background: AppColors.errorBg,
            action: next == null
                ? null
                : TextButton(
                    key: const ValueKey('poster-pick-next'),
                    onPressed: () => cubit.setStartsAt(next),
                    child: Text(l.spPickNext),
                  ),
          ),
      ],
    );
  }
}

class _Status extends StatelessWidget {
  const _Status({
    super.key,
    required this.text,
    required this.color,
    required this.background,
    this.action,
  });

  final String text;
  final Color color;
  final Color background;
  final Widget? action;

  @override
  Widget build(BuildContext context) => Container(
    padding: const EdgeInsets.all(12),
    decoration: BoxDecoration(
      color: background,
      borderRadius: BorderRadius.circular(12),
    ),
    child: Column(
      crossAxisAlignment: CrossAxisAlignment.start,
      children: [
        Text(text, style: TextStyle(fontSize: 13, height: 1.4, color: color)),
        if (action != null) action!,
      ],
    ),
  );
}
