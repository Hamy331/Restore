import 'package:flutter/material.dart';
import 'package:restore/core/constants/app_colors.dart';
import 'package:restore/core/constants/app_icons.dart';
import 'package:restore/l10n/app_localizations.dart';
import 'package:restore/modules/account/models/profile_models.dart';
import 'package:restore/modules/account/widgets/profile_header.dart';
import 'package:restore/modules/account/widgets/profile_plain_cover.dart';
import 'package:restore/shared/widgets/app_local_image.dart';
import 'package:restore/shared/widgets/listing/listing_partner_badge.dart';

const storefrontOrange = Color(0xffcd520d);

String storefrontName(ProfileData p) => [
  p.fullName,
  p.username,
].whereType<String>().firstWhere((s) => s.trim().isNotEmpty, orElse: () => '—');

/// Thời gian đã ở RoundStore: "2 năm", "5 tháng", "12 ngày"
String profileTenure(AppLocalizations l, DateTime joined, [DateTime? now]) {
  final at = now ?? DateTime.now();
  final start = joined.toLocal();
  final months =
      (at.year - start.year) * 12 +
      at.month -
      start.month -
      (at.day < start.day ? 1 : 0);
  if (months >= 12) return l.profYears(months ~/ 12);
  if (months >= 1) return l.profMonths(months);
  final days = at.difference(start).inDays;
  return l.profDays(days < 1 ? 1 : days);
}

/// Đầu trang hồ sơ (điện thoại): bìa tràn ngang, thẻ trắng đè lên bìa (avatar,
/// tên, dấu đã xác minh số điện thoại, nhãn Professional / Đối tác, đánh giá,
/// thời gian ở RoundStore, Theo dõi + Chia sẻ), dưới thẻ là dòng chính sách
/// bảo hành / đổi trả (Đối tác). Chỉ người bán Professional
/// đặt được ảnh bìa; còn lại là nền màu thương hiệu cố định.
class SellerProfileSummary extends StatelessWidget {
  const SellerProfileSummary({
    super.key,
    required this.profile,
    required this.following,
    required this.onFollow,
    required this.onReviews,
    this.onChat,
    this.onBack,
    this.onShare,
    this.onAbout,
    this.onBadges,
    this.onReport,
  });
  final ProfileData profile;
  final bool following;
  final VoidCallback? onFollow;

  /// Desktop: nút Nhắn tin nằm cạnh nút Gọi trong thẻ (không có thanh dưới)
  final VoidCallback? onChat;
  final VoidCallback onReviews;

  /// Nút quay lại nổi trên ảnh bìa (điện thoại, trang không có thanh tiêu đề)
  final VoidCallback? onBack;
  final VoidCallback? onShare, onAbout;

  /// Bấm nhãn hoặc dòng chính sách: mở sheet giải thích các nhãn người bán
  final VoidCallback? onBadges;

  /// Báo cáo người dùng (menu ⋮ trên desktop); null ở trang của chính mình
  final VoidCallback? onReport;

  static const coverHeight = 130.0;

  @override
  Widget build(BuildContext context) => _Summary(this);
}

class _Summary extends StatelessWidget {
  const _Summary(this.w);
  final SellerProfileSummary w;

  /// Phần thẻ đè lên ảnh bìa
  static const _overlap = 44.0;

  /// Rộng hơn mức này (desktop): bìa cao hơn, thẻ hồ sơ không
  /// kéo hết chiều ngang
  static const _roomyWidth = 720.0;

  /// Từ mức này mới đủ chỗ cho thẻ ngang (tên + số liệu + các nút trên một
  /// hàng); hẹp hơn thì thẻ dọc căn giữa, tránh ép khối tên
  static const _wideWidth = 1080.0;

  @override
  Widget build(BuildContext context) =>
      LayoutBuilder(builder: (context, box) => _build(context, box.maxWidth));

