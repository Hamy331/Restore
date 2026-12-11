import 'package:flutter/material.dart';
import 'package:restore/shared/widgets/loading/app_loading_indicator.dart';
import 'package:flutter_bloc/flutter_bloc.dart';
import 'package:go_router/go_router.dart';
import 'package:intl/intl.dart';
import '../../../../../core/constants/app_colors.dart';
import '../../../../../core/constants/app_icons.dart';
import '../../../../../core/utils/formatters/currency_formatter.dart';
import '../../../../../l10n/app_localizations.dart';
import '../../../../../shared/widgets/app_local_image.dart';
import '../../../../feeds/widgets/feed_shared.dart';
import '../../../../listings/models/create_listing_step.dart';
import '../../../../listings/views/listing_drafts/listing_drafts_view.dart';
import '../../../bloc/account_listings/account_listings_cubit.dart';
import '../../../bloc/account_listings/account_listings_state.dart';
import '../../../models/account_listing.dart';
import '../../../../../data/models/listing_revision_model.dart';
import 'listing_lifecycle_actions.dart';
import '../../../widgets/profile_header.dart';

/// Các sliver của mục "Tin đăng": tab trạng thái, danh sách và tải thêm.
/// [columns] > 1 (tablet): tin đăng xếp thành lưới thay vì một cột kéo giãn.
/// [wide] (web desktop): mỗi tin một hàng gọn, nút thao tác nằm bên phải;
/// [page]/[pageSize] chỉ hiện một trang của danh sách (đánh số ở [AccountListingsPager]).
List<Widget> accountListingSlivers(
  AccountListingsState state, {
  int columns = 1,
  bool wide = false,
  int? page,
  int pageSize = accountListingsPageSize,
  Key? tabsKey,
}) {
  final all = state.displayed;
  final shown = page == null
      ? all
      : all.skip((page - 1) * pageSize).take(pageSize).toList();
  // Trang chưa tải về (đang gọi trang tiếp từ máy chủ): hiện vòng chờ
  final waitingPage =
      page != null &&
      shown.isEmpty &&
      (state.loadingMore || (state.tabs[state.selected]?.hasMore ?? false));
  return [
    SliverToBoxAdapter(child: _ListingTabs(key: tabsKey)),
    const SliverToBoxAdapter(child: SizedBox(height: 10)),
    if (state.loading || waitingPage)
      const SliverToBoxAdapter(
        child: Padding(
          padding: EdgeInsets.symmetric(vertical: 40),
          child: Center(child: AppLoadingIndicator()),
        ),
      )
    else if (shown.isEmpty)
      SliverToBoxAdapter(child: _EmptyListings(status: state.selected))
    else if (columns > 1)
      SliverList.builder(
        itemCount: (shown.length / columns).ceil(),
        itemBuilder: (_, rowIndex) => Row(
          crossAxisAlignment: CrossAxisAlignment.start,
          children: [
            for (var c = 0; c < columns; c++) ...[
              if (c > 0) const SizedBox(width: 24),
              Expanded(
                child: rowIndex * columns + c < shown.length
                    ? _ListingRow(item: shown[rowIndex * columns + c])
                    : const SizedBox.shrink(),
              ),
            ],
          ],
        ),
      )
    else
      SliverList.builder(
        itemCount: shown.length,
        itemBuilder: (_, index) => _ListingRow(item: shown[index], wide: wide),
      ),
    if (state.loadingMore && page == null)
      const SliverToBoxAdapter(
        child: Padding(
          padding: EdgeInsets.all(16),
          child: Center(child: AppLoadingIndicator()),
        ),
      ),
  ];
}

/// Số tin mỗi trang khi danh sách chia trang (web desktop)
const accountListingsPageSize = 10;

/// Thanh số trang dưới danh sách tin: ‹ 1 2 3 … 9 ›. Trang hiện tại tô
/// màu; nhiều trang thì chỉ hiện trang đầu, cuối và hai trang quanh trang
/// đang xem.
class AccountListingsPager extends StatelessWidget {
  const AccountListingsPager({
    super.key,
    required this.page,
    required this.pageCount,
    required this.onPage,
  });

