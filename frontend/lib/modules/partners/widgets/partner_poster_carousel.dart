import 'dart:async';

import 'package:flutter/material.dart';
import 'package:restore/core/constants/app_colors.dart';
import 'package:restore/core/constants/app_icons.dart';
import 'package:restore/shared/widgets/app_local_image.dart';

import 'package:restore/data/models/running_poster_model.dart';
import 'package:restore/l10n/app_localizations.dart';

import 'partner_avatar.dart';

/// Băng chuyền poster Đối tác: mỗi poster là ảnh Đối tác tự thiết kế (đã
/// được admin duyệt), cùng khung và tỉ lệ với banner trang chủ
/// ([aspectRatio], ảnh 1200 × 600), góc có nhãn "Tài trợ". Tự lướt sau vài
/// giây, có chấm chỉ trang.
class PartnerPosterCarousel extends StatefulWidget {
  final List<RunningPosterModel> posters;
  final ValueChanged<RunningPosterModel> onTap;

  /// Số banner thấy cùng lúc. Màn rộng (tablet / desktop) hiện 2 banner
  /// cạnh nhau để mỗi banner vẫn có cỡ như trên điện thoại
  final int columns;

  const PartnerPosterCarousel({
    super.key,
    required this.posters,
    required this.onTap,
    this.columns = 1,
  });

  /// Khoảng cách giữa hai banner cạnh nhau
  static const double _gap = 12;

  /// Số banner thấy cùng lúc theo bề ngang [width] của khu
  static int columnsFor(double width) => width >= 600 ? 2 : 1;

  /// Giống HomeBanner.aspectRatio để poster đặt được ở trang chủ
  static const double aspectRatio = 2;
  static const double _sidePadding = 16;

  /// Chiều cao cả khối (ảnh + chấm chỉ trang) theo bề ngang [width]
  static double heightFor(double width, int count) =>
      (width - _sidePadding * 2) / aspectRatio + (count > 1 ? 16 : 0);

  @override
  State<PartnerPosterCarousel> createState() => _PartnerPosterCarouselState();
}

class _PartnerPosterCarouselState extends State<PartnerPosterCarousel> {
  static const Duration _interval = Duration(seconds: 5);

  late PageController _controller = _newController();
  Timer? _timer;
  int _page = 0;

  PageController _newController() =>
      PageController(viewportFraction: 1 / widget.columns);

  /// Số trang cuộn được: mỗi trang đẩy thêm một banner, trang cuối vẫn đủ
  /// [PartnerPosterCarousel.columns] banner trong khung
  int get _pageCount =>
      (widget.posters.length - widget.columns + 1).clamp(1, 1 << 20);

  @override
  void didChangeDependencies() {
    super.didChangeDependencies();
    _restartTimer();
  }

  @override
  void didUpdateWidget(PartnerPosterCarousel oldWidget) {
    super.didUpdateWidget(oldWidget);
    if (oldWidget.columns != widget.columns) {
      // Đổi số cột (xoay máy, kéo giãn cửa sổ): dựng lại bộ điều khiển trang
      _controller.dispose();
      _controller = _newController();
      _page = 0;
    }
    if (_page >= _pageCount) _page = 0;
    if (oldWidget.posters.length != widget.posters.length ||
        oldWidget.columns != widget.columns) {
      _restartTimer();
    }
  }

  @override
  void dispose() {
    _timer?.cancel();
    _controller.dispose();
    super.dispose();
  }

  void _restartTimer() {
    _timer?.cancel();
    if (_pageCount < 2 || MediaQuery.disableAnimationsOf(context)) {
      return;
    }
    _timer = Timer.periodic(_interval, (_) {
      if (!_controller.hasClients) return;
      _controller.animateToPage(
        (_page + 1) % _pageCount,
        duration: const Duration(milliseconds: 520),
        curve: Curves.easeOutCubic,
      );
    });
  }

