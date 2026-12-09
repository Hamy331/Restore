import 'package:restore/modules/content/views/community_content_view.dart';
import 'package:restore/modules/content/views/support_ticket_view.dart';
import 'package:restore/shared/models/listing_filter.dart';
import 'package:restore/modules/credits/views/credit_bonus/credit_bonus_view.dart';
import 'package:restore/modules/credits/views/credit_history/credit_history_view.dart';
import 'package:restore/modules/notifications/views/notifications/notifications_view.dart';
import 'package:restore/modules/credits/views/credit_topup/credit_topup_view.dart';
import 'package:restore/modules/credits/views/credit_wallet/credit_wallet_view.dart';

import 'package:flutter/material.dart';
import 'package:flutter_bloc/flutter_bloc.dart';
import 'package:go_router/go_router.dart';
import 'package:restore/modules/feeds/views/feeds/feeds_view.dart';
import 'package:restore/modules/account/models/profile_models.dart';
import 'package:restore/modules/account/views/follow_list/follow_list_view.dart';
import 'package:restore/modules/account/views/language_settings/language_settings_view.dart';
import 'package:restore/modules/account/views/settings/notification_settings_view.dart';
import 'package:restore/modules/account/views/settings/settings_view.dart';
import 'package:restore/modules/account/views/my_reviews/my_reviews_view.dart';
import 'package:restore/modules/account/views/public_profile/public_profile_entry.dart';
import 'package:restore/modules/account/views/reviews/seller_reviews_view.dart';
import 'package:restore/modules/account/views/account/account_view.dart';
import 'package:restore/modules/policies/views/legal_view.dart';
import 'package:restore/modules/policies/views/policies_view.dart';
import 'package:restore/modules/account/bloc/user_profile/user_profile_cubit.dart';
import 'package:restore/modules/account/views/change_password/change_password_view.dart';
import 'package:restore/modules/account/views/edit_profile/edit_profile_view.dart';
import 'package:restore/modules/professional/views/professional/professional_view.dart';
import 'package:restore/modules/partners/views/partner_program/partner_program_view.dart';
import 'package:restore/modules/following/views/following_hub/following_hub_view.dart';
import 'package:restore/modules/partners/views/followed_partners/followed_partners_view.dart';
import 'package:restore/modules/chat/views/messages/live_messages_view.dart';
import 'package:restore/modules/home/views/home/home_view.dart';
import 'package:restore/l10n/app_localizations.dart';