  final int page;
  final int pageCount;
  final ValueChanged<int> onPage;

  /// Các số trang cần hiện; null là dấu "…"
  List<int?> _slots() {
    if (pageCount <= 7) return [for (var i = 1; i <= pageCount; i++) i];
    final from = (page - 1).clamp(2, pageCount - 3);
    final to = (page + 1).clamp(4, pageCount - 1);
    return [
      1,
      if (from > 2) null,
      for (var i = from; i <= to; i++) i,
      if (to < pageCount - 1) null,
      pageCount,
    ];
  }

  @override
  Widget build(BuildContext context) {
    if (pageCount <= 1) return const SizedBox.shrink();
    final l = AppLocalizations.of(context)!;
    return Padding(
      padding: const EdgeInsets.only(top: 16),
      child: Row(
        key: const ValueKey('account-listings-pager'),
        mainAxisAlignment: MainAxisAlignment.center,
        children: [
          _PageButton(
            icon: AppIcons.chevronLeft,
            tooltip: l.accPagePrev,
            onTap: page > 1 ? () => onPage(page - 1) : null,
          ),
          for (final slot in _slots())
            slot == null
                ? const SizedBox(
                    width: 30,
                    child: Center(
                      child: Text(
                        '…',
                        style: TextStyle(color: AppColors.textSecondary),
                      ),
                    ),
                  )
                : _PageButton(
                    key: ValueKey('account-listings-page-$slot'),
                    label: '$slot',
                    selected: slot == page,
                    onTap: slot == page ? null : () => onPage(slot),
                  ),
          _PageButton(
            icon: AppIcons.chevronRight,
            tooltip: l.accPageNext,
            onTap: page < pageCount ? () => onPage(page + 1) : null,
          ),
        ],
      ),
    );
  }
}

class _PageButton extends StatelessWidget {
  const _PageButton({
    super.key,
    this.label,
    this.icon,
    this.tooltip,
    this.selected = false,
    this.onTap,
  });

  final String? label;
  final IconData? icon;
  final String? tooltip;
  final bool selected;
  final VoidCallback? onTap;

  @override
  Widget build(BuildContext context) {
    final enabled = onTap != null || selected;
    final color = selected
        ? AppColors.onAction
        : enabled
        ? AppColors.textPrimary
        : AppColors.textSecondary.withValues(alpha: 0.4);
    final button = Padding(
      padding: const EdgeInsets.symmetric(horizontal: 3),
      child: Material(
        color: selected ? AppColors.actionPrimary : AppColors.surface,
        shape: RoundedRectangleBorder(
          borderRadius: BorderRadius.circular(8),
          side: selected
              ? BorderSide.none
              : const BorderSide(color: AppColors.border),
        ),
        child: InkWell(
          borderRadius: BorderRadius.circular(8),
          onTap: onTap,
          child: SizedBox(
            width: 36,
            height: 36,
            child: Center(
              child: icon != null
                  ? Icon(icon, size: 18, color: color)
                  : Text(
                      label!,
                      style: TextStyle(
                        fontFamily: profileFontFamily,
                        fontSize: 13,
                        fontWeight: FontWeight.w700,
                        color: color,
                      ),
                    ),
            ),
          ),
        ),
      ),
    );
    return tooltip == null ? button : Tooltip(message: tooltip!, child: button);
  }
}

/// Hàng tab trạng thái tin: mỗi tab rộng theo nhãn; màn rộng thì phần thừa
/// chia đều giữa các tab, màn hẹp không đủ chỗ thì cuộn ngang (giữ cỡ chữ),
/// tab đang chọn tự cuộn vào tầm nhìn.
class _ListingTabs extends StatelessWidget {
  const _ListingTabs({super.key});

