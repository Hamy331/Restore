import 'package:flutter/material.dart';
import 'package:flutter_bloc/flutter_bloc.dart';
import 'package:go_router/go_router.dart';
import 'package:restore/core/blocs/language/language_bloc.dart';
import 'package:restore/core/blocs/language/language_event.dart';
import 'package:restore/core/constants/app_colors.dart';
import 'package:restore/core/constants/app_dimesions.dart';
import 'package:restore/core/constants/app_icons.dart';
import 'package:restore/core/constants/app_images.dart' show AppImages;
import 'package:restore/core/theme/app_header_palette.dart';
import 'package:restore/l10n/app_localizations.dart';
import 'package:restore/modules/policies/views/legal_view.dart';
import 'package:restore/modules/policies/views/policies_view.dart';

/// Chân trang web desktop: nền trắng trải hết màn hình, nội dung 1200px
/// ở giữa (logo kèm mạng xã hội, liên kết hỗ trợ, chính sách, thanh toán;
/// thanh dưới cùng có điều khoản và nút đổi ngôn ngữ).
class DesktopFooter extends StatelessWidget {
  const DesktopFooter({super.key});

  @override
  Widget build(BuildContext context) {
    final l10n = AppLocalizations.of(context)!;
    final l = AppLocalizations.of(context)!;

    Widget column(String title, List<Widget> children) => Expanded(
      child: Column(
        crossAxisAlignment: CrossAxisAlignment.start,
        children: [
          Text(
            title.toUpperCase(),
            style: const TextStyle(
              fontSize: 12.5,
              fontWeight: FontWeight.w700,
              letterSpacing: .4,
              color: AppColors.textPrimary,
            ),
          ),
          const SizedBox(height: 14),
          ...children,
        ],
      ),
    );

    Widget link(String label, {String? path, IconData? icon}) => Padding(
      padding: const EdgeInsets.only(bottom: 9),
      child: InkWell(
        onTap: path == null ? null : () => context.push(path),
        child: Row(
          mainAxisSize: MainAxisSize.min,
          children: [
            if (icon != null) ...[
              Icon(icon, size: 15, color: AppColors.textSecondary),
              const SizedBox(width: 7),
            ],
            Flexible(
              child: Text(
                label,
                style: const TextStyle(
                  fontSize: 13,
                  color: AppColors.textSecondary,
                ),
              ),
            ),
          ],
        ),
      ),
    );

    Widget chip(Widget child) => Container(
      width: 72,
      height: 36,
      alignment: Alignment.center,
      padding: const EdgeInsets.all(6),
      decoration: BoxDecoration(
        color: AppColors.surface,
        border: Border.all(color: AppColors.border),
        borderRadius: BorderRadius.circular(8),
      ),
      child: child,
    );

    const chipText = TextStyle(
      fontSize: 11,
      fontWeight: FontWeight.w600,
      color: AppColors.textPrimary,
    );
    const bottom = TextStyle(fontSize: 12.5, color: AppColors.textSecondary);

    return DecoratedBox(
      decoration: const BoxDecoration(
        color: AppColors.surface,
        border: Border(
          top: BorderSide(color: AppHeaderPalette.desktopBar, width: 3),
        ),
      ),
      child: Center(
        child: ConstrainedBox(
          constraints: const BoxConstraints(
            maxWidth: AppDimesions.desktopContentWidth,
          ),
          child: Padding(
            padding: const EdgeInsets.symmetric(horizontal: 24),
            child: Column(
              children: [
                const SizedBox(height: 36),
                Row(
                  crossAxisAlignment: CrossAxisAlignment.start,
                  children: [
                    Expanded(
                      flex: 2,
                      child: Column(
                        crossAxisAlignment: CrossAxisAlignment.start,
                        children: [
                          Row(
                            children: [
                              SizedBox(
                                width: 32,
                                height: 32,
                                child: Image.asset(AppImages.appLogos.appLogo),
                              ),
                              const SizedBox(width: 8),
                              const Text(
                                'RoundStore',
                                style: TextStyle(
                                  fontSize: 17,
                                  fontWeight: FontWeight.w700,
                                  color: AppColors.textPrimary,
                                ),
                              ),
                            ],
                          ),
                          const SizedBox(height: 10),
                          Text(
                            l.footerTagline,
                            style: const TextStyle(
                              fontSize: 13,
                              height: 1.4,
                              color: AppColors.textSecondary,
                            ),
                          ),
                          const SizedBox(height: 14),
                          // Chưa có trang mạng xã hội thật: nút chỉ để hiển thị
                          const Row(
                            children: [
                              _SocialButton(AppIcons.globe, 'Website'),
                              SizedBox(width: 8),
                              _SocialButton(AppIcons.camera, 'Instagram'),
                              SizedBox(width: 8),
                              _SocialButton(AppIcons.chat, 'Zalo OA'),
                            ],
                          ),
                        ],
                      ),
                    ),
                    const SizedBox(width: 24),
                    column(l.footerCustomerService, [
                      link(l.commonHelpCentre, path: '/support'),
                      link(l.footerSendRequest, path: '/support'),
                      link(
                        l.footerTradingSafely,
                        path: PoliciesView.sectionPath('safety'),
                      ),
                    ]),
                    column(l.footerPolicies, [
                      link(l.accPolicies, path: PoliciesView.path),
                      link(
                        l.footerOfferRules,
                        path: PoliciesView.sectionPath('offers'),
                      ),
                      link(
                        l.footerReviewPolicy,
                        path: PoliciesView.sectionPath('reviews'),
                      ),
                      link(
                        l.footerReporting,
                        path: PoliciesView.sectionPath('reports'),
                      ),
                    ]),
                    column(l.footerAboutRoundstore, [
                      link(l.footerMembership, path: '/plans'),
                      link(l10n.homeQuickPartners, path: '/partners'),
                      link(l10n.hotSaleTitle, path: '/hot-sale'),
                      link(l10n.homeQuickWanted, path: '/wanted-alerts'),
                    ]),
                    column(l.footerPayment, [
                      Wrap(
                        spacing: 8,
                        runSpacing: 8,
                        children: [
                          chip(Image.asset(AppImages.appLogos.vietQr)),
                          chip(Text(l.footerCoins, style: chipText)),
                        ],
                      ),
                      const SizedBox(height: 10),
                      Text(
                        l.footerPaymentNote,
                        style: const TextStyle(
                          fontSize: 12.5,
                          height: 1.4,
                          color: AppColors.textSecondary,
                        ),
                      ),
                    ]),
                  ],
                ),
                const SizedBox(height: 28),
                const Divider(height: 1, color: AppColors.border),
                Padding(
                  padding: const EdgeInsets.symmetric(vertical: 18),
                  child: Row(
                    children: [
                      // Expanded + Wrap: khung hẹp thì các link xuống dòng thay vì tràn
                      Expanded(
                        child: Wrap(
                          spacing: 6,
                          runSpacing: 4,
                          crossAxisAlignment: WrapCrossAlignment.center,
                          children: [
                            Text('© 2026 RoundStore', style: bottom),
                            for (final (label, path) in [
                              (
                                l.legalTermsTitle,
                                LegalView.location(LegalDocumentId.terms),
                              ),
                              (
                                l.legalPrivacyTitle,
                                LegalView.location(LegalDocumentId.privacy),
                              ),
                              (l.accPolicies, PoliciesView.path),
                            ]) ...[
                              Text('·', style: bottom),
                              InkWell(
                                onTap: () => context.push(path),
                                child: Text(label, style: bottom),
                              ),
                            ],
                          ],
                        ),
                      ),
                      const SizedBox(width: 16),
                      const _LanguageToggle(),
                    ],
                  ),
                ),
              ],
            ),
          ),
        ),
      ),
    );
  }
}

