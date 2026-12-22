import 'package:flutter/material.dart';
import 'package:restore/core/constants/app_colors.dart';

/// Link chữ như trên trang web: gạch chân khi rê chuột, nền nhạt khi chọn bằng
/// bàn phím, không có nền nút.
class PolicyLink extends StatelessWidget {
  const PolicyLink({
    super.key,
    required this.onTap,
    required this.child,
    this.color = AppColors.actionPrimaryDark,
    this.fontSize = 16,
    this.fontWeight = FontWeight.w400,
    this.padding = const EdgeInsets.symmetric(vertical: 8),
  });

  final VoidCallback onTap;
  final Widget child;
  final Color color;
  final double fontSize;
  final FontWeight fontWeight;
  final EdgeInsets padding;

  @override
  Widget build(BuildContext context) => TextButton(
    onPressed: onTap,
    style: ButtonStyle(
      alignment: Alignment.centerLeft,
      minimumSize: const WidgetStatePropertyAll(Size.zero),
      padding: WidgetStatePropertyAll(padding),
      tapTargetSize: MaterialTapTargetSize.shrinkWrap,
      visualDensity: VisualDensity.standard,
      foregroundColor: WidgetStatePropertyAll(color),
      shape: WidgetStatePropertyAll(
        RoundedRectangleBorder(borderRadius: BorderRadius.circular(4)),
      ),
      overlayColor: WidgetStateProperty.resolveWith(
        (states) =>
            states.contains(WidgetState.focused) ||
                states.contains(WidgetState.pressed)
            ? AppColors.actionPrimary.withValues(alpha: .1)
            : Colors.transparent,
      ),
      textStyle: WidgetStateProperty.resolveWith(
        (states) => Theme.of(context).textTheme.bodyLarge!.copyWith(
          fontSize: fontSize,
          height: 1.4,
          letterSpacing: 0,
          fontWeight: fontWeight,
          decoration: states.contains(WidgetState.hovered)
              ? TextDecoration.underline
              : TextDecoration.none,
          decorationColor: color,
        ),
      ),
    ),
    child: child,
  );
}