  @override
  Widget build(BuildContext context) {
    final l = AppLocalizations.of(context)!;
    return BlocBuilder<AccountListingsCubit, AccountListingsState>(
      builder: (context, state) => LayoutBuilder(
        builder: (context, constraints) => SingleChildScrollView(
          key: const ValueKey('account-listing-tabs'),
          scrollDirection: Axis.horizontal,
          child: ConstrainedBox(
            constraints: BoxConstraints(minWidth: constraints.maxWidth),
            // IntrinsicWidth cho Row bề ngang hữu hạn: tổng độ rộng các nhãn,
            // tối thiểu bằng bề ngang màn (khi đó dàn đều khoảng trống)
            child: IntrinsicWidth(
              child: Row(
                mainAxisAlignment: MainAxisAlignment.spaceAround,
                children: [
                  for (final status in AccountListingStatus.values)
                    _Tab(
                      status: status,
                      active: state.selected == status,
                      label: switch (status) {
                        AccountListingStatus.visible => l.accTabVisible,
                        AccountListingStatus.pending => l.accTabPending,
                        AccountListingStatus.hidden => l.accTabHidden,
                        AccountListingStatus.expired => l.accTabExpired,
                        AccountListingStatus.draft => l.accTabDraft,
                        AccountListingStatus.sold => l.accTabSold,
                      }(state.count(status)),
                    ),
                ],
              ),
            ),
          ),
        ),
      ),
    );
  }
}

class _Tab extends StatefulWidget {
  const _Tab({required this.status, required this.active, required this.label});
  final AccountListingStatus status;
  final bool active;
  final String label;

  @override
  State<_Tab> createState() => _TabState();
}

class _TabState extends State<_Tab> {
  @override
  void didUpdateWidget(_Tab old) {
    super.didUpdateWidget(old);
    // Chọn tab (kể cả từ nơi khác) thì cuộn tab đó vào giữa tầm nhìn
    if (widget.active && !old.active) {
      WidgetsBinding.instance.addPostFrameCallback((_) {
        if (!mounted) return;
        Scrollable.ensureVisible(
          context,
          alignment: 0.5,
          duration: const Duration(milliseconds: 200),
        );
      });
    }
  }

  @override
  Widget build(BuildContext context) => Semantics(
    selected: widget.active,
    child: InkWell(
      onTap: () => context.read<AccountListingsCubit>().select(widget.status),
      child: IntrinsicWidth(
        child: Column(
          crossAxisAlignment: CrossAxisAlignment.stretch,
          children: [
            Padding(
              padding: const EdgeInsets.symmetric(vertical: 13, horizontal: 12),
              child: Text(
                widget.label,
                maxLines: 1,
                softWrap: false,
                textAlign: TextAlign.center,
                style: TextStyle(
                  fontFamily: profileFontFamily,
                  fontSize: 12,
                  fontWeight: FontWeight.w700,
                  color: widget.active
                      ? AppColors.textPrimary
                      : AppColors.textSecondary,
                ),
              ),
            ),
            // Tab đang chọn: gạch xám mảnh, đổ bóng nhẹ
            Container(
              height: 2,
              margin: const EdgeInsets.symmetric(horizontal: 8),
              decoration: BoxDecoration(
                color: widget.active ? _tabLine : Colors.transparent,
                borderRadius: BorderRadius.circular(2),
                boxShadow: widget.active
                    ? const [
                        BoxShadow(
                          color: Color(0x29000000),
                          blurRadius: 4,
                          offset: Offset(0, 1),
                        ),
                      ]
                    : null,
              ),
            ),
          ],
        ),
      ),
    ),
  );
}

/// Gạch dưới tab trạng thái đang chọn
const _tabLine = Color(0xFFB0B4BA);

class _EmptyListings extends StatelessWidget {
  const _EmptyListings({required this.status});
  final AccountListingStatus status;