import 'package:restore/modules/listings/bloc/create_listing/create_listing_bloc.dart';
import 'package:restore/modules/listings/bloc/create_listing/create_listing_event.dart';
import 'package:restore/modules/listings/repositories/category_repository.dart';
import 'package:restore/modules/listings/models/create_listing_step.dart';
import 'package:restore/modules/listings/repositories/listings_repository.dart';
import 'package:restore/modules/listings/repositories/posting_quota_repository.dart';
import 'package:restore/modules/listings/views/choose_category/choose_category_view.dart';
import 'package:restore/modules/listings/views/item_details/item_details_view.dart';
import 'package:restore/modules/listings/views/listing_preview/listing_preview_view.dart';
import 'package:restore/modules/listings/views/listing_drafts/listing_drafts_view.dart';
import 'package:restore/modules/listings/views/edit_listing/edit_listing_view.dart';
import 'package:restore/modules/listings/views/product_detail/product_detail_view.dart';
import 'package:restore/data/models/listing_model.dart';
import 'package:restore/modules/location/repositories/location_repository.dart';
import 'package:restore/modules/category_detail/views/category_detail/category_detail_view.dart';
import 'package:restore/modules/hot_sale/views/hot_sale/hot_sale_view.dart';
import 'package:restore/modules/saved_listings/views/saved_listings_view.dart';
import 'package:restore/data/models/category_model.dart';
import 'package:restore/modules/nearby/views/nearby/nearby_view.dart';
import 'package:restore/modules/search/views/search/search_view.dart';
import 'package:restore/modules/search/views/search_results/search_results_view.dart';
import 'package:restore/modules/partners/views/partners_directory/partners_directory_view.dart';
import 'package:restore/modules/wanted_alert/models/wanted_alert_item.dart';
import 'package:restore/modules/wanted_alert/views/wanted_alert_create/wanted_alert_create_view.dart';
import 'package:restore/modules/wanted_alert/views/wanted_alert_detail/wanted_alert_detail_view.dart';
import 'package:restore/modules/wanted_alert/views/wanted_alerts/wanted_alerts_view.dart';
import 'package:restore/services/device_location_service.dart';
import 'package:restore/services/media_picker_service.dart';
import 'package:restore/core/utils/animations/app_page_transitions.dart';
import 'package:restore/modules/shell/views/main_shell.dart';
import 'package:restore/modules/shell/views/desktop_frame.dart';
import '../../modules/ai/bloc/ai_assistant_cubit.dart';
import '../../modules/ai/views/ai_assistant_view.dart';
import '../../modules/auth/bloc/login/login_bloc.dart';
import '../../modules/auth/bloc/register/register_bloc.dart';
import '../../modules/auth/repositories/auth_repository.dart';
import '../../modules/auth/views/login/login_view.dart';
import '../../modules/auth/views/forgot_password_otp/forgot_password_otp_view.dart';
import '../../modules/auth/views/forgot_password/forgot_password_view.dart';
import '../../modules/auth/views/reset_password/reset_password_view.dart';
import '../../modules/auth/views/register/register_view.dart';
import '../../modules/auth/views/auth_success/auth_success_view.dart';
import '../../modules/auth/views/email_verification/email_verification_view.dart';
import '../../modules/auth/views/welcome/welcome_view.dart';
import '../../modules/boost/views/boost_listing/boost_listing_view.dart';
import '../../modules/boost/views/promotion_hub/promotion_hub_view.dart';
import '../../modules/insights/views/insights/insights_view.dart';
import '../../modules/partner_posters/views/poster_editor/poster_editor_view.dart';
import '../../modules/partner_posters/views/partner_posters/partner_posters_view.dart';
import '../../modules/auth/bloc/auth/auth_bloc.dart';
import '../../modules/auth/bloc/auth/auth_state.dart';
import '../../modules/auth/utils/auth_route_guard.dart';
import '../../modules/auth/widgets/login_dialog.dart';
import 'package:restore/core/constants/app_dimesions.dart';
import '../../modules/auth/views/splash/splash_view.dart';
import '../../modules/plans/views/plans/plans_view.dart';
import 'router_refresh_stream.dart';

final _rootNavigatorKey = GlobalKey<NavigatorState>();

/// Navigator của các trang sau khi vào app, nằm trong [DesktopFrame]
/// (web desktop có header + cửa sổ chat nổi; điện thoại giữ nguyên).
final _frameNavigatorKey = GlobalKey<NavigatorState>();

/// Cubit hồ sơ của trang Chỉnh sửa hồ sơ đang mở. Trên web, router dựng lại
/// trang khi trạng thái đăng nhập đổi (VD vừa đổi ảnh đại diện) và lúc đó
/// `state.extra` có thể đã mất: dùng lại cubit đã nhận khi mở trang.
UserProfileCubit? _editProfileCubit;

UserProfileCubit? _editProfileCubitOf(GoRouterState state) {
  final extra = state.extra;
  if (extra is UserProfileCubit) _editProfileCubit = extra;
  final cubit = _editProfileCubit;
  return cubit == null || cubit.isClosed ? null : cubit;
}

/// Repository của luồng đăng tin; app dùng API, test truyền bản mock.
class CreateListingRepositories {
  const CreateListingRepositories({
    this.listings,
    this.categories,
    this.postingQuota,
    this.location,
  });
  final ListingsRepository? listings;
  final CategoryRepository? categories;
  final PostingQuotaRepository? postingQuota;
  final LocationRepository? location;
}