  Widget _build(BuildContext context, double width) {
    final roomy = width > _roomyWidth, wide = width >= _wideWidth;
    final p = w.profile, s = p.storefront, l = AppLocalizations.of(context)!;
    final name = storefrontName(p);
    final theme = Theme.of(context).textTheme;
    final topInset = w.onBack == null ? 0.0 : MediaQuery.paddingOf(context).top;
    final coverHeight =
        SellerProfileSummary.coverHeight +
        topInset +
        (wide ? 30 : (roomy ? 90 : 0));
    final policy = s.isPartner ? s.partnerPolicy : null;
    Widget limit(double max, Widget child) => roomy
        ? Align(
            alignment: Alignment.topCenter,
            child: ConstrainedBox(
              constraints: BoxConstraints(maxWidth: max),
              child: child,
            ),
          )
        : child;

    return Column(
      crossAxisAlignment: CrossAxisAlignment.stretch,
      children: [
        Stack(
          children: [
            Column(
              crossAxisAlignment: CrossAxisAlignment.stretch,
              children: [
                SizedBox(
                  height: coverHeight,
                  // Chỉ người bán Professional mới có ảnh bìa; còn lại là nền
                  // màu thương hiệu cố định có hoạ tiết
                  child: s.isProfessional && s.cover != null
                      ? AppLocalImage(
                          key: const ValueKey('profile-cover-image'),
                          path: s.cover!,
                        )
                      : const ProfilePlainCover(
                          key: ValueKey('profile-cover-plain'),
                        ),
                ),
              ],
            ),
            if (w.onBack != null)
              Positioned(
                top: topInset + 8,
                left: 12,
                child: _CircleButton(
                  key: const ValueKey('profile-back'),
                  icon: AppIcons.back,
                  tooltip: MaterialLocalizations.of(context).backButtonTooltip,
                  onPressed: w.onBack!,
                  elevated: true,
                ),
              ),
            Padding(
              padding: EdgeInsets.fromLTRB(
                wide ? 24 : 16,
                coverHeight - _overlap,
                wide ? 24 : 16,
                0,
              ),
              // Rộng: thẻ ngang trải hết bề rộng; hẹp hơn: thẻ dọc (căn giữa
              // khi màn rộng vừa)
              child: wide
                  ? _WideCard(w: w, name: name, theme: theme, l: l)
                  : limit(520, _Card(w: w, name: name, theme: theme, l: l)),
            ),
          ],
        ),
        if (policy != null)
          Padding(
            padding: EdgeInsets.fromLTRB(wide ? 24 : 8, 6, wide ? 24 : 8, 0),
            child: limit(
              wide ? 720 : 536,
              InkWell(
                key: const ValueKey('profile-partner-policy'),
                borderRadius: BorderRadius.circular(8),
                onTap: w.onBadges,
                child: Padding(
                  padding: const EdgeInsets.symmetric(
                    horizontal: 8,
                    vertical: 8,
                  ),
                  child: Row(
                    children: [
                      const Icon(
                        AppIcons.shield,
                        size: 20,
                        color: Color(0xFF2563EB),
                      ),
                      const SizedBox(width: 10),
                      Expanded(
                        child: Text(
                          l.partnerPolicyLine(
                            policy.warrantyMonths,
                            policy.returnDays,
                          ),
                          style: theme.bodyLarge?.copyWith(
                            fontWeight: FontWeight.w500,
                          ),
                        ),
                      ),
                      if (w.onBadges != null)
                        const Icon(
                          AppIcons.chevronRight,
                          size: 18,
                          color: AppColors.textSecondary,
                        ),
                    ],
                  ),
                ),
              ),
            ),
          ),
        const SizedBox(height: 10),
      ],
    );
  }
}

class _ProfileName extends StatelessWidget {
  const _ProfileName({
    required this.profile,
    required this.name,
    required this.onBadges,
    required this.style,
  });

  final ProfileData profile;
  final String name;
  final VoidCallback? onBadges;
  final TextStyle? style;