  @override
  Widget build(BuildContext context) {
    final l = AppLocalizations.of(context)!;
    return Padding(
      padding: const EdgeInsets.symmetric(vertical: 44),
      child: Column(
        children: [
          Text(
            switch (status) {
              AccountListingStatus.visible => l.accEmptyVisible,
              AccountListingStatus.pending => l.accEmptyPending,
              AccountListingStatus.hidden => l.accEmptyHidden,
              AccountListingStatus.expired => l.accEmptyExpired,
              AccountListingStatus.draft => l.accEmptyDraft,
              AccountListingStatus.sold => l.accEmptySold,
            },
            textAlign: TextAlign.center,
            style: const TextStyle(
              fontFamily: profileFontFamily,
              color: AppColors.textSecondary,
            ),
          ),
          if (status == AccountListingStatus.visible) ...[
            const SizedBox(height: 12),
            FilledButton(
              onPressed: () => context.push(CreateListingStep.category.path),
              child: Text(l.accPostListing),
            ),
          ],
        ],
      ),
    );
  }
}

class _ListingRow extends StatelessWidget {
  const _ListingRow({required this.item, this.wide = false});
  final AccountListing item;

  /// Web desktop: nút thao tác nằm bên phải thông tin tin, cùng một hàng
  final bool wide;

