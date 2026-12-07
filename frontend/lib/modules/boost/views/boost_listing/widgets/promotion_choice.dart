import 'package:flutter/material.dart';
import 'package:restore/core/constants/app_colors.dart';
import 'package:restore/core/constants/app_icons.dart';
import 'package:restore/shared/widgets/app_action_buttons.dart';

import '../../../models/listing_promotion.dart';

/// Một loại quảng bá trên trang: tiêu đề mục và câu giải thích, rồi thẻ chọn
/// (radio, hình minh hoạ vị trí tin, tên, mô tả, giá). Thẻ đang chọn hiện thêm
/// [options] (các mức thời gian). [onSelect] null: không chọn được (VD đẩy tin
/// đang chạy), thẻ mờ đi.
class PromotionChoice extends StatelessWidget {
  const PromotionChoice({
    super.key,
    required this.pickKey,
    required this.kind,
    required this.title,
    required this.lead,
    required this.name,
    required this.description,
    required this.price,
    required this.selected,
    required this.onSelect,
    this.badge,
    this.note,
    this.options,
  });

  /// Khoá của vùng bấm để chọn thẻ
  final Key pickKey;
  final PromotionKind kind;
  final String title;
  final String lead;
  final String name;
  final String description;
  final String price;
  final bool selected;
  final VoidCallback? onSelect;
  final Widget? badge;
  final Widget? note;
  final Widget? options;

  @override
  Widget build(BuildContext context) {
    final disabled = onSelect == null;
    return Padding(
      padding: const EdgeInsets.only(top: 22),
      child: Column(
        crossAxisAlignment: CrossAxisAlignment.stretch,
        children: [
          Text(
            title,
            style: const TextStyle(
              fontSize: 17,
              fontWeight: FontWeight.w700,
              color: AppColors.textPrimary,
            ),
          ),
          const SizedBox(height: 4),
          Text(
            lead,
            style: const TextStyle(
              fontSize: 13.5,
              height: 1.45,
              color: AppColors.textSecondary,
            ),
          ),
          const SizedBox(height: 12),
          Opacity(
            opacity: disabled ? 0.7 : 1,
            child: Container(
              decoration: BoxDecoration(
                color: AppColors.surface,
                borderRadius: BorderRadius.circular(12),
                border: Border.all(
                  color: selected ? AppColors.actionPrimary : AppColors.border,
                  width: selected ? 1.5 : 1,
                ),
              ),
              child: Column(
                crossAxisAlignment: CrossAxisAlignment.stretch,
                children: [
                  Semantics(
                    button: true,
                    selected: selected,
                    enabled: !disabled,
                    child: InkWell(
                      key: pickKey,
                      borderRadius: BorderRadius.circular(12),
                      onTap: onSelect,
                      child: Padding(
                        padding: const EdgeInsets.all(14),
                        child: Row(
                          crossAxisAlignment: CrossAxisAlignment.start,
                          children: [
                            Padding(
                              padding: const EdgeInsets.only(top: 22),
                              child: _Radio(selected: selected),
                            ),
                            const SizedBox(width: 12),
                            _PlacementArt(kind: kind),
                            const SizedBox(width: 12),
                            Expanded(child: _texts()),
                          ],
                        ),
                      ),
                    ),
                  ),
                  if (selected && options != null) ...[
                    const Padding(
                      padding: EdgeInsets.symmetric(horizontal: 14),
                      child: Divider(height: 1, color: AppColors.border),
                    ),
                    Padding(padding: const EdgeInsets.all(14), child: options),
                  ],
                ],
              ),
            ),
          ),
        ],
      ),
    );
  }

  Widget _texts() => Column(
    crossAxisAlignment: CrossAxisAlignment.start,
    children: [
      Text(
        name,
        style: const TextStyle(
          fontSize: 15,
          fontWeight: FontWeight.w700,
          color: AppColors.textPrimary,
        ),
      ),
      const SizedBox(height: 3),
      Text(
        description,
        style: const TextStyle(
          fontSize: 13,
          height: 1.4,
          color: AppColors.textSecondary,
        ),
      ),
      const SizedBox(height: 8),
      Wrap(
        spacing: 8,
        runSpacing: 4,
        crossAxisAlignment: WrapCrossAlignment.center,
        children: [
          Text(
            price,
            style: const TextStyle(
              fontSize: 13.5,
              fontWeight: FontWeight.w700,
              color: AppColors.actionPrimaryDark,
            ),
          ),
          ?badge,
        ],
      ),
      if (note != null) ...[const SizedBox(height: 6), note!],
    ],
  );
}

class _Radio extends StatelessWidget {
  const _Radio({required this.selected});
  final bool selected;

  @override
  Widget build(BuildContext context) => Container(
    width: 20,
    height: 20,
    alignment: Alignment.center,
    decoration: BoxDecoration(
      shape: BoxShape.circle,
      border: Border.all(
        color: selected ? AppColors.actionPrimary : AppColors.border,
        width: 2,
      ),
    ),
    child: selected
        ? Container(
            width: 10,
            height: 10,
            decoration: const BoxDecoration(
              shape: BoxShape.circle,
              color: AppColors.actionPrimary,
            ),
          )
        : null,
  );
}

