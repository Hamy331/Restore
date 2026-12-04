import 'package:flutter/material.dart';
import 'package:restore/core/constants/app_colors.dart';

/// Bộ chọn hai mục với nền xanh trượt tới mục đang chọn.
class AppSlidingSegmentedControl<T> extends StatelessWidget {
  const AppSlidingSegmentedControl({
    super.key,
    required this.first,
    required this.second,
    required this.value,
    required this.onChanged,
  });

  final (T, String) first;
  final (T, String) second;
  final T value;
  final ValueChanged<T>? onChanged;

  @override
  Widget build(BuildContext context) {
    final onChanged = this.onChanged;
    final buttonStyle = TextButton.styleFrom(
      minimumSize: const Size(0, 42),
      padding: const EdgeInsets.symmetric(horizontal: 8, vertical: 10),
      shape: const StadiumBorder(),
      visualDensity: VisualDensity.standard,
      tapTargetSize: MaterialTapTargetSize.shrinkWrap,
      textStyle: const TextStyle(fontSize: 14, fontWeight: FontWeight.w500),
    );

    return Material(
      color: AppColors.fill,
      shape: const StadiumBorder(side: BorderSide(color: AppColors.border)),
      clipBehavior: Clip.antiAlias,
      child: Stack(
        children: [
          Positioned.fill(
            child: AnimatedAlign(
              alignment: value == second.$1
                  ? AlignmentDirectional.centerEnd
                  : AlignmentDirectional.centerStart,
              duration: MediaQuery.disableAnimationsOf(context)
                  ? Duration.zero
                  : const Duration(milliseconds: 180),
              curve: Curves.easeOutCubic,
              child: const FractionallySizedBox(
                widthFactor: 0.5,
                heightFactor: 1,
                child: DecoratedBox(
                  decoration: ShapeDecoration(
                    color: AppColors.actionPrimary,
                    shape: StadiumBorder(),
                  ),
                ),
              ),
            ),
          ),
          Material(
            type: MaterialType.transparency,
            child: Row(
              children: [
                for (final (option, label) in [first, second])
                  Expanded(
                    child: Semantics(
                      selected: value == option,
                      child: TextButton(
                        style: buttonStyle.copyWith(
                          foregroundColor: WidgetStatePropertyAll(
                            value == option
                                ? AppColors.onAction
                                : AppColors.textPrimary,
                          ),
                        ),
                        onPressed: onChanged == null
                            ? null
                            : () {
                                if (value != option) onChanged(option);
                              },
                        child: Text(label),
                      ),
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
