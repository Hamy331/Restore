import 'package:restore/core/utils/helpers/t_snackbar_helper.dart';
import 'package:flutter/material.dart';
import 'package:flutter_bloc/flutter_bloc.dart';
import 'package:go_router/go_router.dart';
import '../../../../../core/constants/app_colors.dart';
import '../../../../../l10n/app_localizations.dart';
import '../../../../boost/views/boost_listing/boost_listing_view.dart';
import '../../../../credits/views/credit_topup/credit_topup_view.dart';
import '../../../../../data/models/category_model.dart';
import '../../../../../shared/models/localized_text.dart';
import '../../../../listings/models/posting_quota.dart';
import '../../../../listings/widgets/display_days_sheet.dart';
import '../../../../listings/widgets/posting_limit_sheet.dart';
import '../../../../listings/views/edit_listing/edit_listing_view.dart';
import '../../../bloc/account_listings/account_listings_cubit.dart';
import '../../../models/account_listing.dart';
import '../../../../plans/views/plans/plans_view.dart';

/// Hiện lại tin đã ẩn. Tin đã hết hạn thì đây là kích hoạt lại: tính như đăng
/// mới, hết suất miễn phí thì hỏi trả xu (hoặc nạp xu) qua sheet hết suất.
Future<void> showAccountListing(
  BuildContext context,
  AccountListing item, {
  bool payWithCredits = false,
}) async {
  final l = AppLocalizations.of(context)!;
  final cubit = context.read<AccountListingsCubit>();
  final toast = TSnackBarHelper.capture(context);
  final expired = item.isExpiredAt(DateTime.now());
  try {
    await cubit.setStatus(
      item.id,
      AccountListingStatus.visible,
      payWithCredits: payWithCredits,
    );
    if (expired) toast.success(l.accReactivated);
  } on AccountListingActionException catch (error) {
    if (!context.mounted) return;
    final limited =
        error.code == AccountListingActionException.postingLimitReached ||
        error.code == AccountListingActionException.notEnoughCredits;
    final categoryId = item.categoryId;
    if (!limited || categoryId == null) {
      toast.error(error.message);
      return;
    }
    final repository = cubit.repository;
    final (loadedQuota, loadedCategory) = await (
      repository.postingQuota().then<PostingQuota?>(
        (value) => value,
        onError: (Object _) => null,
      ),
      repository
          .category(categoryId)
          .then<CategoryModel?>((value) => value, onError: (Object _) => null),
    ).wait;
    if (!context.mounted) return;
    if (loadedQuota == null && error.details.isEmpty) {
      toast.error(error.message);
      return;
    }
    final category =
        loadedCategory ??
        CategoryModel(
          id: categoryId,
          name: LocalizedText({'vi': item.category, 'en': item.category}),
          description: const LocalizedText({}),
        );
    final quota = (loadedQuota ?? PostingQuota.fromJson(const {}))
        .withLimitDetails(
          error.details,
          subcategoryId: item.subcategoryId,
          attributes: item.attributes,
        );
    final action = await showPostingLimitSheet(
      context,
      category: category,
      quota: quota,
      subcategoryId: item.subcategoryId,
      attributes: item.attributes,
      reactivate: true,
    );
    if (!context.mounted) return;
    switch (action) {
      case PostingLimitAction.payWithCredits:
        await showAccountListing(context, item, payWithCredits: true);
      case PostingLimitAction.topUp:
        final price =
            quota
                .forListing(
                  categoryId,
                  subcategoryId: item.subcategoryId,
                  attributes: item.attributes,
                )
                .extraCredits ??
            0;
        await context.push(
          CreditTopupView.location(need: price - quota.walletAvailable),
        );
      case PostingLimitAction.upgradePlan:
        await context.push(PlansView.path);
      case PostingLimitAction.chooseAnotherCategory || null:
        return;
    }
  }
}

/// Gia hạn tin đang hiển thị thêm đúng 15 hoặc 30 ngày bằng xu: sheet chọn mốc hiện giá ngay
/// (giảm theo gói Business), thiếu xu thì sang nạp xu. Không giới hạn số lần gia hạn.
Future<void> extendAccountListing(
  BuildContext context,
  AccountListing item,
) async {
  final l = AppLocalizations.of(context)!;
  final cubit = context.read<AccountListingsCubit>();
  final toast = TSnackBarHelper.capture(context);
  final categoryId = item.categoryId;
  if (categoryId == null) return;
  final PostingQuota quota;
  try {
    quota = await cubit.repository.postingQuota();
  } catch (_) {
    if (context.mounted) {
      context.read<AccountListingsCubit>().reportUpdateError();
    }
    return;
  }
  if (!context.mounted) return;
  final rule = quota.forCategory(categoryId);
  final pricing = quota.display;
  final available = quota.walletAvailable;
  final choice = await showDisplayDaysSheet(
    context,
    mode: DisplayDaysMode.extend,
    rule: rule,
    pricing: pricing,
    walletAvailable: available,
    currentEnd: item.expiresAt,
    subtitle: item.title,
  );
  if (choice == null || choice.days <= 0 || !context.mounted) return;
  final price =
      pricing.creditsFor(choice.days, categoryPacks: rule.dayPacks) ?? 0;
  if (price > available) {
    await context.push(CreditTopupView.location(need: price - available));
    return;
  }
  try {
    await cubit.extend(item.id, choice.days);
    toast.success(l.accExtendedDays(choice.days));
  } on AccountListingActionException catch (error) {
    if (!context.mounted) return;
    switch (error.code) {
      case AccountListingActionException.notEnoughCredits:
        final missing = (error.details['missing'] as num?)?.toInt() ?? price;
        await context.push(CreditTopupView.location(need: missing));
      default:
        toast.error(error.message);
    }
  }
}

