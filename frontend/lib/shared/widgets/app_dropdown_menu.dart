import 'dart:math' as math;

import 'package:flutter/material.dart';
import 'package:restore/core/constants/app_colors.dart';
import 'package:restore/core/constants/app_icons.dart';

import 'app_field_message.dart';
import 'app_option_sheet.dart';

/// Menu thả xuống ngay dưới nút vừa bấm ([anchor] là context của nút), dùng
/// cho các danh sách chọn ngắn như sắp xếp. Nút nằm nửa phải màn hình thì
/// menu canh mép phải nút, còn lại canh mép trái; thiếu chỗ phía dưới thì mở
/// lên trên. Danh sách dài thì cao tối đa [maxHeight] rồi cuộn, mở ra đã cuộn
/// tới mục đang chọn. Bấm ra ngoài để đóng, trả về null.
Future<T?> showAppDropdown<T>(
  BuildContext anchor, {
  required List<AppSheetOption<T>> options,
  T? selected,
  double minWidth = 200,
  double maxHeight = 296,
}) {
  // Mở trên navigator gần nhất (khung trang), toạ độ tính theo overlay của nó
  final navigator = Navigator.of(anchor);
  final overlay = navigator.overlay!.context.findRenderObject()! as RenderBox;
  final box = anchor.findRenderObject()! as RenderBox;
  final rect = box.localToGlobal(Offset.zero, ancestor: overlay) & box.size;
  const itemHeight = 48.0, gap = 6.0, margin = 8.0;
  return showGeneralDialog<T>(
    context: anchor,
    useRootNavigator: false,
    barrierDismissible: true,
    barrierLabel: MaterialLocalizations.of(anchor).modalBarrierDismissLabel,
    barrierColor: Colors.transparent,
    transitionDuration: const Duration(milliseconds: 140),
    pageBuilder: (context, _, _) {
      final size = MediaQuery.sizeOf(context);
      final width = math.min(
        math.max(minWidth, rect.width),
        size.width - margin * 2,
      );
      final height = math.min(options.length * itemHeight + 12, maxHeight);
      final below = size.height - rect.bottom - gap - margin;
      final openUp = below < height && rect.top > below;
      final alignRight = rect.center.dx > size.width / 2;
      final left = (alignRight ? rect.right - width : rect.left).clamp(
        margin,
        size.width - width - margin,
      );
      return Stack(
        children: [
          Positioned(
            left: left,
            width: width,
            top: openUp ? null : rect.bottom + gap,
            bottom: openUp ? size.height - rect.top + gap : null,
            child: Material(
              color: Colors.white,
              elevation: 8,
              shadowColor: Colors.black26,
              borderRadius: BorderRadius.circular(12),
              clipBehavior: Clip.antiAlias,
              child: ConstrainedBox(
                constraints: BoxConstraints(
                  maxHeight: math.min(
                    maxHeight,
                    math.max(
                      itemHeight * 3,
                      openUp ? rect.top - gap - margin : below,
                    ),
                  ),
                ),
                child: _DropdownList<T>(
                  options: options,
                  selected: selected,
                  itemHeight: itemHeight,
                ),
              ),
            ),
          ),
        ],
      );
    },
    transitionBuilder: (_, animation, _, child) =>
        FadeTransition(opacity: animation, child: child),
  );
}

class _DropdownList<T> extends StatefulWidget {
  const _DropdownList({
    required this.options,
    required this.selected,
    required this.itemHeight,
  });
  final List<AppSheetOption<T>> options;
  final T? selected;
  final double itemHeight;

  @override
  State<_DropdownList<T>> createState() => _DropdownListState<T>();
}

class _DropdownListState<T> extends State<_DropdownList<T>> {
  late final ScrollController _scroll;