  @override
  Widget build(BuildContext context) {
    final seller = profile.storefront;
    return Wrap(
      spacing: 8,
      runSpacing: 4,
      crossAxisAlignment: WrapCrossAlignment.center,
      children: [
        Text.rich(
          TextSpan(
            children: [
              TextSpan(text: name),
              if (profile.phoneVerified)
                const WidgetSpan(
                  alignment: PlaceholderAlignment.middle,
                  child: Padding(
                    padding: EdgeInsets.only(left: 6),
                    child: Icon(
                      AppIcons.verified,
                      key: ValueKey('profile-verified'),
                      size: 20,
                      color: AppColors.success,
                    ),
                  ),
                ),
            ],
          ),
          maxLines: 2,
          overflow: TextOverflow.ellipsis,
          style: style,
        ),
        if (seller.isProfessional || seller.isPartner)
          GestureDetector(
            onTap: onBadges,
            child: SellerBadge(
              isProfessional: seller.isProfessional,
              isPartner: seller.isPartner,
            ),
          ),
      ],
    );
  }
}

class _Card extends StatelessWidget {
  const _Card({
    required this.w,
    required this.name,
    required this.theme,
    required this.l,
  });
  final SellerProfileSummary w;
  final String name;
  final TextTheme theme;
  final AppLocalizations l;

  @override
  Widget build(BuildContext context) {
    final p = w.profile;
    return DecoratedBox(
      decoration: BoxDecoration(
        color: Colors.white,
        borderRadius: BorderRadius.circular(16),
        boxShadow: const [
          BoxShadow(
            color: Color(0x14000000),
            blurRadius: 18,
            offset: Offset(0, 6),
          ),
        ],
      ),
      child: Padding(
        padding: const EdgeInsets.fromLTRB(16, 16, 8, 16),
        child: Column(
          crossAxisAlignment: CrossAxisAlignment.stretch,
          children: [
            InkWell(
              borderRadius: BorderRadius.circular(10),
              onTap: w.onAbout,
              child: Row(
                children: [
                  ProfileAvatar(
                    radius: 32,
                    url: p.avatarUrl,
                    initials: ProfileHeader.initials(name),
                  ),
                  const SizedBox(width: 12),
                  Expanded(
                    child: Column(
                      crossAxisAlignment: CrossAxisAlignment.start,
                      children: [
                        _ProfileName(
                          profile: p,
                          name: name,
                          onBadges: w.onBadges,
                          style: theme.titleMedium?.copyWith(
                            fontWeight: FontWeight.w600,
                            fontSize: 18,
                          ),
                        ),
                        const SizedBox(height: 6),
                        Wrap(
                          spacing: 6,
                          runSpacing: 4,
                          crossAxisAlignment: WrapCrossAlignment.center,
                          children: [
                            if (p.username.isNotEmpty)
                              Text(
                                '@${p.username}',
                                style: theme.bodyMedium?.copyWith(
                                  color: AppColors.textSecondary,
                                ),
                              ),
                          ],
                        ),
                      ],
                    ),
                  ),
                  if (w.onAbout != null)
                    const Padding(
                      padding: EdgeInsets.only(left: 4),
                      child: Icon(
                        AppIcons.chevronRight,
                        color: AppColors.textSecondary,
                      ),
                    ),
                ],
              ),
            ),
            const SizedBox(height: 14),
            Padding(
              padding: const EdgeInsets.only(right: 8),
              child: IntrinsicHeight(
                child: Row(
                  children: [
                    Expanded(
                      child: _RatingStat(w: w, theme: theme, l: l),
                    ),
                    if (p.joined != null) ...[
                      const VerticalDivider(width: 1, color: Color(0xffe6e6e6)),
                      Expanded(
                        child: _TenureStat(w: w, theme: theme, l: l),
                      ),
                    ],
                  ],
                ),
              ),
            ),
            if (w.onFollow != null || w.onShare != null) ...[
              const SizedBox(height: 14),
              Padding(
                padding: const EdgeInsets.only(right: 8),
                child: Row(
                  children: [
                    if (w.onFollow != null)
                      Expanded(
                        child: _FollowButton(w: w, l: l),
                      ),
                    if (w.onShare != null && w.onFollow != null) ...[
                      const SizedBox(width: 10),
                      _CircleButton(
                        key: const ValueKey('profile-share'),
                        icon: Icons.ios_share,
                        tooltip: l.profShare,
                        onPressed: w.onShare!,
                      ),
                      if (w.onReport != null) _MoreMenu(w: w, l: l),
                    ]
                    // Trang của mình (không có Theo dõi): nút Chia sẻ trải
                    // hết hàng thay cho nút tròn đứng lẻ
                    else if (w.onShare != null)
                      Expanded(
                        child: OutlinedButton.icon(
                          key: const ValueKey('profile-share'),
                          style: OutlinedButton.styleFrom(
                            minimumSize: const Size.fromHeight(44),
                            foregroundColor: Colors.black87,
                            shape: const StadiumBorder(),
                          ),
                          onPressed: w.onShare,
                          icon: const Icon(Icons.ios_share, size: 20),
                          label: Text(l.profShare),
                        ),
                      ),
                  ],
                ),
              ),
            ],
            _ContactButtons(w: w, l: l, rightPadding: 8),
          ],
        ),
      ),
    );
  }
}