/// Mở trang quảng bá tin (đẩy tin 24 giờ, Hot sale bằng xu); đã đẩy / mua
/// thì tải lại danh sách để thấy trạng thái và số xu mới.
Future<void> promoteAccountListing(
  BuildContext context,
  AccountListing item,
) async {
  final cubit = context.read<AccountListingsCubit>();
  if (item.status != AccountListingStatus.visible) {
    TSnackBarHelper.showNotice(
      context,
      AppLocalizations.of(context)!.boostUnavailableDescription,
    );
    return;
  }
  final changed = await context.push<bool>(BoostListingView.location(item.id));
  if (changed == true) await cubit.load();
}

/// Mở luồng sửa tin; quay lại thì tải lại danh sách để thấy bản sửa đang
/// chờ duyệt (tin đã duyệt vẫn hiện bản cũ) hoặc tin đã sang tab Chờ duyệt.
Future<void> editAccountListing(
  BuildContext context,
  AccountListing item,
) async {
  final cubit = context.read<AccountListingsCubit>();
  await context.push<bool>(EditListingView.location(item.id));
  await cubit.load();
}

/// Bỏ bản sửa chờ duyệt / bị từ chối: tin giữ nguyên bản đang hiển thị
Future<void> discardAccountListingEdit(
  BuildContext context,
  AccountListing item,
) async {
  final l = AppLocalizations.of(context)!;
  final toast = TSnackBarHelper.capture(context);
  final done = await context.read<AccountListingsCubit>().discardEdit(item.id);
  done
      ? toast.success(l.accEditDiscarded)
      : toast.error(l.accDiscardEditFailed);
}

/// Đánh dấu tin đã bán (từ tin đang hiển thị hoặc đang ẩn): hỏi lại vì
/// không mở bán lại được, xong thì tin sang tab Đã bán và người đã lưu tin
/// được báo
Future<void> markAccountListingSold(
  BuildContext context,
  AccountListing item,
) async {
  final l = AppLocalizations.of(context)!;
  final cubit = context.read<AccountListingsCubit>();
  final toast = TSnackBarHelper.capture(context);
  final confirmed = await showDialog<bool>(
    context: context,
    builder: (dialog) => AlertDialog(
      title: Text(l.markSoldTitle),
      content: Text(l.soldStatusNote),
      actions: [
        TextButton(
          onPressed: () => Navigator.pop(dialog, false),
          child: Text(l.cancel),
        ),
        FilledButton(
          key: const ValueKey('account-mark-sold-confirm'),
          onPressed: () => Navigator.pop(dialog, true),
          child: Text(l.markAsSold),
        ),
      ],
    ),
  );
  if (confirmed != true || cubit.isClosed) return;
  try {
    await cubit.setStatus(item.id, AccountListingStatus.sold);
  } on AccountListingActionException catch (error) {
    toast.error(error.message ?? l.accMarkSoldFailed);
    return;
  }
  if (cubit.state.error == null) toast.success(l.accMarkedSold);
}

/// Xóa tin đã đăng (đang hiển thị, đã ẩn, đã bán): hỏi lại vì không khôi
/// phục được, xong thì tin biến khỏi tab đang xem
Future<void> deleteAccountListing(
  BuildContext context,
  AccountListing item,
) async {
  final l = AppLocalizations.of(context)!;
  final cubit = context.read<AccountListingsCubit>();
  final toast = TSnackBarHelper.capture(context);
  final confirmed = await showDialog<bool>(
    context: context,
    builder: (dialog) => AlertDialog(
      title: Text(l.accDeleteListingTitle),
      content: Text(l.accDeleteListingBody),
      actions: [
        TextButton(
          onPressed: () => Navigator.pop(dialog, false),
          child: Text(l.cancel),
        ),
        FilledButton(
          key: const ValueKey('account-delete-confirm'),
          style: FilledButton.styleFrom(backgroundColor: AppColors.error),
          onPressed: () => Navigator.pop(dialog, true),
          child: Text(l.accDeleteListing),
        ),
      ],
    ),
  );
  if (confirmed != true || cubit.isClosed) return;
  try {
    (await cubit.delete(item.id))
        ? toast.success(l.accListingDeleted)
        : toast.error(l.accDeleteListingFailed);
  } on AccountListingActionException catch (error) {
    toast.error(error.message ?? l.accDeleteListingFailed);
  }
}
