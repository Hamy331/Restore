import 'package:restore/modules/partners/utils/seller_session.dart';
import 'package:restore/modules/partners/views/partner_program/partner_program_view.dart';
import 'package:flutter/material.dart';
import 'package:flutter_bloc/flutter_bloc.dart';
import 'package:go_router/go_router.dart';
import 'package:restore/core/config/dev_plan_override.dart';
import 'package:restore/core/constants/app_dimesions.dart';
import 'package:restore/core/utils/helpers/t_snackbar_helper.dart';
import 'package:restore/l10n/app_localizations.dart';
import 'package:restore/modules/boost/views/promotion_hub/promotion_hub_view.dart';
import 'package:restore/modules/insights/views/insights/insights_view.dart';
import 'package:restore/modules/partner_posters/views/partner_posters/partner_posters_view.dart';
import 'package:restore/modules/listings/models/create_listing_step.dart';
import 'package:restore/shared/widgets/app_focused_keyboard_insets.dart';
import '../bloc/shell_badges_cubit.dart';
import '../models/shell_quick_action.dart';
import '../../ai/services/ai_features.dart';
import '../widgets/shell_ai_bubble.dart';
import '../widgets/shell_bottom_nav.dart';

class MainShell extends StatelessWidget {
  const MainShell({
    required this.navigationShell,
    this.hideNavigation = false,
    super.key,
  });

  final StatefulNavigationShell navigationShell;
  final bool hideNavigation;

  static const String _aiAssistantPath = '/ai-assistant';

  // Tính lại Index cho UI (có 5 nút) dựa trên 4 Tab của Router
  int get _uiIndex {
    if (navigationShell.currentIndex >= 2) {
      return navigationShell.currentIndex + 1;
    }
    return navigationShell.currentIndex;
  }

  void _select(BuildContext context, int index) {
    // Nếu bấm nút (+) Đăng tin -> Push hẳn trang mới, giữ nguyên Tab hiện tại ở nền
    if (index == 2) {
      context.push(CreateListingStep.category.path);
      return;
    }

    // Nếu bấm các nút khác -> Chuyển Branch tương ứng
    int branchIndex = index > 2 ? index - 1 : index;
    navigationShell.goBranch(
      branchIndex,
      initialLocation: branchIndex == navigationShell.currentIndex,
    );
    // Cập nhật lại số tin chưa đọc mỗi lần đổi tab
    context.read<ShellBadgesCubit>().refresh();
  }

  /// Nút trong menu xoè (gói trả phí / Professional / Đối tác). Đăng tin mở trang
  /// đăng, Đẩy tin mở trang Boost (danh sách tin để quảng bá), Thống kê mở trang
  /// Thống kê, Poster mở trang quản lý poster, Đối tác mở hồ sơ Đối tác.
  void _quickAction(BuildContext context, ShellQuickAction action) {
    if (action == ShellQuickAction.post) {
      _select(context, 2);
      return;
    }
    if (action == ShellQuickAction.boost) {
      context.push(PromotionHubView.path);
      return;
    }
    if (action == ShellQuickAction.stats) {
      context.push(InsightsView.path);
      return;
    }
    if (action == ShellQuickAction.poster) {
      context.push(PartnerPostersView.path);
      return;
    }
    if (action == ShellQuickAction.partner) {
      context.push(PartnerProgramView.path);
      return;
    }
    TSnackBarHelper.showInfo(
      context,
      message: AppLocalizations.of(context)!.featureComingSoon,
    );
  }

  /// Bàn phím của trang mở đè lên (VD trang Tìm kiếm tự đặt con trỏ) không
  /// làm tab phía dưới co giãn theo trong lúc chuyển trang
  @override
  Widget build(BuildContext context) =>
      AppFocusedKeyboardInsets(child: _buildShell(context));

  Widget _buildShell(BuildContext context) {
    final width = MediaQuery.sizeOf(context).width;
    // Web desktop: điều hướng nằm ở header, RoundStore AI ở cửa sổ chat nổi
    // (DesktopFrame) nên không cần thanh bên / bong bóng AI ở đây
    if (hideNavigation || AppDimesions.isDesktopWidth(width)) {
      return Scaffold(body: navigationShell);
    }
    // Admin tắt trợ lý AI thì không có bong bóng
    final aiBubble = ValueListenableBuilder<AiFeatureFlags>(
      valueListenable: AiFeatures.flags,
      builder: (context, flags, _) => flags.assistant
          ? ShellAiBubble(onTap: () => context.push(_aiAssistantPath))
          : const SizedBox.shrink(),
    );

    // extendBody: nội dung chạy xuống dưới thanh điều hướng kính để thấy
    // hiệu ứng mờ; MediaQuery padding dưới của body đã gồm chiều cao thanh
    // BackdropGroup: thanh điều hướng và đầu trang ghim của các trang trong
    // shell dùng chung một lượt chụp nền + blur (BackdropFilter.grouped)
    return BackdropGroup(
      child: Scaffold(
        extendBody: true,
        body: Stack(
          children: [
            navigationShell,
            Positioned.fill(child: aiBubble),
          ],
        ),
        // Gói Business (đẩy tin, thống kê) và nhãn người bán (Professional,
        // Đối tác) là hai thứ riêng
        bottomNavigationBar: ListenableBuilder(
          listenable: Listenable.merge([
            DevPlanOverride.plan,
            SellerSession.isProfessional,
            SellerSession.isPartner,
          ]),
          builder: (context, _) => BlocBuilder<ShellBadgesCubit, int>(
            builder: (context, unread) => ShellBottomNav(
              selectedIndex: _uiIndex,
              onSelected: (i) => _select(context, i),
              unreadMessages: unread,
              quickActions: ShellQuickAction.forAccount(
                DevPlanOverride.plan.value,
                isProfessional: SellerSession.isProfessional.value,
                isPartner: SellerSession.isPartner.value,
              ),
              onQuickAction: (action) => _quickAction(context, action),
            ),
          ),
        ),
      ),
    );
  }
}