  @override
  Widget build(BuildContext context) {
    final l = AppLocalizations.of(context)!;
    if (item.status == AccountListingStatus.draft) {
      return _DraftRow(item: item, wide: wide);
    }
    final isHidden =
        item.status == AccountListingStatus.hidden ||
        item.status == AccountListingStatus.expired;
    final now = DateTime.now();
    final expired = item.isExpiredAt(now);
    final daysLeft = item.daysLeftAt(now);
    final meta = [
      if (item.category.isNotEmpty) item.category,
      if (item.createdAt != null) l.accPosted(feedTime(l, item.createdAt!)),
      l.accViews(item.views),
    ].join(' · ');
    // Hạn hiển thị: tin đang hiện thì ngày hết hạn và số ngày còn lại,
    // tin ẩn vì quá hạn thì báo đã hết hạn từ ngày nào
    final end = item.expiresAt;
    final endText = end == null
        ? null
        : DateFormat('dd/MM/yyyy').format(end.toLocal());
    final scheduled = item.isScheduledAt(now);
    final expiry = scheduled
        ? l.displayDaysScheduled(
            DateFormat('dd/MM/yyyy').format(item.startsAt!.toLocal()),
          )
        : expired && endText != null
        ? l.accExpiredOn(endText)
        : item.status == AccountListingStatus.visible &&
              daysLeft != null &&
              endText != null
        ? l.accExpiresOn(endText, daysLeft)
        : null;
    final expiryUrgent = !scheduled && (expired || (daysLeft ?? 99) <= 3);
    final visible = item.status == AccountListingStatus.visible;
    // Tin đã bán chỉ để xem lại: không sửa, ẩn hay quảng bá
    final sold = item.status == AccountListingStatus.sold;
    // Màn hẹp: nút giãn đều hết hàng; desktop: nút rộng cố định, dồn phải
    Widget slot(Widget child) =>
        wide ? SizedBox(width: 124, child: child) : Expanded(child: child);
    final info = InkWell(
      onTap: () => context.push('/listings/${item.id}'),
      child: Row(
        crossAxisAlignment: CrossAxisAlignment.start,
        children: [
          ClipRRect(
            borderRadius: BorderRadius.circular(7),
            child: AppLocalImage(
              path: item.image,
              width: 78,
              height: 79,
              cacheWidth: 160,
            ),
          ),
          const SizedBox(width: 12),
          Expanded(
            child: Column(
              crossAxisAlignment: CrossAxisAlignment.start,
              children: [
                Text(
                  item.title,
                  maxLines: 2,
                  overflow: TextOverflow.ellipsis,
                  style: const TextStyle(
                    fontFamily: profileFontFamily,
                    fontSize: 13,
                    fontWeight: FontWeight.w700,
                    color: AppColors.textPrimary,
                  ),
                ),
                const SizedBox(height: 5),
                Text(
                  CurrencyFormatter.formatVnd(item.price, locale: l.localeName),
                  style: const TextStyle(
                    fontFamily: profileFontFamily,
                    fontSize: 15,
                    fontWeight: FontWeight.w700,
                    color: AppColors.textPrimary,
                  ),
                ),
                const SizedBox(height: 4),
                Text(
                  meta,
                  maxLines: 1,
                  overflow: TextOverflow.ellipsis,
                  style: const TextStyle(
                    fontFamily: profileFontFamily,
                    fontSize: 11,
                    color: AppColors.textSecondary,
                  ),
                ),
                if (expiry != null) ...[
                  const SizedBox(height: 6),
                  _ExpiryChip(label: expiry, urgent: expiryUrgent),
                ],
                if (item.editStatus case final edit?) ...[
                  const SizedBox(height: 6),
                  _ExpiryChip(
                    icon: edit == ListingRevisionStatus.pending
                        ? AppIcons.edit
                        : AppIcons.warning,
                    label: edit == ListingRevisionStatus.pending
                        ? l.accEditPending
                        : l.accEditRejected(item.editReason ?? ''),
                    urgent: edit == ListingRevisionStatus.rejected,
                    maxLines: 2,
                  ),
                ],
              ],
            ),
          ),
        ],
      ),
    );
    final actions = sold
        // Tin đã bán chỉ còn một việc: xóa khỏi danh sách
        ? Align(
            alignment: Alignment.centerRight,
            widthFactor: wide ? 1 : null,
            child: _MoreButton(
              tooltip: l.accMoreOptions,
              actions: [
                (
                  AppIcons.delete,
                  l.accDeleteListing,
                  () => deleteAccountListing(context, item),
                  true,
                ),
              ],
            ),
          )
        // Hàng nút trải hết chiều ngang để nhãn không bị co chữ
        : Row(
            mainAxisSize: wide ? MainAxisSize.min : MainAxisSize.max,
            children: [
              slot(
                _RowAction(
                  l.accEdit,
                  icon: AppIcons.edit,
                  onTap: () => editAccountListing(context, item),
                ),
              ),
              const SizedBox(width: 6),
              slot(
                _RowAction(
                  isHidden
                      ? (expired ? l.accReactivate : l.accShow)
                      : l.accHide,
                  icon: isHidden
                      ? (expired ? AppIcons.refresh : AppIcons.visible)
                      : AppIcons.hidden,
                  // Tin ẩn: hiện lại / kích hoạt lại là việc chính
                  filled: isHidden,
                  onTap: () => isHidden
                      ? showAccountListing(context, item)
                      : context.read<AccountListingsCubit>().setStatus(
                          item.id,
                          AccountListingStatus.hidden,
                        ),
                ),
              ),
              if (visible) ...[
                const SizedBox(width: 6),
                slot(
                  _RowAction(
                    l.productBoost,
                    icon: AppIcons.boost,
                    filled: true,
                    onTap: () => promoteAccountListing(context, item),
                  ),
                ),
              ],
              if (visible || isHidden || item.editStatus != null) ...[
                const SizedBox(width: 6),
                _MoreButton(
                  tooltip: l.accMoreOptions,
                  actions: [
                    if (visible)
                      (
                        AppIcons.calendar,
                        l.accExtend,
                        () => extendAccountListing(context, item),
                        false,
                      ),
                    if (visible || isHidden)
                      (
                        AppIcons.check,
                        l.markAsSold,
                        () => markAccountListingSold(context, item),
                        false,
                      ),
                    if (item.editStatus != null)
                      (
                        AppIcons.close,
                        l.accDiscardEdit,
                        () => discardAccountListingEdit(context, item),
                        false,
                      ),
                    if (visible || isHidden)
                      (
                        AppIcons.delete,
                        l.accDeleteListing,
                        () => deleteAccountListing(context, item),
                        true,
                      ),
                  ],
                ),
              ],
            ],
          );
    if (wide) {
      return Column(
        children: [
          const Divider(height: 1, color: AppColors.border),
          Padding(
            padding: const EdgeInsets.symmetric(vertical: 14),
            child: Row(
              children: [
                Expanded(child: info),
                const SizedBox(width: 20),
                actions,
              ],
            ),
          ),
        ],
      );
    }
    return Column(
      children: [
        const Divider(height: 1, color: AppColors.border),
        const SizedBox(height: 14),
        info,
        if (!sold) const SizedBox(height: 10),
        actions,
        const SizedBox(height: 12),
      ],
    );
  }
}