/// Thẻ hồ sơ trên desktop (kiểu Carousell): một hàng ngang trải hết bề rộng,
/// bên trái logo / avatar và tên kèm nhãn, ở giữa đánh giá và thời gian ở
/// RoundStore, bên phải các nút Theo dõi, Nhắn tin, Gọi, Chia sẻ.
class _WideCard extends StatelessWidget {
  const _WideCard({
    required this.w,
    required this.name,
    required this.theme,
    required this.l,
  });
  final SellerProfileSummary w;
  final String name;
  final TextTheme theme;
  final AppLocalizations l;

  @override
  Widget build(BuildContext context) {
    final p = w.profile;
    Widget action(Widget child) =>
        Padding(padding: const EdgeInsets.only(left: 10), child: child);
    return DecoratedBox(
      decoration: BoxDecoration(
        color: Colors.white,
        borderRadius: BorderRadius.circular(16),
        boxShadow: const [
          BoxShadow(
            color: Color(0x14000000),
            blurRadius: 18,
            offset: Offset(0, 6),
          ),
        ],
      ),
      child: Padding(
        padding: const EdgeInsets.all(20),
        child: Row(
          children: [
            Expanded(
              child: InkWell(
                borderRadius: BorderRadius.circular(10),
                onTap: w.onAbout,
                child: Row(
                  mainAxisSize: MainAxisSize.min,
                  children: [
                    ProfileAvatar(
                      radius: 36,
                      url: p.avatarUrl,
                      initials: ProfileHeader.initials(name),
                    ),
                    const SizedBox(width: 16),
                    Flexible(
                      child: Column(
                        mainAxisSize: MainAxisSize.min,
                        crossAxisAlignment: CrossAxisAlignment.start,
                        children: [
                          _ProfileName(
                            profile: p,
                            name: name,
                            onBadges: w.onBadges,
                            style: theme.titleLarge?.copyWith(
                              fontWeight: FontWeight.w600,
                            ),
                          ),
                          const SizedBox(height: 6),
                          Wrap(
                            spacing: 6,
                            runSpacing: 4,
                            crossAxisAlignment: WrapCrossAlignment.center,
                            children: [
                              if (p.username.isNotEmpty)
                                Text(
                                  '@${p.username}',
                                  style: theme.bodyMedium?.copyWith(
                                    color: AppColors.textSecondary,
                                  ),
                                ),
                              if (w.onAbout != null)
                                const Icon(
                                  AppIcons.chevronRight,
                                  size: 18,
                                  color: AppColors.textSecondary,
                                ),
                            ],
                          ),
                        ],
                      ),
                    ),
                  ],
                ),
              ),
            ),
            // Tên bên trái; số liệu đi cùng nhóm với các nút bên phải (kiểu
            // Carousell), mỗi ô vừa chữ nên nhãn không bị xuống dòng
            const SizedBox(width: 24),
            IntrinsicHeight(
              child: Row(
                mainAxisSize: MainAxisSize.min,
                children: [
                  Padding(
                    padding: const EdgeInsets.only(right: 20),
                    child: _RatingStat(w: w, theme: theme, l: l),
                  ),
                  if (p.joined != null) ...[
                    const VerticalDivider(width: 1, color: Color(0xffe6e6e6)),
                    Padding(
                      padding: const EdgeInsets.only(left: 20),
                      child: _TenureStat(w: w, theme: theme, l: l),
                    ),
                  ],
                ],
              ),
            ),
            const SizedBox(width: 20),
            if (w.onFollow != null)
              action(
                SizedBox(
                  width: 150,
                  child: _FollowButton(w: w, l: l),
                ),
              ),
            if (w.onChat != null)
              action(
                OutlinedButton.icon(
                  style: OutlinedButton.styleFrom(
                    minimumSize: const Size(0, 44),
                    foregroundColor: Colors.black87,
                    shape: const StadiumBorder(),
                  ),
                  onPressed: w.onChat,
                  icon: const Icon(Icons.chat_bubble_outline, size: 18),
                  label: Text(l.productChat),
                ),
              ),
            if (w.onShare != null)
              action(
                _CircleButton(
                  key: const ValueKey('profile-share'),
                  icon: Icons.ios_share,
                  tooltip: l.profShare,
                  onPressed: w.onShare!,
                ),
              ),
            // Menu ⋮: báo cáo người dùng (không có ở trang của mình)
            if (w.onReport != null) _MoreMenu(w: w, l: l),
          ],
        ),
      ),
    );
  }
}