class _SocialButton extends StatelessWidget {
  const _SocialButton(this.icon, this.label);
  final IconData icon;
  final String label;

  @override
  Widget build(BuildContext context) => Tooltip(
    message: label,
    child: Container(
      width: 34,
      height: 34,
      decoration: BoxDecoration(
        color: AppColors.fill,
        borderRadius: BorderRadius.circular(10),
      ),
      child: Icon(icon, size: 17, color: AppColors.textSecondary),
    ),
  );
}

/// Đổi ngôn ngữ ngay ở chân trang: Tiếng Việt | English
class _LanguageToggle extends StatelessWidget {
  const _LanguageToggle();

  @override
  Widget build(BuildContext context) {
    final current = Localizations.localeOf(context).languageCode;
    Widget option(String code, String label) {
      final selected = current == code;
      return InkWell(
        key: ValueKey('footer-language-$code'),
        borderRadius: BorderRadius.circular(6),
        onTap: selected
            ? null
            : () => context.read<LanguageBloc>().add(
                ChangeLanguage(Locale(code)),
              ),
        child: Padding(
          padding: const EdgeInsets.symmetric(horizontal: 6, vertical: 2),
          child: Text(
            label,
            style: TextStyle(
              fontSize: 12.5,
              fontWeight: selected ? FontWeight.w600 : FontWeight.w400,
              color: selected
                  ? AppColors.actionPrimaryDark
                  : AppColors.textSecondary,
            ),
          ),
        ),
      );
    }

    return Row(
      mainAxisSize: MainAxisSize.min,
      children: [
        const Icon(AppIcons.globe, size: 15, color: AppColors.textSecondary),
        const SizedBox(width: 4),
        option('vi', 'Tiếng Việt'),
        const Text('|', style: TextStyle(color: AppColors.border)),
        option('en', 'English'),
      ],
    );
  }
}
