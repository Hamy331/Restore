import 'package:flutter/material.dart';
import 'package:restore/core/constants/app_colors.dart';
import 'package:restore/core/constants/app_icons.dart';
import 'package:restore/l10n/app_localizations.dart';

/// Dấu "Người bán chuyên nghiệp" (Professional còn hạn): huy hiệu nét viền có
/// hình cửa hàng bên trong, đặt cạnh tên người bán; giữ / rê chuột để xem nghĩa.
///
/// [compact]: cỡ nhỏ trên thẻ tin. [labeled]: kèm chữ bên cạnh (trang gói
/// Professional, nơi dấu đứng một mình làm dòng trạng thái).
class ProfessionalBadge extends StatelessWidget {
  const ProfessionalBadge({
    super.key,
    this.compact = false,
    this.labeled = false,
    this.size,
  });

  final bool compact, labeled;

  /// Cỡ dấu tự chọn (VD hình lớn đầu trang gói Professional)
  final double? size;

  @override
  Widget build(BuildContext context) {
    final l = AppLocalizations.of(context)!;
    final mark = ProfessionalMark(size: size ?? (compact ? 16 : 20));
    if (!labeled) {
      return Tooltip(
        key: const ValueKey('professional-badge'),
        message: l.sellerProfessionalBadge,
        child: Semantics(label: l.sellerProfessionalBadge, child: mark),
      );
    }
    return Row(
      key: const ValueKey('professional-badge'),
      mainAxisSize: MainAxisSize.min,
      children: [
        mark,
        const SizedBox(width: 6),
        Flexible(
          child: Text(
            l.sellerProfessionalBadge,
            maxLines: 1,
            overflow: TextOverflow.ellipsis,
            style: const TextStyle(
              color: AppColors.actionPrimaryDark,
              fontSize: 13,
              fontWeight: FontWeight.w600,
            ),
          ),
        ),
      ],
    );
  }
}

/// Hình dấu Professional: huy hiệu răng cưa nét viền, cửa hàng ở giữa
class ProfessionalMark extends StatelessWidget {
  const ProfessionalMark({super.key, this.size = 20});
  final double size;

  @override
  Widget build(BuildContext context) => ExcludeSemantics(
    child: SizedBox.square(
      dimension: size,
      child: Stack(
        alignment: Alignment.center,
        children: [
          Icon(AppIcons.proBadge, size: size, color: AppColors.actionPrimary),
          Icon(
            AppIcons.store,
            size: size * 0.46,
            color: AppColors.actionPrimary,
          ),
        ],
      ),
    ),
  );
}

/// Dấu cạnh tên người bán: Professional và Đối tác đều mang dấu cửa hàng
/// (Đối tác cũng là Professional); chip Đối tác đặt riêng ở dòng dưới tên.
class SellerBadge extends StatelessWidget {
  const SellerBadge({
    super.key,
    required this.isProfessional,
    required this.isPartner,
  });

  final bool isProfessional;
  final bool isPartner;

  @override
  Widget build(BuildContext context) => isProfessional || isPartner
      ? const ProfessionalBadge()
      : const SizedBox.shrink();
}

/// Nhãn "Đối tác": người bán Professional có hồ sơ giấy phép kinh doanh đã duyệt.
///
/// Cao cố định 18, icon và chữ căn giữa theo chiều dọc (chữ bỏ khoảng dòng
/// thừa trên / dưới) để nhãn đều khi đứng riêng lẫn khi nằm trong dòng tiêu đề.
class ListingPartnerBadge extends StatelessWidget {
  const ListingPartnerBadge({super.key});

  static const height = 18.0;
  static const color = Color(0xFFE8590C);

  @override
  Widget build(BuildContext context) => Container(
    height: height,
    padding: const EdgeInsets.symmetric(horizontal: 6),
    decoration: BoxDecoration(
      color: color,
      borderRadius: BorderRadius.circular(5),
    ),
    child: Row(
      mainAxisSize: MainAxisSize.min,
      crossAxisAlignment: CrossAxisAlignment.center,
      children: [
        const Icon(AppIcons.shield, color: Colors.white, size: 12),
        const SizedBox(width: 3),
        Flexible(
          child: Text(
            AppLocalizations.of(context)!.sellerPartnerBadge,
            maxLines: 1,
            overflow: TextOverflow.ellipsis,
            textHeightBehavior: const TextHeightBehavior(
              applyHeightToFirstAscent: false,
              applyHeightToLastDescent: false,
            ),
            style: const TextStyle(
              color: Colors.white,
              fontSize: 11,
              height: 1,
              fontWeight: FontWeight.w600,
              letterSpacing: 0.1,
            ),
          ),
        ),
      ],
    ),
  );
}

/// Dấu Đối tác gọn (khiên cam đặc) cạnh tên người bán trên thẻ tin; chip
/// [ListingPartnerBadge] có chữ vẫn nằm trước tiêu đề tin
class PartnerMark extends StatelessWidget {
  const PartnerMark({super.key, this.size = 16});
  final double size;

  @override
  Widget build(BuildContext context) {
    final label = AppLocalizations.of(context)!.sellerPartnerBadge;
    return Tooltip(
      key: const ValueKey('partner-mark'),
      message: label,
      child: Semantics(
        label: label,
        child: Icon(
          AppIcons.partnerMark,
          size: size,
          color: ListingPartnerBadge.color,
        ),
      ),
    );
  }
}

class ListingCardTitle extends StatelessWidget {
  final String title;
  final bool isPartner;
  final TextStyle style;

  const ListingCardTitle({
    super.key,
    required this.title,
    required this.isPartner,
    required this.style,
  });

  @override
  Widget build(BuildContext context) => Text.rich(
    TextSpan(
      children: [
        if (isPartner)
          const WidgetSpan(
            alignment: PlaceholderAlignment.middle,
            child: Padding(
              padding: EdgeInsets.only(right: 4),
              child: ListingPartnerBadge(),
            ),
          ),
        TextSpan(text: title),
      ],
    ),
    style: style,
    maxLines: 2,
    overflow: TextOverflow.ellipsis,
  );
}