class _RatingStat extends StatelessWidget {
  const _RatingStat({required this.w, required this.theme, required this.l});
  final SellerProfileSummary w;
  final TextTheme theme;
  final AppLocalizations l;

  @override
  Widget build(BuildContext context) {
    final p = w.profile;
    return _HeaderStat(
      key: const ValueKey('profile-rating'),
      onTap: w.onReviews,
      value: Row(
        mainAxisSize: MainAxisSize.min,
        children: [
          Text(
            p.ratingCount > 0 ? p.ratingAverage.toStringAsFixed(1) : '—',
            style: theme.titleMedium?.copyWith(fontWeight: FontWeight.w600),
          ),
          const SizedBox(width: 4),
          const Icon(Icons.star_rounded, color: AppColors.primary, size: 22),
        ],
      ),
      label: p.ratingCount > 0
          ? l.reviewCount(p.ratingCount)
          : l.productSellerNoReviews,
    );
  }
}

class _TenureStat extends StatelessWidget {
  const _TenureStat({required this.w, required this.theme, required this.l});
  final SellerProfileSummary w;
  final TextTheme theme;
  final AppLocalizations l;

  @override
  Widget build(BuildContext context) => _HeaderStat(
    key: const ValueKey('profile-tenure'),
    onTap: w.onAbout,
    value: Text(
      profileTenure(l, w.profile.joined!),
      style: theme.titleMedium?.copyWith(fontWeight: FontWeight.w600),
    ),
    label: l.profOnRestore,
  );
}

class _FollowButton extends StatelessWidget {
  const _FollowButton({required this.w, required this.l});
  final SellerProfileSummary w;
  final AppLocalizations l;

  @override
  Widget build(BuildContext context) => OutlinedButton.icon(
    style: OutlinedButton.styleFrom(
      minimumSize: const Size.fromHeight(44),
      foregroundColor: Colors.black87,
      shape: const StadiumBorder(),
    ),
    onPressed: w.onFollow,
    icon: Icon(w.following ? Icons.check : Icons.add, size: 20),
    label: FittedBox(
      fit: BoxFit.scaleDown,
      child: Text(w.following ? l.feedUnfollow : l.feedFollow, maxLines: 1),
    ),
  );
}