/// Tin nháp: bấm để soạn tiếp ở luồng đăng tin
class _DraftRow extends StatelessWidget {
  const _DraftRow({required this.item, this.wide = false});
  final AccountListing item;
  final bool wide;

  Future<void> _open(BuildContext context) async {
    final cubit = context.read<AccountListingsCubit>();
    await context.push(ListingDraftsView.location(open: item.id));
    if (!cubit.isClosed) await cubit.load();
  }

  @override
  Widget build(BuildContext context) {
    final l = AppLocalizations.of(context)!;
    final title = item.title.trim();
    final info = InkWell(
      key: ValueKey('account-draft-${item.id}'),
      onTap: () => _open(context),
      child: Row(
        children: [
          ClipRRect(
            borderRadius: BorderRadius.circular(7),
            child: AppLocalImage(
              path: item.image,
              width: 78,
              height: 79,
              cacheWidth: 160,
            ),
          ),
          const SizedBox(width: 12),
          Expanded(
            child: Column(
              crossAxisAlignment: CrossAxisAlignment.start,
              children: [
                Text(
                  title.isEmpty ? l.draftUntitled : title,
                  maxLines: 2,
                  overflow: TextOverflow.ellipsis,
                  style: const TextStyle(
                    fontFamily: profileFontFamily,
                    fontSize: 13,
                    fontWeight: FontWeight.w700,
                    color: AppColors.textPrimary,
                  ),
                ),
                if (item.price > 0) ...[
                  const SizedBox(height: 5),
                  Text(
                    CurrencyFormatter.formatVnd(
                      item.price,
                      locale: l.localeName,
                    ),
                    style: const TextStyle(
                      fontFamily: profileFontFamily,
                      fontSize: 15,
                      fontWeight: FontWeight.w700,
                      color: AppColors.textPrimary,
                    ),
                  ),
                ],
                if (item.category.isNotEmpty) ...[
                  const SizedBox(height: 4),
                  Text(
                    item.category,
                    maxLines: 1,
                    overflow: TextOverflow.ellipsis,
                    style: const TextStyle(
                      fontFamily: profileFontFamily,
                      fontSize: 11,
                      color: AppColors.textSecondary,
                    ),
                  ),
                ],
              ],
            ),
          ),
        ],
      ),
    );
    final action = _RowAction(
      l.accContinueDraft,
      icon: AppIcons.edit,
      filled: true,
      onTap: () => _open(context),
    );
    if (wide) {
      return Column(
        children: [
          const Divider(height: 1, color: AppColors.border),
          Padding(
            padding: const EdgeInsets.symmetric(vertical: 14),
            child: Row(
              children: [
                Expanded(child: info),
                const SizedBox(width: 20),
                SizedBox(width: 160, child: action),
              ],
            ),
          ),
        ],
      );
    }
    return Column(
      children: [
        const Divider(height: 1, color: AppColors.border),
        const SizedBox(height: 14),
        info,
        const SizedBox(height: 10),
        action,
        const SizedBox(height: 12),
      ],
    );
  }
}

class _RowAction extends StatelessWidget {
  const _RowAction(
    this.label, {
    required this.icon,
    required this.onTap,
    this.filled = false,
  });
  final String label;
  final IconData icon;
  final VoidCallback onTap;
  final bool filled;

