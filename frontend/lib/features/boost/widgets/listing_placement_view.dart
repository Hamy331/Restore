import 'package:flutter/material.dart';
import 'package:restore/core/constants/app_colors.dart';
import 'package:restore/core/constants/app_icons.dart';
import 'package:restore/l10n/app_localizations.dart';

import '../models/listing_promotion.dart' show ListingPlacement;

/// Tin đang ở trang mấy của danh mục: bong bóng "Trang 4" chỉ lên thanh màu
/// từ trang đầu (xanh) tới trang cuối (đỏ), một câu tóm tắt và, khi có
/// [onBoost] và tin chưa ở trang đầu, lời gợi ý đẩy tin.
class ListingPlacementView extends StatelessWidget {
  const ListingPlacementView({
    super.key,
    required this.placement,
    this.onBoost,
  });

  final ListingPlacement placement;
  final VoidCallback? onBoost;

  static const _bar = [Color(0xFF22C55E), Color(0xFFF5B83D), Color(0xFFEF4444)];

  /// Vị trí trên thanh, 0 = trang đầu, 1 = trang cuối
  double get _fraction => placement.pages <= 1
      ? 0
      : ((placement.page - 1) / (placement.pages - 1)).clamp(0.0, 1.0);

  Color get _tone => _fraction < 0.34
      ? AppColors.success
      : _fraction < 0.67
      ? AppColors.warning
      : AppColors.error;

  @override
  Widget build(BuildContext context) {
    final l = AppLocalizations.of(context)!;
    final tone = _tone;
    return Column(
      key: const ValueKey('listing-placement'),
      crossAxisAlignment: CrossAxisAlignment.stretch,
      children: [
        LayoutBuilder(
          builder: (context, constraints) {
            const bubbleWidth = 84.0;
            final width = constraints.maxWidth;
            final x = _fraction * width;
            final left = (x - bubbleWidth / 2).clamp(0.0, width - bubbleWidth);
            final pointer = (x - left).clamp(12.0, bubbleWidth - 12);
            return SizedBox(
              height: 62,
              child: Stack(
                clipBehavior: Clip.none,
                children: [
                  Positioned(
                    left: left,
                    top: 0,
                    width: bubbleWidth,
                    child: _Bubble(
                      label: l.promoPlaceBubble(placement.page),
                      color: tone,
                      pointerX: pointer,
                    ),
                  ),
                  Positioned(
                    left: 0,
                    right: 0,
                    bottom: 4,
                    child: Container(
                      height: 8,
                      decoration: BoxDecoration(
                        borderRadius: BorderRadius.circular(4),
                        gradient: const LinearGradient(colors: _bar),
                      ),
                    ),
                  ),
                  Positioned(
                    left: (x - 8).clamp(0.0, width - 16),
                    bottom: 0,
                    child: Container(
                      width: 16,
                      height: 16,
                      decoration: BoxDecoration(
                        color: Colors.white,
                        shape: BoxShape.circle,
                        border: Border.all(color: tone, width: 3),
                      ),
                    ),
                  ),
                ],
              ),
            );
          },
        ),
        const SizedBox(height: 6),
        Row(
          children: [
            _Legend(color: _bar.first, label: l.promoPlaceFirst),
            const Spacer(),
            _Legend(color: _bar.last, label: l.promoPlaceLast, trailing: true),
          ],
        ),
        const SizedBox(height: 10),
        Text(
          l.promoPlaceSentence(
            placement.page,
            placement.pages,
            placement.categoryName,
          ),
          style: const TextStyle(
            fontSize: 14,
            height: 1.4,
            color: AppColors.textPrimary,
          ),
        ),
        if (onBoost != null && placement.page > 1) ...[
          const SizedBox(height: 12),
          Container(
            padding: const EdgeInsets.fromLTRB(12, 8, 8, 8),
            decoration: BoxDecoration(
              color: AppColors.fill,
              borderRadius: BorderRadius.circular(12),
            ),
            child: Row(
              children: [
                Expanded(
                  child: Text(
                    l.promoPlaceHint,
                    style: const TextStyle(
                      fontSize: 13.5,
                      height: 1.35,
                      color: AppColors.textSecondary,
                    ),
                  ),
                ),
                const SizedBox(width: 8),
                OutlinedButton.icon(
                  key: const ValueKey('placement-boost'),
                  onPressed: onBoost,
                  icon: const Icon(AppIcons.boost, size: 16),
                  label: Text(l.accBoost),
                  style: OutlinedButton.styleFrom(
                    foregroundColor: AppColors.actionPrimary,
                    backgroundColor: AppColors.surface,
                    side: const BorderSide(color: AppColors.actionPrimary),
                    textStyle: const TextStyle(
                      fontSize: 14,
                      fontWeight: FontWeight.w500,
                    ),
                    padding: const EdgeInsets.symmetric(horizontal: 14),
                    minimumSize: const Size(0, 38),
                  ),
                ),
              ],
            ),
          ),
        ],
      ],
    );
  }
}

/// Ô "Trang 4" có mũi nhọn chỉ xuống thanh tại [pointerX]
class _Bubble extends StatelessWidget {
  const _Bubble({
    required this.label,
    required this.color,
    required this.pointerX,
  });

  final String label;
  final Color color;
  final double pointerX;

  @override
  Widget build(BuildContext context) => CustomPaint(
    painter: _BubblePainter(pointerX: pointerX),
    child: SizedBox(
      height: 34,
      child: Center(
        child: Text(
          label,
          maxLines: 1,
          style: TextStyle(
            fontSize: 15,
            fontWeight: FontWeight.w600,
            color: color,
          ),
        ),
      ),
    ),
  );
}

class _BubblePainter extends CustomPainter {
  const _BubblePainter({required this.pointerX});
  final double pointerX;

  @override
  void paint(Canvas canvas, Size size) {
    const tip = 7.0;
    final box = RRect.fromRectAndRadius(
      Offset.zero & size,
      const Radius.circular(10),
    );
    final path = Path()
      ..addRRect(box)
      ..moveTo(pointerX - tip, size.height)
      ..lineTo(pointerX, size.height + tip)
      ..lineTo(pointerX + tip, size.height)
      ..close();
    canvas.drawShadow(path, Colors.black26, 2, false);
    canvas.drawPath(path, Paint()..color = Colors.white);
    canvas.drawPath(
      path,
      Paint()
        ..color = AppColors.border
        ..style = PaintingStyle.stroke,
    );
    // Che nét viền giữa ô và mũi nhọn
    canvas.drawLine(
      Offset(pointerX - tip + 1, size.height),
      Offset(pointerX + tip - 1, size.height),
      Paint()
        ..color = Colors.white
        ..strokeWidth = 1.5,
    );
  }

  @override
  bool shouldRepaint(_BubblePainter old) => old.pointerX != pointerX;
}

class _Legend extends StatelessWidget {
  const _Legend({
    required this.color,
    required this.label,
    this.trailing = false,
  });

  final Color color;
  final String label;
  final bool trailing;

  @override
  Widget build(BuildContext context) {
    final dot = Container(
      width: 8,
      height: 8,
      decoration: BoxDecoration(color: color, shape: BoxShape.circle),
    );
    final text = Text(
      label,
      style: const TextStyle(fontSize: 12, color: AppColors.textSecondary),
    );
    return Row(
      mainAxisSize: MainAxisSize.min,
      children: trailing
          ? [text, const SizedBox(width: 5), dot]
          : [dot, const SizedBox(width: 5), text],
    );
  }
}