/// Hình nhỏ cho biết tin nằm ở đâu: đẩy tin = dòng đầu danh sách,
/// Spotlight = khối lớn đầu trang
class _PlacementArt extends StatelessWidget {
  const _PlacementArt({required this.kind});
  final PromotionKind kind;

  static const _spot = AppColors.primary;
  static const _muted = Color(0xFFD9DCE1);
  static const _line = Color(0xFFE5E7EB);

  @override
  Widget build(BuildContext context) {
    final bump = kind == PromotionKind.bump;
    final accent = bump ? AppColors.actionPrimary : _spot;
    return ExcludeSemantics(
      child: SizedBox(
        width: 64,
        height: 64,
        child: Stack(
          clipBehavior: Clip.none,
          children: [
            Container(
              padding: const EdgeInsets.all(8),
              decoration: BoxDecoration(
                color: AppColors.fill,
                borderRadius: BorderRadius.circular(8),
              ),
              child: Column(
                crossAxisAlignment: CrossAxisAlignment.stretch,
                children: bump
                    ? [
                        _row(14, accent, highlighted: true),
                        const SizedBox(height: 4),
                        _row(12, _muted),
                        const SizedBox(height: 4),
                        _row(12, _muted),
                      ]
                    : [
                        _row(22, accent, highlighted: true, thumb: 14),
                        const SizedBox(height: 4),
                        Expanded(
                          child: Row(
                            children: [
                              Expanded(child: _block()),
                              const SizedBox(width: 4),
                              Expanded(child: _block()),
                            ],
                          ),
                        ),
                      ],
              ),
            ),
            Positioned(
              right: -5,
              top: -5,
              child: Container(
                width: 20,
                height: 20,
                decoration: BoxDecoration(
                  color: accent,
                  shape: BoxShape.circle,
                ),
                child: Icon(
                  bump ? AppIcons.arrowUp : AppIcons.hot,
                  size: 12,
                  color: Colors.white,
                ),
              ),
            ),
          ],
        ),
      ),
    );
  }

  Widget _block() => Container(
    decoration: BoxDecoration(
      color: AppColors.surface,
      borderRadius: BorderRadius.circular(3),
    ),
  );

  Widget _row(
    double height,
    Color color, {
    bool highlighted = false,
    double thumb = 8,
  }) => Container(
    height: height,
    padding: const EdgeInsets.symmetric(horizontal: 3),
    decoration: BoxDecoration(
      color: AppColors.surface,
      borderRadius: BorderRadius.circular(3),
      border: highlighted ? Border.all(color: color, width: 1.5) : null,
    ),
    child: Row(
      children: [
        Container(
          width: thumb,
          height: thumb,
          decoration: BoxDecoration(
            color: highlighted ? color.withValues(alpha: 0.45) : _muted,
            borderRadius: BorderRadius.circular(2),
          ),
        ),
        const SizedBox(width: 3),
        Expanded(
          child: Container(
            height: 3,
            decoration: BoxDecoration(
              color: highlighted ? color.withValues(alpha: 0.25) : _line,
              borderRadius: BorderRadius.circular(2),
            ),
          ),
        ),
      ],
    ),
  );
}

/// Thanh thanh toán dính đáy trang: tổng xu, số xu còn lại và một nút trả
class PromotionCheckoutBar extends StatelessWidget {
  const PromotionCheckoutBar({
    super.key,
    required this.totalLabel,
    required this.total,
    required this.button,
    this.balanceNote,
  });

  final String totalLabel;
  final String total;
  final String? balanceNote;
  final AppPrimaryActionButton button;

  @override
  Widget build(BuildContext context) => DecoratedBox(
    decoration: const BoxDecoration(
      color: AppColors.surface,
      border: Border(top: BorderSide(color: AppColors.border)),
    ),
    child: SafeArea(
      top: false,
      child: Padding(
        padding: const EdgeInsets.fromLTRB(16, 12, 16, 12),
        child: Row(
          children: [
            Expanded(
              child: Column(
                mainAxisSize: MainAxisSize.min,
                crossAxisAlignment: CrossAxisAlignment.start,
                children: [
                  Text(
                    totalLabel.toUpperCase(),
                    style: const TextStyle(
                      fontSize: 11,
                      fontWeight: FontWeight.w600,
                      letterSpacing: 0.4,
                      color: AppColors.textSecondary,
                    ),
                  ),
                  Text(
                    total,
                    key: const ValueKey('promo-total'),
                    style: const TextStyle(
                      fontSize: 19,
                      fontWeight: FontWeight.w700,
                      color: AppColors.textPrimary,
                    ),
                  ),
                  if (balanceNote case final note?)
                    Text(
                      note,
                      maxLines: 2,
                      overflow: TextOverflow.ellipsis,
                      style: const TextStyle(
                        fontSize: 12,
                        color: AppColors.textSecondary,
                      ),
                    ),
                ],
              ),
            ),
            const SizedBox(width: 12),
            Flexible(child: button),
          ],
        ),
      ),
    ),
  );
}