  @override
  Widget build(BuildContext context) {
    final color = filled ? AppColors.onAction : AppColors.textPrimary;
    return Material(
      color: filled ? AppColors.actionPrimary : AppColors.surface,
      shape: RoundedRectangleBorder(
        borderRadius: BorderRadius.circular(9),
        side: filled
            ? BorderSide.none
            : const BorderSide(color: AppColors.border),
      ),
      child: InkWell(
        borderRadius: BorderRadius.circular(9),
        onTap: onTap,
        child: SizedBox(
          height: 34,
          child: Padding(
            padding: const EdgeInsets.symmetric(horizontal: 6),
            child: Center(
              child: FittedBox(
                child: Row(
                  mainAxisSize: MainAxisSize.min,
                  children: [
                    Icon(icon, size: 16, color: color),
                    const SizedBox(width: 5),
                    Text(
                      label,
                      style: TextStyle(
                        fontFamily: profileFontFamily,
                        fontSize: 13,
                        fontWeight: FontWeight.w600,
                        color: color,
                      ),
                    ),
                  ],
                ),
              ),
            ),
          ),
        ),
      ),
    );
  }
}

/// Nút ⋯ vuông cùng cỡ với hàng nút, mở menu thao tác thêm của tin
class _MoreButton extends StatelessWidget {
  const _MoreButton({required this.tooltip, required this.actions});
  final String tooltip;

  /// (biểu tượng, nhãn, thao tác, thao tác phá hủy thì tô đỏ)
  final List<(IconData, String, VoidCallback, bool)> actions;

  @override
  Widget build(BuildContext context) => SizedBox(
    width: 34,
    height: 34,
    child: PopupMenuButton<VoidCallback>(
      tooltip: tooltip,
      padding: EdgeInsets.zero,
      position: PopupMenuPosition.under,
      color: AppColors.surface,
      elevation: 6,
      shape: RoundedRectangleBorder(borderRadius: BorderRadius.circular(12)),
      onSelected: (action) => action(),
      itemBuilder: (_) => [
        for (final (icon, label, action, danger) in actions)
          PopupMenuItem(
            value: action,
            height: 44,
            child: Row(
              children: [
                Icon(
                  icon,
                  size: 18,
                  color: danger ? AppColors.error : AppColors.textPrimary,
                ),
                const SizedBox(width: 10),
                Text(
                  label,
                  style: TextStyle(
                    fontFamily: profileFontFamily,
                    fontSize: 13,
                    fontWeight: FontWeight.w600,
                    color: danger ? AppColors.error : AppColors.textPrimary,
                  ),
                ),
              ],
            ),
          ),
      ],
      child: Container(
        decoration: BoxDecoration(
          color: AppColors.surface,
          borderRadius: BorderRadius.circular(9),
          border: Border.all(color: AppColors.border),
        ),
        child: const Icon(
          AppIcons.moreHorizontal,
          size: 18,
          color: AppColors.textPrimary,
        ),
      ),
    ),
  );
}

/// Dòng hạn hiển thị của tin: đỏ khi đã hết hạn hoặc còn tối đa 3 ngày
class _ExpiryChip extends StatelessWidget {
  const _ExpiryChip({
    required this.label,
    required this.urgent,
    this.icon = AppIcons.clock,
    this.maxLines = 1,
  });
  final String label;
  final bool urgent;
  final IconData icon;
  final int maxLines;

  @override
  Widget build(BuildContext context) {
    final color = urgent ? AppColors.error : AppColors.textSecondary;
    return Container(
      padding: const EdgeInsets.symmetric(horizontal: 8, vertical: 3),
      decoration: BoxDecoration(
        color: urgent ? AppColors.errorBg : AppColors.primarySoft,
        borderRadius: BorderRadius.circular(6),
      ),
      child: Row(
        mainAxisSize: MainAxisSize.min,
        children: [
          Icon(icon, size: 12, color: color),
          const SizedBox(width: 4),
          Flexible(
            child: Text(
              label,
              maxLines: maxLines,
              overflow: TextOverflow.ellipsis,
              style: TextStyle(
                fontFamily: profileFontFamily,
                fontSize: 11,
                fontWeight: FontWeight.w600,
                color: color,
              ),
            ),
          ),
        ],
      ),
    );
  }
}
