import 'package:flutter/material.dart';
import 'package:restore/data/models/partner_model.dart';
import 'package:restore/shared/widgets/app_local_image.dart';

/// Ảnh đại diện Đối tác bo góc, viền trắng. Chưa có ảnh thì vẽ chữ cái đầu
/// trên nền màu nhận diện (chọn ổn định theo id).
class PartnerAvatar extends StatelessWidget {
  final String id;
  final String name;
  final String? imageUrl;
  final double size;

  const PartnerAvatar.raw({
    super.key,
    required this.id,
    required this.name,
    this.imageUrl,
    this.size = 48,
  });

  PartnerAvatar({super.key, required PartnerModel partner, this.size = 48})
    : id = partner.id,
      name = partner.fullName,
      imageUrl = partner.avatarUrl;

  static const _palette = [
    Color(0xFF2563EB),
    Color(0xFF0F766E),
    Color(0xFF7C3AED),
    Color(0xFFDB2777),
    Color(0xFFEA580C),
    Color(0xFF0891B2),
    Color(0xFF4D7C0F),
  ];

  /// Màu nhận diện ổn định theo id người bán
  static Color accentFor(String id) {
    var hash = 0;
    for (final unit in id.codeUnits) {
      hash = (hash * 31 + unit) & 0x7fffffff;
    }
    return _palette[hash % _palette.length];
  }

  static Color accentOf(PartnerModel partner) => accentFor(partner.id);

  /// Tối đa 2 chữ cái đầu của tên, VD "Kodo Camera" → "KC"
  static String initialsOf(String name) {
    final words = name.trim().split(RegExp(r'\s+'));
    return words
        .where((word) => word.isNotEmpty)
        .take(2)
        .map((word) => word.characters.first.toUpperCase())
        .join();
  }

  @override
  Widget build(BuildContext context) {
    final accent = accentFor(id);
    final radius = BorderRadius.circular(size * 0.3);
    final url = imageUrl;

    return Container(
      width: size,
      height: size,
      padding: EdgeInsets.all(size > 44 ? 2.5 : 1.5),
      decoration: BoxDecoration(
        color: Colors.white,
        borderRadius: radius,
        boxShadow: [
          BoxShadow(
            color: accent.withValues(alpha: 0.22),
            blurRadius: 12,
            spreadRadius: -4,
            offset: const Offset(0, 4),
          ),
        ],
      ),
      child: ClipRRect(
        borderRadius: BorderRadius.circular(size * 0.26),
        child: url != null && url.isNotEmpty
            ? AppLocalImage(path: url, cacheWidth: (size * 3).round())
            : DecoratedBox(
                decoration: BoxDecoration(
                  gradient: LinearGradient(
                    begin: Alignment.topLeft,
                    end: Alignment.bottomRight,
                    colors: [Color.lerp(accent, Colors.white, 0.18)!, accent],
                  ),
                ),
                child: Center(
                  child: Text(
                    initialsOf(name),
                    style: TextStyle(
                      fontSize: size * 0.34,
                      fontWeight: FontWeight.w600,
                      letterSpacing: -0.3,
                      color: Colors.white,
                    ),
                  ),
                ),
              ),
      ),
    );
  }
}