  @override
  void initState() {
    super.initState();
    // Mở ra đã thấy mục đang chọn (đứng thứ 3 từ trên xuống nếu đủ chỗ)
    final index = widget.options.indexWhere((o) => o.value == widget.selected);
    _scroll = ScrollController(
      initialScrollOffset: math.max(0, (index - 2) * widget.itemHeight),
    );
    WidgetsBinding.instance.addPostFrameCallback((_) {
      if (!_scroll.hasClients) return;
      final position = _scroll.position;
      if (position.pixels > position.maxScrollExtent) {
        _scroll.jumpTo(position.maxScrollExtent);
      }
    });
  }

  @override
  void dispose() {
    _scroll.dispose();
    super.dispose();
  }

  @override
  Widget build(BuildContext context) => ListView(
    controller: _scroll,
    shrinkWrap: true,
    padding: const EdgeInsets.symmetric(vertical: 6),
    children: [
      for (final option in widget.options)
        _DropdownItem(
          key: ValueKey('dropdown-${option.value}'),
          option: option,
          selected: option.value == widget.selected,
          height: widget.itemHeight,
        ),
    ],
  );
}

class _DropdownItem<T> extends StatelessWidget {
  const _DropdownItem({
    super.key,
    required this.option,
    required this.selected,
    required this.height,
  });
  final AppSheetOption<T> option;
  final bool selected;
  final double height;

  @override
  Widget build(BuildContext context) => InkWell(
    onTap: () => Navigator.of(context).pop(option.value),
    child: Container(
      height: height,
      color: selected ? const Color(0xFFF2F3F5) : null,
      padding: const EdgeInsets.symmetric(horizontal: 16),
      child: Row(
        children: [
          if (option.icon != null) ...[
            Icon(option.icon, size: 20, color: AppColors.textPrimary),
            const SizedBox(width: 12),
          ],
          Expanded(
            child: Text(
              option.label,
              maxLines: 1,
              overflow: TextOverflow.ellipsis,
              style: TextStyle(
                fontSize: 15,
                fontWeight: selected ? FontWeight.w500 : FontWeight.w400,
                color: AppColors.textPrimary,
              ),
            ),
          ),
          if (selected)
            const Icon(AppIcons.check, size: 18, color: AppColors.textPrimary),
        ],
      ),
    ),
  );
}

/// Ô chọn có khung như ô nhập (nhãn nổi, dòng gợi ý bên dưới); bấm vào thì
/// danh sách thả ngay dưới ô (dùng [showAppDropdown]), không phủ cả màn hình.
class AppDropdownField<T> extends StatelessWidget {
  const AppDropdownField({
    super.key,
    required this.label,
    required this.value,
    required this.options,
    required this.onChanged,
    this.helperText,
  });

  final String label;
  final T? value;
  final List<AppSheetOption<T>> options;

  /// null thì ô bị khoá
  final ValueChanged<T>? onChanged;
  final String? helperText;

  @override
  Widget build(BuildContext context) {
    final enabled = onChanged != null;
    final current = options.where((o) => o.value == value).firstOrNull;
    final field = Builder(
      builder: (anchor) => InkWell(
        borderRadius: BorderRadius.circular(8),
        onTap: enabled
            ? () async {
                final picked = await showAppDropdown<T>(
                  anchor,
                  options: options,
                  selected: value,
                );
                if (picked != null && picked != value) onChanged!(picked);
              }
            : null,
        child: InputDecorator(
          isEmpty: current == null,
          decoration: InputDecoration(
            labelText: label,
            enabled: enabled,
            suffixIcon: const Icon(
              AppIcons.chevronDown,
              color: AppColors.textSecondary,
            ),
          ),
          child: Text(
            current?.label ?? '',
            maxLines: 1,
            overflow: TextOverflow.ellipsis,
            style: TextStyle(
              fontSize: 15,
              color: enabled ? AppColors.textPrimary : AppColors.textSecondary,
            ),
          ),
        ),
      ),
    );
    if (helperText == null) return field;
    return Column(
      crossAxisAlignment: CrossAxisAlignment.stretch,
      children: [
        field,
        Padding(
          padding: const EdgeInsets.only(left: 14),
          child: AppFieldMessage(helperText: helperText),
        ),
      ],
    );
  }
}