/// Nút Nhắn tin / Gọi trong thẻ (desktop có cả hai; điện thoại dùng thanh
/// dưới đáy nên không truyền)
class _ContactButtons extends StatelessWidget {
  const _ContactButtons({
    required this.w,
    required this.l,
    this.rightPadding = 0,
  });
  final SellerProfileSummary w;
  final AppLocalizations l;
  final double rightPadding;

  @override
  Widget build(BuildContext context) {
    if (w.onChat == null) return const SizedBox.shrink();
    return Padding(
      padding: EdgeInsets.fromLTRB(0, 8, rightPadding, 0),
      child: Row(
        children: [
          if (w.onChat != null)
            Expanded(
              child: OutlinedButton.icon(
                style: OutlinedButton.styleFrom(
                  foregroundColor: Colors.black87,
                  shape: RoundedRectangleBorder(
                    borderRadius: BorderRadius.circular(6),
                  ),
                ),
                onPressed: w.onChat,
                icon: const Icon(Icons.chat_bubble_outline, size: 18),
                label: Text(l.productChat),
              ),
            ),
        ],
      ),
    );
  }
}

class _CircleButton extends StatelessWidget {
  const _CircleButton({
    super.key,
    required this.icon,
    required this.tooltip,
    required this.onPressed,
    this.elevated = false,
  });
  final IconData icon;
  final String tooltip;
  final VoidCallback onPressed;
  final bool elevated;

  @override
  Widget build(BuildContext context) => Material(
    color: Colors.white,
    shape: CircleBorder(
      side: elevated
          ? BorderSide.none
          : const BorderSide(color: Color(0xffd9d9d9)),
    ),
    elevation: elevated ? 2 : 0,
    child: IconButton(
      tooltip: tooltip,
      onPressed: onPressed,
      icon: Icon(icon, size: 20, color: Colors.black87),
    ),
  );
}

class _HeaderStat extends StatelessWidget {
  const _HeaderStat({
    super.key,
    required this.value,
    required this.label,
    this.onTap,
  });
  final Widget value;
  final String label;
  final VoidCallback? onTap;

  @override
  Widget build(BuildContext context) => InkWell(
    onTap: onTap,
    borderRadius: BorderRadius.circular(8),
    child: Padding(
      padding: const EdgeInsets.symmetric(vertical: 6),
      child: Column(
        mainAxisSize: MainAxisSize.min,
        children: [
          value,
          const SizedBox(height: 2),
          Text(
            label,
            maxLines: 1,
            softWrap: false,
            overflow: TextOverflow.ellipsis,
            textAlign: TextAlign.center,
            style: const TextStyle(color: AppColors.textSecondary),
          ),
        ],
      ),
    ),
  );
}

/// Nút ⋮ ở thẻ hồ sơ: báo cáo người dùng (không có ở trang của mình).
/// Dùng chung cho thẻ ngang (desktop) và thẻ dọc (điện thoại).
class _MoreMenu extends StatelessWidget {
  const _MoreMenu({required this.w, required this.l});
  final SellerProfileSummary w;
  final AppLocalizations l;

  @override
  Widget build(BuildContext context) => Padding(
    padding: const EdgeInsets.only(left: 4),
    child: PopupMenuButton<void>(
      key: const ValueKey('profile-more'),
      tooltip: MaterialLocalizations.of(context).showMenuTooltip,
      position: PopupMenuPosition.under,
      color: Colors.white,
      elevation: 6,
      shape: RoundedRectangleBorder(borderRadius: BorderRadius.circular(12)),
      icon: const Icon(AppIcons.more, color: Colors.black87),
      itemBuilder: (_) => [
        PopupMenuItem<void>(
          key: const ValueKey('profile-report'),
          onTap: w.onReport,
          child: Row(
            children: [
              const Icon(AppIcons.report, size: 18, color: Colors.black87),
              const SizedBox(width: 10),
              Text(l.reportUser),
            ],
          ),
        ),
      ],
    ),
  );
}
