import 'package:flutter/material.dart';
import 'package:restore/core/constants/app_colors.dart';
import 'package:restore/core/constants/app_icons.dart';
import 'package:restore/l10n/app_localizations.dart';

/// Nhãn "Người bán chuyên nghiệp": người bán Professional còn hạn
class ProfessionalBadge extends StatelessWidget {
  const ProfessionalBadge({super.key, this.compact = false});

  /// Bản gọn trên thẻ tin: chỉ chữ "Pro"
  final bool compact;

  @override
  Widget build(BuildContext context) {
    final l = AppLocalizations.of(context)!;
    return Container(
      key: const ValueKey('professional-badge'),
      padding: EdgeInsets.symmetric(
        horizontal: compact ? 4 : 8,
        vertical: compact ? 1 : 3,
      ),
      decoration: BoxDecoration(
        color: AppColors.primarySoft,
        borderRadius: BorderRadius.circular(compact ? 4 : 999),
        border: Border.all(color: AppColors.primary.withValues(alpha: 0.35)),
      ),
      child: Row(
        mainAxisSize: MainAxisSize.min,
        children: [
          Icon(
            AppIcons.pro,
            size: compact ? 11 : 14,
            color: AppColors.primaryDark,
          ),
          const SizedBox(width: 3),
          Flexible(
            child: Text(
              compact ? 'Pro' : l.sellerProfessionalBadge,
              maxLines: 1,
              overflow: TextOverflow.ellipsis,
              style: TextStyle(
                color: AppColors.primaryDark,
                fontSize: compact ? 10 : 12,
                height: 1.2,
                fontWeight: FontWeight.w700,
              ),
            ),
          ),
        ],
      ),
    );
  }
}

/// Nhãn của người bán: Đối tác RoundStore thì hiện nhãn Đối tác, còn lại Professional
class SellerBadge extends StatelessWidget {
  const SellerBadge({
    super.key,
    required this.isProfessional,
    required this.isPartner,
  });

  final bool isProfessional;
  final bool isPartner;

  @override
  Widget build(BuildContext context) => isPartner
      ? const ListingPartnerBadge(key: ValueKey('partner-badge'))
      : isProfessional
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
