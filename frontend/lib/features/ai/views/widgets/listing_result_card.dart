import 'package:flutter/material.dart';
import 'package:go_router/go_router.dart';

import '../../../../core/constants/app_colors.dart';
import '../../../../core/utils/formatters/currency_formatter.dart';
import '../../../../data/models/enums/listing_condition.dart';
import '../../../../l10n/app_localizations.dart';
import '../../../../shared/widgets/app_local_image.dart';
import '../../models/assistant_reply.dart';

/// Thẻ tin trong câu trả lời: ảnh bìa có số thứ tự (để nói "so sánh cái 1 và
/// cái 2"), tên, giá, tình trạng, khu vực và tối đa 3 thông số nổi bật.
/// Bấm vào thì mở trang chi tiết tin.
class ListingResultCard extends StatelessWidget {
  const ListingResultCard({
    super.key,
    required this.listing,
    required this.number,
  });
  final ListingCard listing;
  final int number;

  @override
  Widget build(BuildContext context) {
    return Padding(
      padding: const EdgeInsets.only(bottom: 10),
      child: Material(
        color: Colors.white,
        shape: RoundedRectangleBorder(
          borderRadius: BorderRadius.circular(14),
          side: const BorderSide(color: Color(0xFFEAEAEA)),
        ),
        clipBehavior: Clip.antiAlias,
        child: InkWell(
          onTap: () =>
              context.push('/listings/${Uri.encodeComponent(listing.id)}'),
          child: Padding(
            padding: const EdgeInsets.all(10),
            child: Row(
              crossAxisAlignment: CrossAxisAlignment.start,
              children: [
                _Thumbnail(image: listing.image, number: number),
                const SizedBox(width: 12),
                Expanded(child: _Details(listing: listing)),
              ],
            ),
          ),
        ),
      ),
    );
  }
}

/// Ảnh vuông 88px, góc trái trên có số thứ tự. Lịch sử chat cũ không có ảnh
/// thì hiện ô trống.
class _Thumbnail extends StatelessWidget {
  const _Thumbnail({required this.image, required this.number});
  final String? image;
  final int number;

  @override
  Widget build(BuildContext context) {
    final image = this.image;
    return ClipRRect(
      borderRadius: BorderRadius.circular(10),
      child: SizedBox.square(
        dimension: 88,
        child: Stack(
          fit: StackFit.expand,
          children: [
            ColoredBox(
              color: AppColors.cream,
              child: image == null || image.isEmpty
                  ? const Icon(
                      Icons.image_outlined,
                      color: AppColors.primaryDark,
                    )
                  : AppLocalImage(path: image, cacheWidth: 176),
            ),
            Positioned(
              left: 5,
              top: 5,
              child: Container(
                padding: const EdgeInsets.symmetric(horizontal: 7, vertical: 2),
                decoration: BoxDecoration(
                  color: Colors.black.withValues(alpha: 0.6),
                  borderRadius: BorderRadius.circular(10),
                ),
                child: Text(
                  '$number',
                  style: const TextStyle(
                    color: Colors.white,
                    fontSize: 12,
                    fontWeight: FontWeight.w700,
                  ),
                ),
              ),
            ),
          ],
        ),
      ),
    );
  }
}

/// Cột chữ bên phải ảnh: tên, giá · tình trạng, khu vực, thông số nổi bật
class _Details extends StatelessWidget {
  const _Details({required this.listing});
  final ListingCard listing;

  static const _secondary = TextStyle(
    fontSize: 12.5,
    color: AppColors.textSecondary,
  );

  @override
  Widget build(BuildContext context) {
    final l10n = AppLocalizations.of(context)!;
    final locale = Localizations.localeOf(context).toLanguageTag();
    final price = num.tryParse(listing.price);
    final condition = ListingCondition.fromApi(listing.condition);
    return Column(
      crossAxisAlignment: CrossAxisAlignment.start,
      children: [
        Text(
          listing.title,
          maxLines: 2,
          overflow: TextOverflow.ellipsis,
          style: const TextStyle(
            fontSize: 15,
            height: 1.3,
            fontWeight: FontWeight.w600,
            color: AppColors.textPrimary,
          ),
        ),
        const SizedBox(height: 4),
        Text.rich(
          TextSpan(
            children: [
              TextSpan(
                text: listing.isFree
                    ? l10n.priceFree
                    : price == null
                    ? listing.price
                    : CurrencyFormatter.formatVnd(price, locale: locale),
                style: const TextStyle(
                  fontSize: 16,
                  fontWeight: FontWeight.w600,
                  color: AppColors.error,
                ),
              ),
              if (condition != null)
                TextSpan(
                  text: '  ·  ${condition.label(l10n)}',
                  style: _secondary,
                ),
            ],
          ),
        ),
        if (listing.areaLabel.isNotEmpty) ...[
          const SizedBox(height: 3),
          Row(
            children: [
              const Icon(
                Icons.location_on_outlined,
                size: 14,
                color: AppColors.textSecondary,
              ),
              const SizedBox(width: 3),
              Expanded(
                child: Text(
                  listing.areaLabel,
                  maxLines: 1,
                  overflow: TextOverflow.ellipsis,
                  style: _secondary,
                ),
              ),
            ],
          ),
        ],
        if (listing.highlights.isNotEmpty) ...[
          const SizedBox(height: 6),
          Wrap(
            spacing: 6,
            runSpacing: 4,
            children: [
              for (final text in listing.highlights)
                Container(
                  padding: const EdgeInsets.symmetric(
                    horizontal: 7,
                    vertical: 2,
                  ),
                  decoration: BoxDecoration(
                    color: const Color(0xFFF3F4F6),
                    borderRadius: BorderRadius.circular(6),
                  ),
                  child: Text(
                    text,
                    style: const TextStyle(
                      fontSize: 12,
                      color: Color(0xFF4B5563),
                    ),
                  ),
                ),
            ],
          ),
        ],
      ],
    );
  }
}