  @override
  Widget build(BuildContext context) {
    final posters = widget.posters;
    if (posters.isEmpty) return const SizedBox.shrink();

    final columns = widget.columns;
    final pages = _pageCount;
    // Mỗi banner chừa nửa khoảng cách mỗi bên; lề ngoài bù lại để mép
    // banner đầu và cuối vẫn thẳng với phần nội dung
    const halfGap = PartnerPosterCarousel._gap / 2;
    final outer =
        PartnerPosterCarousel._sidePadding - (columns > 1 ? halfGap : 0);
    final itemPadding = columns > 1
        ? halfGap
        : PartnerPosterCarousel._sidePadding;
    return LayoutBuilder(
      builder: (context, constraints) => Column(
        children: [
          SizedBox(
            height:
                ((constraints.maxWidth - (columns > 1 ? outer * 2 : 0)) /
                        columns -
                    itemPadding * 2) /
                PartnerPosterCarousel.aspectRatio,
            child: NotificationListener<ScrollNotification>(
              // Người dùng tự kéo thì dừng tự chuyển, thả ra chạy lại
              onNotification: (notification) {
                if (notification is ScrollStartNotification &&
                    notification.dragDetails != null) {
                  _timer?.cancel();
                } else if (notification is ScrollEndNotification) {
                  _restartTimer();
                }
                return false;
              },
              child: Padding(
                padding: EdgeInsets.symmetric(
                  horizontal: columns > 1 ? outer : 0,
                ),
                child: PageView.builder(
                  controller: _controller,
                  // Nhiều banner trong khung: banner đầu sát lề trái, cuộn
                  // tới cuối thì banner cuối sát lề phải, không chừa ô trống
                  padEnds: columns == 1,
                  clipBehavior: Clip.hardEdge,
                  itemCount: posters.length,
                  onPageChanged: (page) => setState(() => _page = page),
                  itemBuilder: (_, index) => Padding(
                    padding: EdgeInsets.symmetric(horizontal: itemPadding),
                    child: _BannerImage(
                      item: posters[index],
                      onTap: () => widget.onTap(posters[index]),
                    ),
                  ),
                ),
              ),
            ),
          ),
          if (pages > 1) ...[
            const SizedBox(height: 10),
            Row(
              mainAxisAlignment: MainAxisAlignment.center,
              children: [
                for (var index = 0; index < pages; index++)
                  AnimatedContainer(
                    duration: const Duration(milliseconds: 260),
                    curve: Curves.easeOutCubic,
                    margin: const EdgeInsets.symmetric(horizontal: 3),
                    width: index == _page ? 18 : 6,
                    height: 6,
                    decoration: BoxDecoration(
                      borderRadius: BorderRadius.circular(3),
                      color: index == _page
                          ? AppColors.primary
                          : AppColors.border,
                    ),
                  ),
              ],
            ),
          ],
        ],
      ),
    );
  }
}

/// Một poster: ảnh phủ kín khung bo góc kèm nhãn "Tài trợ", bấm để mở tin
/// hoặc trang cá nhân Đối tác. Ảnh lỗi thì hiện nền màu nhận diện.
class _BannerImage extends StatelessWidget {
  final RunningPosterModel item;
  final VoidCallback onTap;

  const _BannerImage({required this.item, required this.onTap});

  @override
  Widget build(BuildContext context) {
    final accent = PartnerAvatar.accentFor(item.partnerId);
    return Semantics(
      button: true,
      label: [
        item.partnerName,
        item.title,
      ].where((s) => s.isNotEmpty).join(': '),
      child: Material(
        color: Color.lerp(accent, Colors.white, 0.8),
        clipBehavior: Clip.antiAlias,
        shape: RoundedRectangleBorder(borderRadius: BorderRadius.circular(18)),
        child: InkWell(
          onTap: onTap,
          child: Stack(
            fit: StackFit.expand,
            children: [
              item.imageUrl.isEmpty
                  ? Center(child: Icon(AppIcons.image, color: accent, size: 32))
                  : AppLocalImage(path: item.imageUrl, cacheWidth: 1200),
              const Positioned(top: 8, right: 8, child: SponsoredTag()),
            ],
          ),
        ),
      ),
    );
  }
}

/// Nhãn "Tài trợ" ở góc poster Đối tác (trang chủ, mục Đối Tác RoundStore)
class SponsoredTag extends StatelessWidget {
  const SponsoredTag({super.key});

  @override
  Widget build(BuildContext context) {
    return Container(
      key: const ValueKey('sponsored-tag'),
      padding: const EdgeInsets.symmetric(horizontal: 7, vertical: 2),
      decoration: BoxDecoration(
        color: Colors.black.withValues(alpha: 0.45),
        borderRadius: BorderRadius.circular(999),
      ),
      child: Text(
        AppLocalizations.of(context)!.sponsoredLabel,
        style: const TextStyle(
          fontSize: 10.5,
          fontWeight: FontWeight.w600,
          color: Colors.white,
        ),
      ),
    );
  }
}
