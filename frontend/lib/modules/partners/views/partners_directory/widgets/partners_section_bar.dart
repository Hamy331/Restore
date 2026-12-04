import 'package:flutter/material.dart';
import 'package:restore/core/constants/app_colors.dart';
import 'package:restore/l10n/app_localizations.dart';
import 'package:restore/shared/widgets/filter/app_filter_bar.dart';
import 'package:restore/shared/widgets/glass/app_pinned_header_surface.dart';

/// Các khu của trang Đối Tác RoundStore, theo thứ tự từ trên xuống
enum PartnersSection {
  famous,
  newReleases,
  newPartners,
  showcases,
  allProducts;

  String label(AppLocalizations l10n) => switch (this) {
    famous => l10n.partnersNavFamous,
    newReleases => l10n.partnersNavNewReleases,
    newPartners => l10n.partnersNavNew,
    showcases => l10n.partnersNavShowcases,
    allProducts => l10n.partnersNavAll,
  };
}

/// Thanh mục ngay dưới banner: bấm một mục để cuộn nhanh tới khu đó, mục
/// đang xem được tô đậm. Cuộn qua thì ghim dưới tiêu đề trang; chưa ghim nền
/// trắng liền phần nội dung, đã ghim thành kính mờ ([AppPinnedHeaderSurface]).
class PartnersSectionBarDelegate extends SliverPersistentHeaderDelegate {
  final List<PartnersSection> sections;

  /// Khu đang xem, null khi đang ở phần banner phía trên
  final PartnersSection? active;
  final ValueChanged<PartnersSection> onTap;

  PartnersSectionBarDelegate({
    required this.sections,
    required this.active,
    required this.onTap,
  });

  static const double _verticalPadding = 10;
  static const double height = _verticalPadding * 2 + AppFilterChip.height;

  @override
  double get minExtent => height;

  @override
  double get maxExtent => height;

  @override
  Widget build(
    BuildContext context,
    double shrinkOffset,
    bool overlapsContent,
  ) {
    final content = Padding(
      padding: const EdgeInsets.symmetric(vertical: _verticalPadding),
      child: _SectionChips(sections: sections, active: active, onTap: onTap),
    );
    return overlapsContent || shrinkOffset > 0
        ? AppPinnedHeaderSurface(pinned: true, child: content)
        : ColoredBox(color: AppColors.surface, child: content);
  }

  @override
  bool shouldRebuild(PartnersSectionBarDelegate oldDelegate) =>
      oldDelegate.active != active || oldDelegate.sections != sections;
}

/// Hàng chip các khu; mục đang xem đổi thì tự cuộn ngang cho chip đó vào giữa
class _SectionChips extends StatefulWidget {
  final List<PartnersSection> sections;
  final PartnersSection? active;
  final ValueChanged<PartnersSection> onTap;

  const _SectionChips({
    required this.sections,
    required this.active,
    required this.onTap,
  });

  @override
  State<_SectionChips> createState() => _SectionChipsState();
}

class _SectionChipsState extends State<_SectionChips> {
  final _chipKeys = {
    for (final section in PartnersSection.values) section: GlobalKey(),
  };

  @override
  void didUpdateWidget(_SectionChips oldWidget) {
    super.didUpdateWidget(oldWidget);
    final active = widget.active;
    if (active == null || active == oldWidget.active) return;
    WidgetsBinding.instance.addPostFrameCallback((_) {
      final chip = _chipKeys[active]?.currentContext;
      final box = chip?.findRenderObject();
      if (chip == null || !chip.mounted || box == null) return;
      // Chỉ cuộn hàng chip; Scrollable.ensureVisible sẽ kéo cả trang dọc
      Scrollable.maybeOf(chip)?.position.ensureVisible(
        box,
        alignment: 0.5,
        duration: const Duration(milliseconds: 260),
        curve: Curves.easeOutCubic,
      );
    });
  }

  @override
  Widget build(BuildContext context) {
    final l10n = AppLocalizations.of(context)!;
    return AppFilterBar(
      children: [
        for (final section in widget.sections)
          AppFilterChip(
            key: _chipKeys[section],
            label: section.label(l10n),
            selected: section == widget.active,
            onTap: () => widget.onTap(section),
          ),
      ],
    );
  }
}