/// Router chạy lại `redirect` mỗi khi trạng thái đăng nhập đổi.
/// [authRouteRedirect] xác định đích khi đăng nhập, đăng xuất hoặc hết phiên.
GoRouter createAppRouter(
  AuthBloc authBloc, {
  AiAssistantCubit Function()? assistant,
  CreateListingRepositories createListing = const CreateListingRepositories(),
}) => GoRouter(
  navigatorKey: _rootNavigatorKey,
  initialLocation: splashPath,
  refreshListenable: RouterRefreshStream(authBloc.stream),
  // Đường dẫn chưa có trang (VD tính năng chưa làm) thì đưa về trang chủ;
  // bộ chặn đăng nhập sẽ tự chuyển sang /login nếu chưa đăng nhập.
  // Đợi lượt đọc đường dẫn hiện tại xong mới chuyển: có onEnter thì lượt đó
  // chạy bất đồng bộ và trả lại trang cũ (VD /splash khi mở link cũ như
  // /shops/:id), đè mất lệnh go('/home') gọi ngay trong lúc đang đọc
  onException: (_, _, router) => Future(() => router.go('/home')),
  // Khách bấm vào chỗ cần tài khoản: desktop mở hộp đăng nhập ngay tại trang
  // đang xem, đăng nhập xong mới mở tiếp trang đó
  onEnter: (context, current, next, router) {
    final target = loginDialogTarget(authBloc.state, current.uri, next.uri);
    if (target == null) return const Allow();
    if (_desktopWidth(context)) {
      return Block.then(
        () => _loginInDialog(authBloc, router, current.uri.toString(), target),
      );
    }
    // Điện thoại: trang đăng nhập mở chồng lên trang đang xem (không thay cả
    // khung tab), quay lại là về đúng trang cũ, không tải lại
    if (next.uri.path == '/login') return const Allow();
    return Block.then(() {
      router.push(loginPath(from: target));
    });
  },
  redirect: (_, state) => authRouteRedirect(authBloc.state, state.uri),
  routes: [
    GoRoute(path: splashPath, builder: (_, _) => const SplashView()),
    GoRoute(path: '/welcome', builder: (_, _) => const WelcomeView()),
    GoRoute(
      path: '/login',
      builder: (_, _) => BlocProvider(
        create: (_) => LoginBloc(AuthRepository()),
        child: const LoginView(),
      ),
    ),
    GoRoute(
      path: '/register',
      builder: (_, _) => BlocProvider(
        create: (_) => RegisterBloc(AuthRepository()),
        child: const RegisterView(),
      ),
    ),
    GoRoute(
      path: '/verify-email',
      builder: (_, state) => EmailVerificationView(
        email: state.uri.queryParameters['email'] ?? '',
      ),
    ),
    GoRoute(
      path: '/email-verified',
      builder: (context, _) {
        final l10n = AppLocalizations.of(context)!;
        return AuthSuccessView(
          title: l10n.authEmailVerifiedTitle,
          description: l10n.authEmailVerifiedBody,
          actionLabel: l10n.authContinueExploring,
          destination: '/home',
          note: l10n.authEmailVerifiedNote,
          authenticateOnContinue: true,
        );
      },
    ),
    GoRoute(
      path: '/forgot-password',
      builder: (_, _) => const ForgotPasswordView(),
    ),
    GoRoute(
      path: '/forgot-password/otp',
      builder: (_, state) => ForgotPasswordOtpView(
        email: state.uri.queryParameters['email'] ?? '',
      ),
    ),
    GoRoute(
      path: '/reset-password',
      builder: (_, state) => ResetPasswordView(
        resetToken: state.extra is String ? state.extra! as String : '',
      ),
    ),
    GoRoute(
      path: '/password-reset-success',
      builder: (context, _) {
        final l10n = AppLocalizations.of(context)!;
        return AuthSuccessView(
          title: l10n.authPasswordResetTitle,
          description: l10n.authPasswordResetBody,
          actionLabel: l10n.signIn,
          destination: '/login',
        );
      },
    ),
    ShellRoute(
      navigatorKey: _frameNavigatorKey,
      builder: (_, state, child) => DesktopFrame(
        location: state.uri.path,
        selectedConversationId: LiveMessagesView.selectedConversation(
          state.uri,
        ),
        listingSearchQuery: state.uri.path == SearchResultsView.path
            ? state.uri.queryParameters['q'] ?? ''
            : null,
        assistant: assistant,
        child: child,
      ),
      routes: [
        // Luồng đăng tin: các bước dùng chung một CreateListingBloc
        ShellRoute(
          builder: (context, state, child) => MultiRepositoryProvider(
            providers: [
              RepositoryProvider(create: (_) => MediaPickerService()),
              RepositoryProvider(create: (_) => DeviceLocationService()),
              RepositoryProvider<LocationRepository>(
                create: (_) =>
                    createListing.location ?? ApiLocationRepository(),
              ),
            ],
            child: BlocProvider(
              create: (_) =>
                  CreateListingBloc(
                      listingsRepository:
                          createListing.listings ?? ApiListingsRepository(),
                      categoryRepository:
                          createListing.categories ?? ApiCategoryRepository(),
                      postingQuotaRepository:
                          createListing.postingQuota ??
                          ApiPostingQuotaRepository(),
                    )
                    ..add(const CategoriesRequested())
                    ..add(const PostingQuotaRequested())
                    ..add(const DraftsRequested()),
              child: child,
            ),
          ),
          routes: [
            GoRoute(
              path: CreateListingStep.category.path,
              pageBuilder: (_, state) => AppPageTransitions.fadeSlide(
                state: state,
                child: const ChooseCategoryView(),
              ),
            ),
            GoRoute(
              path: CreateListingStep.details.path,
              pageBuilder: (_, state) => AppPageTransitions.fadeSlide(
                state: state,
                child: const ItemDetailsView(),
              ),
            ),
            // Tin nháp: soạn tiếp tin đã lưu (mở từ bước 1 hoặc trang Tài khoản)
            GoRoute(
              path: ListingDraftsView.path,
              pageBuilder: (_, state) => AppPageTransitions.fadeSlide(
                state: state,
                child: ListingDraftsView(
                  openId: state.uri.queryParameters['open'],
                ),
              ),
            ),
            // Sửa tin đã đăng: tải tin rồi vào bước Thông tin sản phẩm
            GoRoute(
              path: EditListingView.path,
              pageBuilder: (_, state) => AppPageTransitions.fadeSlide(
                state: state,
                child: EditListingView(listingId: state.pathParameters['id']!),
              ),
            ),
            GoRoute(
              path: CreateListingStep.preview.path,
              pageBuilder: (_, state) => AppPageTransitions.fadeSlide(
                state: state,
                child: const ListingPreviewView(),
              ),
            ),
          ],
        ),
        StatefulShellRoute.indexedStack(
          // ShellBadgesCubit (số tin chưa đọc) do DesktopFrame cấp
          builder: (_, state, navigationShell) => MainShell(
            navigationShell: navigationShell,
            hideNavigation:
                LiveMessagesView.selectedConversation(state.uri) != null,
          ),
          branches: [
            StatefulShellBranch(
              routes: [
                GoRoute(path: '/home', builder: (_, _) => const HomeView()),
              ],
            ),
            StatefulShellBranch(
              routes: [
                // ?post=<id>: mở sẵn bình luận của bài (bấm từ thông báo)
                GoRoute(
                  path: FeedsView.path,
                  builder: (_, state) =>
                      FeedsView(openPostId: state.uri.queryParameters['post']),
                ),
              ],
            ),
            StatefulShellBranch(
              routes: [
                GoRoute(
                  path: LiveMessagesView.path,
                  builder: (_, state) => LiveMessagesView(
                    conversationId: LiveMessagesView.selectedConversation(
                      state.uri,
                    ),
                  ),
                ),
              ],
            ),
            StatefulShellBranch(
              routes: [
                GoRoute(
                  path: '/account',
                  builder: (_, _) => const AccountView(),
                ),
              ],
            ),
          ],
        ),
        GoRoute(
          path: '/messages/:id',
          parentNavigatorKey: _frameNavigatorKey,
          builder: (_, state) => LiveMessagesView(
            key: ValueKey(state.pathParameters['id']),
            conversationId: state.pathParameters['id']!,
          ),
        ),
        GoRoute(
          path: '/ai-assistant',
          parentNavigatorKey: _frameNavigatorKey,
          builder: (_, state) => assistant != null
              ? BlocProvider.value(
                  value: assistant(),
                  child: AiAssistantView(
                    initialQuestion: state.uri.queryParameters['question'],
                  ),
                )
              : BlocProvider(
                  create: (_) => AiAssistantCubit(),
                  child: AiAssistantView(
                    initialQuestion: state.uri.queryParameters['question'],
                  ),
                ),
        ),
        // Chi tiết sản phẩm; extra là ListingModel của thẻ vừa bấm (tuỳ chọn)
        // Chính sách RoundStore; ?section=<id> cuộn tới mục (VD reviews)
        GoRoute(
          path: PoliciesView.path,
          parentNavigatorKey: _frameNavigatorKey,
          builder: (_, state) =>
              PoliciesView(section: state.uri.queryParameters['section']),
        ),
        // Điều khoản người dùng / Chính sách dữ liệu cá nhân; ?doc=terms|privacy
        GoRoute(
          path: LegalView.path,
          parentNavigatorKey: _frameNavigatorKey,
          builder: (_, state) => LegalView(
            document: LegalDocumentId.fromSlug(
              state.uri.queryParameters['doc'],
            ),
          ),
        ),
        // Trung tâm trợ giúp và hội thoại một yêu cầu (link của SUPPORT_REPLIED)
        GoRoute(
          path: CommunityContentView.path,
          parentNavigatorKey: _frameNavigatorKey,
          builder: (_, state) => CommunityContentView(
            openRequestForm: state.uri.queryParameters['new'] == '1',
          ),
        ),
        GoRoute(
          path: SupportTicketView.path,
          parentNavigatorKey: _frameNavigatorKey,
          builder: (_, state) => SupportTicketView(
            key: ValueKey(state.pathParameters['id']),
            ticketId: state.pathParameters['id']!,
          ),
        ),
        GoRoute(
          path: SettingsView.path,
          parentNavigatorKey: _frameNavigatorKey,
          builder: (_, _) => const SettingsView(),
        ),
        GoRoute(
          path: SettingsView.languagePath,
          parentNavigatorKey: _frameNavigatorKey,
          builder: (_, _) => const LanguageSettingsView(),
        ),
        GoRoute(
          path: SettingsView.notificationsPath,
          parentNavigatorKey: _frameNavigatorKey,
          builder: (_, _) => const NotificationSettingsView(),
        ),
        GoRoute(
          path: MyReviewsView.path,
          parentNavigatorKey: _frameNavigatorKey,
          builder: (_, _) => const MyReviewsView(),
        ),
        GoRoute(
          path: MyReviewsView.ratingsPath,
          parentNavigatorKey: _frameNavigatorKey,
          builder: (_, _) => const MyReviewsView(received: true),
        ),
        GoRoute(
          path: MyReviewsView.transactionsPath,
          parentNavigatorKey: _frameNavigatorKey,
          builder: (_, _) => const MyReviewsView(transactions: true),
        ),
        // Chỉnh sửa hồ sơ, mở từ tab Tài khoản (extra = UserProfileCubit);
        // thiếu cả extra lẫn cubit đã nhớ (VD mở lại từ link) thì về tab
        // Tài khoản
        GoRoute(
          path: EditProfileView.path,
          parentNavigatorKey: _frameNavigatorKey,
          redirect: (_, state) =>
              _editProfileCubitOf(state) == null ? '/account' : null,
          pageBuilder: (_, state) {
            final cubit = _editProfileCubitOf(state);
            return AppPageTransitions.fadeSlide<bool>(
              state: state,
              child: cubit == null
                  ? const SizedBox.shrink()
                  : EditProfileView(cubit: cubit),
            );
          },
        ),
        // Đổi mật khẩu (?first=1: tài khoản Google đặt mật khẩu đầu tiên).
        // Cần đăng nhập: không nằm trong isPublicRoute nên router chuyển khách
        // sang /login?from=...
        GoRoute(
          path: ChangePasswordView.path,
          parentNavigatorKey: _frameNavigatorKey,
          pageBuilder: (_, state) => AppPageTransitions.fadeSlide<bool>(
            state: state,
            child: ChangePasswordView(
              firstPassword: state.uri.queryParameters['first'] == '1',
            ),
          ),
        ),
        // Hồ sơ công khai theo tên người dùng: /u/@tên (?tab=reviews mở thẳng
        // trang đánh giá). Link cũ /users/<id> tự chuyển sang dạng này.
        GoRoute(
          path: '/u/:handle',
          parentNavigatorKey: _frameNavigatorKey,
          pageBuilder: (_, state) => AppPageTransitions.fadeSlide(
            state: state,
            child: PublicProfileEntry(
              param: state.pathParameters['handle']!,
              openReviews: state.uri.queryParameters['tab'] == 'reviews',
            ),
          ),
        ),
        // Hồ sơ công khai và danh sách theo dõi (?tab=followers|following|partners)
        GoRoute(
          path: '/users/:id',
          parentNavigatorKey: _frameNavigatorKey,
          pageBuilder: (_, state) => AppPageTransitions.fadeSlide(
            state: state,
            child: PublicProfileEntry(param: state.pathParameters['id']!),
          ),
          // Hồ sơ chỉ còn Tin đăng / Bài viết; `?tab=reviews` (liên kết cũ)
          // mở thẳng trang đánh giá
          redirect: (_, state) =>
              state.uri.path.split('/').length == 3 &&
                  state.uri.queryParameters['tab'] == 'reviews'
              ? SellerReviewsView.location(state.pathParameters['id']!)
              : null,
          routes: [
            // Trang đánh giá: thẻ xoay + tab Đánh giá / Giới thiệu / Liên hệ
            // (?tab=about|contact mở sẵn tab đó)
            GoRoute(
              path: SellerReviewsView.path,
              parentNavigatorKey: _frameNavigatorKey,
              pageBuilder: (_, state) => AppPageTransitions.fadeSlide(
                state: state,
                child: SellerReviewsView(
                  userId: state.pathParameters['id']!,
                  tab: SellerReviewsView.tabOf(
                    state.uri.queryParameters['tab'],
                  ),
                ),
              ),
            ),
            GoRoute(
              path: 'follows',
              parentNavigatorKey: _frameNavigatorKey,
              pageBuilder: (_, state) => AppPageTransitions.fadeSlide(
                state: state,
                child: FollowListView(
                  userId: state.pathParameters['id']!,
                  initial: state.uri.queryParameters['tab'] == 'following'
                      ? FollowListKind.following
                      : FollowListKind.followers,
                  // me=1: hồ sơ của mình, có thêm tab Đối tác (tab=partners mở sẵn)
                  showPartners:
                      state.uri.queryParameters['me'] == '1' ||
                      state.uri.queryParameters['tab'] == 'partners',
                  openPartners: state.uri.queryParameters['tab'] == 'partners',
                ),
              ),
            ),
          ],
        ),
        GoRoute(
          path: ProductDetailView.path,
          parentNavigatorKey: _frameNavigatorKey,
          pageBuilder: (_, state) => AppPageTransitions.fadeSlide<bool>(
            state: state,
            child: ListingRouteView(
              param: state.pathParameters['id']!,
              preview: state.extra is ListingModel
                  ? state.extra! as ListingModel
                  : null,
            ),
          ),
        ),
        // Tin đăng quanh vị trí người dùng (lối tắt "Gần bạn" ở trang chủ)
        GoRoute(
          path: '/nearby',
          parentNavigatorKey: _frameNavigatorKey,
          pageBuilder: (_, state) => AppPageTransitions.fadeSlide(
            state: state,
            child: const NearbyView(),
          ),
        ),
        // Tất cả tin Hot sale (tin ưu tiên), mở từ dải danh mục và mục Hot sale
        GoRoute(
          path: HotSaleView.path,
          parentNavigatorKey: _frameNavigatorKey,
          pageBuilder: (_, state) => AppPageTransitions.fadeSlide(
            state: state,
            child: const HotSaleView(),
          ),
        ),
        // Tin đã lưu, mở từ Tài khoản → Đã lưu
        GoRoute(
          path: SavedListingsView.path,
          parentNavigatorKey: _frameNavigatorKey,
          pageBuilder: (_, state) => AppPageTransitions.fadeSlide(
            state: state,
            child: const SavedListingsView(),
          ),
        ),
        // Tin vừa mở xem, mở từ Tài khoản → Xem gần đây
        GoRoute(
          path: SavedListingsView.recentPath,
          parentNavigatorKey: _frameNavigatorKey,
          pageBuilder: (_, state) => AppPageTransitions.fadeSlide(
            state: state,
            child: const SavedListingsView(recent: true),
          ),
        ),
        // Tin của một danh mục (id `all`: mọi danh mục); extra là CategoryModel
        // vừa bấm hoặc ListingFilter giữ lại khi bỏ lọc danh mục (tuỳ chọn)
        GoRoute(
          path: CategoryDetailView.path,
          parentNavigatorKey: _frameNavigatorKey,
          pageBuilder: (_, state) => AppPageTransitions.fadeSlide(
            state: state,
            child: CategoryDetailView(
              categoryId: state.pathParameters['id']!,
              subcategoryId: state.uri.queryParameters['sub'],
              fromSearch: state.uri.queryParameters['from'] == 'search',
              fromAll: state.uri.queryParameters['from'] == 'all',
              category: state.extra is CategoryModel
                  ? state.extra! as CategoryModel
                  : null,
              filter: state.extra is ListingFilter
                  ? state.extra! as ListingFilter
                  : null,
            ),
          ),
        ),
        // Tìm kiếm tin; q là từ khoá điền sẵn (tuỳ chọn)
        GoRoute(
          path: '/search',
          parentNavigatorKey: _frameNavigatorKey,
          pageBuilder: (_, state) => AppPageTransitions.fadeSlide(
            state: state,
            child: SearchView(
              initialQuery: state.uri.queryParameters['q'] ?? '',
            ),
          ),
        ),
        // Kết quả tìm kiếm; from=search khi mở từ trang tìm kiếm
        GoRoute(
          path: SearchResultsView.path,
          parentNavigatorKey: _frameNavigatorKey,
          pageBuilder: (_, state) => AppPageTransitions.fadeSlide(
            state: state,
            child: SearchResultsView(
              query: state.uri.queryParameters['q'] ?? '',
              fromSearch: state.uri.queryParameters['from'] == 'search',
            ),
          ),
        ),
        // Báo khi có hàng: quản lý thông báo của người dùng
        GoRoute(
          path: WantedAlertsView.path,
          parentNavigatorKey: _frameNavigatorKey,
          pageBuilder: (_, state) => AppPageTransitions.fadeSlide(
            state: state,
            child: const WantedAlertsView(),
          ),
        ),
        GoRoute(
          path: PlansView.path,
          parentNavigatorKey: _frameNavigatorKey,
          pageBuilder: (_, state) => AppPageTransitions.fadeSlide(
            state: state,
            child: const PlansView(),
          ),
        ),
        GoRoute(
          path: ProfessionalView.path,
          parentNavigatorKey: _frameNavigatorKey,
          pageBuilder: (_, state) => AppPageTransitions.fadeSlide(
            state: state,
            child: const ProfessionalView(),
          ),
        ),
        GoRoute(
          path: CreditWalletView.path,
          parentNavigatorKey: _frameNavigatorKey,
          pageBuilder: (_, state) => AppPageTransitions.fadeSlide(
            state: state,
            child: const CreditWalletView(),
          ),
        ),
        GoRoute(
          path: CreditTopupView.path,
          parentNavigatorKey: _frameNavigatorKey,
          pageBuilder: (_, state) => AppPageTransitions.fadeSlide(
            state: state,
            child: CreditTopupView(
              preselectId: state.uri.queryParameters['package'],
              need: int.tryParse(state.uri.queryParameters['need'] ?? ''),
              orderId: state.uri.queryParameters['order'],
              openPayment: state.uri.queryParameters['pay'] == '1',
            ),
          ),
        ),
        GoRoute(
          path: CreditBonusView.path,
          parentNavigatorKey: _frameNavigatorKey,
          pageBuilder: (_, state) => AppPageTransitions.fadeSlide(
            state: state,
            child: const CreditBonusView(),
          ),
        ),
        GoRoute(
          path: CreditHistoryView.path,
          parentNavigatorKey: _frameNavigatorKey,
          pageBuilder: (_, state) => AppPageTransitions.fadeSlide(
            state: state,
            child: const CreditHistoryView(),
          ),
        ),
        // Thông báo trong app (chuông ở trang chủ)
        GoRoute(
          path: NotificationsView.path,
          parentNavigatorKey: _frameNavigatorKey,
          pageBuilder: (_, state) => AppPageTransitions.fadeSlide(
            state: state,
            child: const NotificationsView(),
          ),
        ),
        // Tạo thông báo; q là món cần tìm điền sẵn, from=alerts khi mở từ trang
        // quản lý (tạo xong thì trả về WantedAlertItem)
        GoRoute(
          path: WantedAlertCreateView.path,
          parentNavigatorKey: _frameNavigatorKey,
          pageBuilder: (_, state) => AppPageTransitions.fadeSlide(
            state: state,
            child: WantedAlertCreateView(
              initialKeywords: state.uri.queryParameters['q'] ?? '',
              fromAlerts: state.uri.queryParameters['from'] == 'alerts',
            ),
          ),
        ),
        // Tin đã khớp một thông báo; extra là WantedAlertItem vừa bấm (tuỳ chọn)
        GoRoute(
          path: WantedAlertDetailView.path,
          parentNavigatorKey: _frameNavigatorKey,
          pageBuilder: (_, state) => AppPageTransitions.fadeSlide<bool>(
            state: state,
            child: WantedAlertDetailView(
              alertId: state.pathParameters['id']!,
              alert: state.extra is WantedAlertItem
                  ? state.extra! as WantedAlertItem
                  : null,
            ),
          ),
        ),
        // Đối Tác RoundStore: người bán có giấy phép kinh doanh đã duyệt,
        // poster và sản phẩm của họ
        GoRoute(
          path: PartnersDirectoryView.path,
          parentNavigatorKey: _frameNavigatorKey,
          pageBuilder: (_, state) => AppPageTransitions.fadeSlide(
            state: state,
            child: const PartnersDirectoryView(),
          ),
        ),
        // Hồ sơ Đối tác của mình: gửi giấy phép kinh doanh, sửa chính sách
        GoRoute(
          path: PartnerProgramView.path,
          parentNavigatorKey: _frameNavigatorKey,
          pageBuilder: (_, state) => AppPageTransitions.fadeSlide(
            state: state,
            child: const PartnerProgramView(),
          ),
        ),
        // Poster quảng cáo của Đối tác (trang Đối tác, menu tài khoản)
        GoRoute(
          path: PartnerPostersView.path,
          parentNavigatorKey: _frameNavigatorKey,
          pageBuilder: (_, state) => AppPageTransitions.fadeSlide(
            state: state,
            child: const PartnerPostersView(),
          ),
        ),
        // Tạo / sửa poster; thiếu extra (VD mở lại từ link) thì về trang quản lý
        GoRoute(
          path: PosterEditorView.path,
          parentNavigatorKey: _frameNavigatorKey,
          redirect: (_, state) =>
              state.extra is PosterEditorArgs ? null : PartnerPostersView.path,
          pageBuilder: (_, state) => AppPageTransitions.fadeSlide<bool>(
            state: state,
            child: PosterEditorView(args: state.extra! as PosterEditorArgs),
          ),
        ),
        // Trang Đang theo dõi (lối tắt ở trang chủ)
        GoRoute(
          path: FollowingHubView.path,
          parentNavigatorKey: _frameNavigatorKey,
          pageBuilder: (_, state) => AppPageTransitions.fadeSlide(
            state: state,
            child: const FollowingHubView(),
          ),
        ),
        // Đối tác đang theo dõi và tin mới của họ
        GoRoute(
          path: FollowedPartnersView.path,
          parentNavigatorKey: _frameNavigatorKey,
          pageBuilder: (_, state) => AppPageTransitions.fadeSlide(
            state: state,
            child: const FollowedPartnersView(),
          ),
        ),
        // Thống kê của người bán (nút Thống kê ở menu xoè)
        GoRoute(
          path: InsightsView.path,
          parentNavigatorKey: _frameNavigatorKey,
          pageBuilder: (_, state) => AppPageTransitions.fadeSlide(
            state: state,
            child: const InsightsView(),
          ),
        ),
        // Trang Boost của tôi: tin đang quảng bá, sắp hết hạn, chưa quảng bá
        GoRoute(
          path: PromotionHubView.path,
          parentNavigatorKey: _frameNavigatorKey,
          pageBuilder: (_, state) => AppPageTransitions.fadeSlide(
            state: state,
            child: const PromotionHubView(),
          ),
        ),
        // Quảng bá một tin của tôi: đẩy tin 24 giờ, Hot sale 1/3/7 ngày bằng xu.
        // Đóng trang trả về true khi đã đẩy / mua.
        GoRoute(
          path: BoostListingView.path,
          parentNavigatorKey: _frameNavigatorKey,
          pageBuilder: (_, state) => AppPageTransitions.fadeSlide<bool>(
            state: state,
            child: BoostListingView(listingId: state.pathParameters['id']!),
          ),
        ),
      ],
    ),
  ],
);

bool _desktopWidth(BuildContext context) {
  final size = MediaQuery.maybeSizeOf(context);
  if (size != null) return AppDimesions.isDesktopWidth(size.width);
  final view = View.maybeOf(context);
  return view != null &&
      AppDimesions.isDesktopWidth(
        view.physicalSize.width / view.devicePixelRatio,
      );
}

bool _loginDialogOpen = false;

/// Mở hộp đăng nhập trên trang đang xem; đăng nhập xong mở [target] nếu đó là
/// trang khác (VD bấm "Tin nhắn" khi chưa đăng nhập)
Future<void> _loginInDialog(
  AuthBloc authBloc,
  GoRouter router,
  String current,
  String target,
) async {
  final context = _rootNavigatorKey.currentContext;
  if (_loginDialogOpen || context == null) return;
  _loginDialogOpen = true;
  try {
    await showLoginDialog(context);
  } finally {
    _loginDialogOpen = false;
  }
  if (authBloc.state is AuthAuthenticated && target != current) {
    router.go(target);
  }
}
