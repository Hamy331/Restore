import 'package:flutter/material.dart';
import 'package:flutter_bloc/flutter_bloc.dart';
import 'package:go_router/go_router.dart';
import 'package:image_picker/image_picker.dart';
import 'package:intl/intl.dart';
import 'package:restore/core/constants/app_colors.dart';
import 'package:restore/core/constants/app_icons.dart';
import 'package:restore/core/utils/helpers/t_snackbar_helper.dart';
import 'package:restore/l10n/app_localizations.dart';
import 'package:restore/modules/partner_posters/views/partner_posters/partner_posters_view.dart';
import 'package:restore/modules/partners/views/partners_directory/partners_directory_view.dart';
import 'package:restore/modules/professional/models/professional.dart';
import 'package:restore/modules/plans/views/plans/plans_view.dart';
import 'package:restore/modules/professional/views/professional/professional_view.dart';
import 'package:restore/services/media_picker_service.dart';
import 'package:restore/shared/widgets/app_action_buttons.dart';
import 'package:restore/shared/widgets/app_choice_chips.dart';
import 'package:restore/shared/widgets/app_dropdown_menu.dart';
import 'package:restore/shared/widgets/app_option_sheet.dart';
import 'package:restore/shared/widgets/app_labeled_text_field.dart';
import 'package:restore/shared/widgets/app_load_error_view.dart';
import 'package:restore/shared/widgets/app_page_header.dart';
import 'package:restore/shared/widgets/glass/app_glass_background.dart';
import 'package:restore/shared/widgets/glass/app_glass_container.dart';
import 'package:restore/shared/widgets/listing/listing_partner_badge.dart';
import 'package:restore/shared/widgets/loading/app_loading_indicator.dart';
import 'package:restore/shared/widgets/loading/app_pull_to_refresh.dart';

import '../../bloc/partner_program/partner_program_cubit.dart';
import '../../models/my_partner.dart';

/// Các bước của trang Đối tác:
/// Đ1 điều kiện → Đ2 quyền lợi → Đ3 giấy tờ → Đ4 chính sách và cam kết
/// → Đ5 đã gửi → Đ6 kết quả. [manage] là chỗ sửa chính sách của Đối tác.
enum PartnerStep {
  requirements,
  benefits,
  documents,
  policy,
  sent,
  result,
  manage,
}

/// Bước mở đầu theo trạng thái hồ sơ (mở từ menu hoặc từ thông báo duyệt / từ chối)
PartnerStep partnerStepFor(MyPartner partner) => switch (partner.state) {
  PartnerState.pending => PartnerStep.sent,
  PartnerState.approved || PartnerState.rejected => PartnerStep.result,
  PartnerState.suspended => PartnerStep.manage,
  PartnerState.none || PartnerState.expired => PartnerStep.requirements,
};

/// Hạn dự kiến có kết quả: 2 ngày làm việc sau khi gửi
DateTime partnerReviewDeadline(DateTime submittedAt) {
  var day = DateTime(submittedAt.year, submittedAt.month, submittedAt.day);
  var count = 0;
  while (count < 2) {
    day = day.add(const Duration(days: 1));
    if (day.weekday <= DateTime.friday) count++;
  }
  return day.add(const Duration(days: 1));
}

class PartnerProgramMobileView extends StatefulWidget {
  const PartnerProgramMobileView({super.key, this.picker});

  final MediaPickerService? picker;

  @override
  State<PartnerProgramMobileView> createState() =>
      _PartnerProgramMobileViewState();
}

class _PartnerProgramMobileViewState extends State<PartnerProgramMobileView> {
  final _name = TextEditingController();
  final _taxCode = TextEditingController();
  bool _filled = false;
  PartnerStep? _step;

  @override
  void dispose() {
    _name.dispose();
    _taxCode.dispose();
    super.dispose();
  }

  PartnerStep _current(MyPartner partner) => _step ?? partnerStepFor(partner);

  void _go(PartnerStep step) => setState(() => _step = step);

  void _close() => context.canPop() ? context.pop() : context.go('/account');

  /// Bước trước trong trang; null nếu nút quay lại phải rời trang
  PartnerStep? _previous(MyPartner? partner) =>
      switch (partner == null ? null : _current(partner)) {
        PartnerStep.benefits => PartnerStep.requirements,
        PartnerStep.documents => PartnerStep.benefits,
        PartnerStep.policy => PartnerStep.documents,
        PartnerStep.manage when partner!.state == PartnerState.approved =>
          PartnerStep.result,
        _ => null,
      };

  void _back(MyPartner? partner) {
    final previous = _previous(partner);
    if (previous == null ||
        context.read<PartnerProgramCubit>().state.submitting) {
      return _close();
    }
    _go(previous);
  }

  String _date(DateTime value) =>
      DateFormat('dd/MM/yyyy').format(value.toLocal());

  String _error(AppLocalizations l, String code) => switch (code) {
    'PROFESSIONAL_REQUIRED' => l.partnerErrProfessional,
    'PARTNER_PENDING' => l.partnerErrPending,
    'PARTNER_ALREADY' => l.partnerErrAlready,
    'PARTNER_REQUIRED' => l.partnerErrRequired,
    'INVALID_IMAGE_URL' => l.partnerErrDocuments,
    'TERMS_NOT_ACCEPTED' => l.partnerTermsRequired,
    'VALIDATION_ERROR' => l.partnerErrInvalid,
    _ => l.partnerErrGeneric,
  };

  Future<void> _openPlans() async {
    final cubit = context.read<PartnerProgramCubit>();
    await context.push(PlansView.path);
    if (mounted && !cubit.isClosed) await cubit.load();
  }

  Future<void> _openProfessional() async {
    final cubit = context.read<PartnerProgramCubit>();
    await context.push(ProfessionalView.path);
    if (mounted && !cubit.isClosed) await cubit.load();
  }

  Future<void> _addDocument() async {
    final cubit = context.read<PartnerProgramCubit>();
    final l = AppLocalizations.of(context)!;
    try {
      final paths = await (widget.picker ?? MediaPickerService()).pickImages(
        source: MediaSource.gallery,
        limit: 1,
      );
      if (paths.isEmpty) return;
      final bytes = await XFile(paths.first).readAsBytes();
      final ok = await cubit.addDocument(bytes);
      if (!ok && mounted) {
        TSnackBarHelper.showError(context, message: l.partnerErrDocuments);
      }
    } catch (_) {
      if (mounted) {
        TSnackBarHelper.showError(context, message: l.partnerErrDocuments);
      }
    }
  }

  /// Bước 1 xong khi tên, mã số thuế và ảnh giấy phép đều hợp lệ
  void _continueToPolicy() {
    final cubit = context.read<PartnerProgramCubit>();
    final state = cubit.state;
    if (state.nameValid && state.taxCodeValid && state.documentsValid) {
      _go(PartnerStep.policy);
    } else {
      cubit.showErrors();
    }
  }

  Future<void> _submit() async {
    final l = AppLocalizations.of(context)!;
    final error = await context.read<PartnerProgramCubit>().submit();
    if (!mounted) return;
    if (error == null) {
      _go(PartnerStep.sent);
    } else if (error != 'INVALID') {
      TSnackBarHelper.showError(context, message: _error(l, error));
    }
  }

  Future<void> _savePolicy() async {
    final l = AppLocalizations.of(context)!;
    final error = await context.read<PartnerProgramCubit>().savePolicy();
    if (!mounted) return;
    if (error == null) {
      TSnackBarHelper.showSuccess(context, message: l.partnerPolicySaved);
    } else {
      TSnackBarHelper.showError(context, message: _error(l, error));
    }
  }

  @override
  Widget build(BuildContext context) {
    final l = AppLocalizations.of(context)!;
    return Scaffold(
      backgroundColor: Colors.transparent,
      body: AppGlassBackground(
        child: SafeArea(
          bottom: false,
          child: BlocConsumer<PartnerProgramCubit, PartnerProgramState>(
            listenWhen: (a, b) => a.partner != b.partner,
            listener: (context, state) {
              // Điền sẵn ô nhập từ hồ sơ cũ một lần
              if (_filled || state.partner == null) return;
              _filled = true;
              _name.text = state.businessName;
              _taxCode.text = state.taxCode;
            },
            builder: (context, state) {
              final cubit = context.read<PartnerProgramCubit>();
              final partner = state.partner;
              final step = partner == null ? null : _current(partner);
              final form =
                  step == PartnerStep.documents || step == PartnerStep.policy;
              final Widget body;
              if (partner == null) {
                body = state.status == PartnerProgramStatus.failure
                    ? AppLoadErrorView(
                        title: l.partnerLoadError,
                        onRetry: cubit.load,
                      )
                    : const Center(child: AppLoadingIndicator());
              } else {
                body = AppPullToRefresh(
                  onRefresh: cubit.load,
                  child: ListView(
                    key: const ValueKey('partner-program-list'),
                    padding: const EdgeInsets.fromLTRB(16, 12, 16, 32),
                    children: [
                      Center(
                        child: ConstrainedBox(
                          constraints: const BoxConstraints(maxWidth: 560),
                          child: AppGlassContainer(
                            padding: const EdgeInsets.all(20),
                            child: _content(context, state, partner, step!),
                          ),
                        ),
                      ),
                    ],
                  ),
                );
              }
              return Column(
                children: [
                  AppPageTitleRow(
                    title: form
                        ? l.partnerApplicationTitle
                        : l.partnerProgramTitle,
                    onBack: () => _back(partner),
                    forceBack: _previous(partner) != null,
                    trailing: form
                        ? Text(
                            l.partnerStepOf(
                              step == PartnerStep.documents ? 1 : 2,
                              2,
                            ),
                            style: const TextStyle(
                              fontSize: 12.5,
                              color: AppColors.textSecondary,
                            ),
                          )
                        : null,
                  ),
                  if (form)
                    Padding(
                      padding: const EdgeInsets.symmetric(horizontal: 16),
                      child: LinearProgressIndicator(
                        key: const ValueKey('partner-progress'),
                        value: step == PartnerStep.documents ? 0.5 : 1,
                        minHeight: 3,
                        color: AppColors.actionPrimary,
                        backgroundColor: AppColors.border,
                      ),
                    ),
                  Expanded(child: body),
                ],
              );
            },
          ),
        ),
      ),
    );
  }

  Widget _content(
    BuildContext context,
    PartnerProgramState state,
    MyPartner partner,
    PartnerStep step,
  ) => switch (step) {
    PartnerStep.requirements => _requirements(context, partner),
    PartnerStep.benefits => _benefits(context),
    PartnerStep.documents => _ApplicationDocuments(
      name: _name,
      taxCode: _taxCode,
      onAddDocument: _addDocument,
      onContinue: _continueToPolicy,
    ),
    PartnerStep.policy => _ApplicationPolicy(onSubmit: _submit),
    PartnerStep.sent => _sent(context, partner),
    PartnerStep.result => _result(context, partner),
    PartnerStep.manage => _manage(context, partner),
  };

  Widget _requirements(BuildContext context, MyPartner partner) {
    final l = AppLocalizations.of(context)!;
    final professional = partner.professional;
    final active =
        professional.statusAt(DateTime.now()) == ProfessionalStatus.active;
    return Column(
      key: const ValueKey('partner-step-requirements'),
      crossAxisAlignment: CrossAxisAlignment.stretch,
      children: [
        Text(l.partnerBecomeTitle, style: _titleStyle),
        const SizedBox(height: 16),
        const _PartnerIllustration(),
        if (partner.state == PartnerState.expired) ...[
          const SizedBox(height: 16),
          _Notice(text: l.partnerExpiredBody),
        ],
        const SizedBox(height: 20),
        Text(l.partnerYouNeed, style: _headingStyle),
        const SizedBox(height: 12),
        _Requirement(
          met: active,
          text: l.partnerNeedProfessional,
          detail: active && professional.endsAt != null
              ? l.partnerProfessionalUntil(_date(professional.endsAt!))
              : l.partnerNeedProfessionalMissing,
        ),
        _Requirement(
          met: partner.businessActive,
          text: l.partnerNeedBusiness,
          detail: partner.businessActive && partner.businessEndsAt != null
              ? l.partnerProfessionalUntil(_date(partner.businessEndsAt!))
              : l.partnerNeedBusinessMissing,
        ),
        _Requirement(text: l.partnerNeedLicense),
        _Requirement(text: l.partnerNeedTaxCode),
        _Requirement(text: l.partnerNeedPolicy),
        const SizedBox(height: 16),
        if (!active)
          AppPrimaryActionButton(
            key: const ValueKey('partner-open-professional'),
            label: professional.status == ProfessionalStatus.expired
                ? l.professionalRenew
                : l.professionalActivate,
            icon: AppIcons.pro,
            onPressed: _openProfessional,
          )
        else
          AppPrimaryActionButton(
            key: const ValueKey('partner-see-benefits'),
            label: l.partnerSeeBenefits,
            onPressed: () => _go(PartnerStep.benefits),
          ),
      ],
    );
  }

  Widget _benefits(BuildContext context) {
    final l = AppLocalizations.of(context)!;
    return Column(
      key: const ValueKey('partner-step-benefits'),
      crossAxisAlignment: CrossAxisAlignment.stretch,
      children: [
        Text(l.partnerBenefitsTitle, style: _titleStyle),
        const SizedBox(height: 16),
        _Perk(
          icon: AppIcons.verified,
          title: l.partnerPerkBadgeTitle,
          body: l.partnerPerkBadgeBody,
        ),
        _Perk(
          icon: AppIcons.shield,
          title: l.partnerPerkPolicyTitle,
          body: l.partnerPerkPolicyBody,
        ),
        _Perk(
          icon: AppIcons.store,
          title: l.partnerPerkDirectoryTitle,
          body: l.partnerPerkDirectoryBody,
        ),
        _Perk(
          icon: AppIcons.image,
          title: l.partnerPerkPosterTitle,
          body: l.partnerPerkPosterBody,
        ),
        const SizedBox(height: 4),
        Container(
          padding: const EdgeInsets.all(12),
          decoration: BoxDecoration(
            color: AppColors.fill,
            borderRadius: BorderRadius.circular(12),
          ),
          child: Text(
            l.partnerFreeReview,
            style: const TextStyle(fontSize: 13, fontWeight: FontWeight.w500),
          ),
        ),
        const SizedBox(height: 16),
        AppPrimaryActionButton(
          key: const ValueKey('partner-start'),
          label: l.partnerStart,
          onPressed: () => _go(PartnerStep.documents),
        ),
      ],
    );
  }

  Widget _sent(BuildContext context, MyPartner partner) {
    final l = AppLocalizations.of(context)!;
    final submitted = partner.application?.submittedAt ?? DateTime.now();
    return Column(
      key: const ValueKey('partner-step-sent'),
      crossAxisAlignment: CrossAxisAlignment.stretch,
      children: [
        const _RoundIcon(icon: AppIcons.clock),
        const SizedBox(height: 14),
        Text(
          l.partnerSentTitle,
          textAlign: TextAlign.center,
          style: _titleStyle,
        ),
        const SizedBox(height: 6),
        Text(
          l.partnerSentBody,
          textAlign: TextAlign.center,
          style: const TextStyle(color: AppColors.textSecondary, height: 1.4),
        ),
        const SizedBox(height: 20),
        _TimelineItem(
          state: _Mark.done,
          title: l.partnerTimelineSent,
          detail: _date(submitted),
        ),
        _TimelineItem(
          state: _Mark.current,
          title: l.partnerTimelineReview,
          detail: l.partnerTimelineReviewBody,
        ),
        _TimelineItem(
          state: _Mark.todo,
          title: l.partnerTimelineResult,
          detail: l.partnerTimelineExpected(
            _date(partnerReviewDeadline(submitted.toLocal())),
          ),
          last: true,
        ),
        const SizedBox(height: 20),
        AppPrimaryActionButton(
          key: const ValueKey('partner-done'),
          label: l.professionalDone,
          onPressed: _close,
        ),
        const SizedBox(height: 10),
        AppSecondaryActionButton(
          key: const ValueKey('partner-view-application'),
          label: l.partnerViewApplication,
          onPressed: () => _go(PartnerStep.manage),
        ),
      ],
    );
  }

  Widget _result(BuildContext context, MyPartner partner) {
    final l = AppLocalizations.of(context)!;
    if (partner.state == PartnerState.rejected) {
      final note = partner.application?.rejectNote;
      return Column(
        key: const ValueKey('partner-state-rejected'),
        crossAxisAlignment: CrossAxisAlignment.stretch,
        children: [
          const _RoundIcon(icon: AppIcons.warning, color: AppColors.error),
          const SizedBox(height: 14),
          Text(
            l.partnerStateRejected,
            textAlign: TextAlign.center,
            style: _titleStyle,
          ),
          const SizedBox(height: 8),
          Text(
            note?.isNotEmpty == true
                ? l.partnerRejectedBody(note!)
                : l.partnerResubmitHint,
            textAlign: TextAlign.center,
            style: const TextStyle(color: AppColors.textSecondary, height: 1.4),
          ),
          const SizedBox(height: 20),
          AppPrimaryActionButton(
            key: const ValueKey('partner-resubmit'),
            label: l.partnerResubmit,
            onPressed: () => _go(PartnerStep.documents),
          ),
        ],
      );
    }
    return Column(
      key: const ValueKey('partner-state-approved'),
      crossAxisAlignment: CrossAxisAlignment.stretch,
      children: [
        const _RoundIcon(icon: AppIcons.shield, color: Color(0xFFE8590C)),
        const SizedBox(height: 14),
        Text(
          l.partnerStateApproved,
          textAlign: TextAlign.center,
          style: _titleStyle,
        ),
        const SizedBox(height: 20),
        Text(l.professionalStartWith, style: _headingStyle),
        const SizedBox(height: 8),
        _Shortcut(
          key: const ValueKey('partner-open-posters'),
          label: l.partnerStartPoster,
          onTap: () => context.push(PartnerPostersView.path),
        ),
        _Shortcut(
          label: l.partnerStartDirectory,
          onTap: () => context.push(PartnersDirectoryView.path),
        ),
        _Shortcut(
          key: const ValueKey('partner-edit-policy'),
          label: l.partnerStartPolicy,
          onTap: () => _go(PartnerStep.manage),
        ),
        const SizedBox(height: 16),
        AppPrimaryActionButton(
          key: const ValueKey('partner-done'),
          label: l.professionalDone,
          onPressed: _close,
        ),
      ],
    );
  }

  /// Chính sách của Đối tác (sửa được khi đã duyệt hoặc đang chờ duyệt)
  /// và trạng thái tạm ẩn khi tài khoản chuyên nghiệp hết hạn
  Widget _manage(BuildContext context, MyPartner partner) {
    final l = AppLocalizations.of(context)!;
    final application = partner.application;
    return Column(
      key: ValueKey('partner-state-${partner.state.name}'),
      crossAxisAlignment: CrossAxisAlignment.stretch,
      children: [
        Row(
          children: [
            if (partner.canEditPolicy) ...[
              const ListingPartnerBadge(),
              const SizedBox(width: 8),
            ],
            Expanded(
              child: Text(switch (partner.state) {
                PartnerState.approved => l.partnerStateApproved,
                PartnerState.pending => l.partnerStatePending,
                PartnerState.suspended => l.partnerStateSuspended,
                _ => l.partnerProgramTitle,
              }, style: _headingStyle),
            ),
          ],
        ),
        const SizedBox(height: 8),
        Text(switch (partner.state) {
          PartnerState.approved => l.partnerApprovedBody(
            _date(application?.approvedAt ?? DateTime.now()),
          ),
          PartnerState.pending => l.partnerPendingBody(
            _date(application?.submittedAt ?? DateTime.now()),
          ),
          PartnerState.suspended => l.partnerSuspendedBody(
            _date(partner.graceEndsAt ?? DateTime.now()),
          ),
          _ => l.partnerIntro,
        }, style: const TextStyle(height: 1.45)),
        if (application != null) ...[
          const SizedBox(height: 14),
          _Summary(application: application),
        ],
        if (partner.state == PartnerState.suspended &&
            !partner.professional.activeAt(DateTime.now())) ...[
          const SizedBox(height: 14),
          AppPrimaryActionButton(
            key: const ValueKey('partner-renew-professional'),
            label: l.professionalRenew,
            icon: AppIcons.wallet,
            onPressed: _openProfessional,
          ),
        ],
        if (partner.state == PartnerState.suspended &&
            !partner.businessActive) ...[
          const SizedBox(height: 14),
          AppPrimaryActionButton(
            key: const ValueKey('partner-open-plans'),
            label: l.plansTitle,
            icon: AppIcons.store,
            onPressed: _openPlans,
          ),
        ],
        if (partner.canEditPolicy) ...[
          const SizedBox(height: 20),
          _PolicyEditor(onSave: _savePolicy),
        ],
      ],
    );
  }
}

const _titleStyle = TextStyle(
  fontSize: 20,
  fontWeight: FontWeight.w700,
  color: AppColors.textPrimary,
);

const _headingStyle = TextStyle(
  fontSize: 15.5,
  fontWeight: FontWeight.w600,
  color: AppColors.textPrimary,
);

const _partnerOrange = Color(0xFFE8590C);

class _PartnerIllustration extends StatelessWidget {
  const _PartnerIllustration();

  @override
  Widget build(BuildContext context) => Container(
    height: 120,
    decoration: BoxDecoration(
      color: const Color(0xFFFFF4E6),
      borderRadius: BorderRadius.circular(16),
    ),
    alignment: Alignment.center,
    child: Container(
      width: 200,
      padding: const EdgeInsets.all(12),
      decoration: BoxDecoration(
        color: AppColors.surface,
        borderRadius: BorderRadius.circular(12),
        boxShadow: const [BoxShadow(color: Color(0x14000000), blurRadius: 12)],
      ),
      child: const Column(
        mainAxisSize: MainAxisSize.min,
        crossAxisAlignment: CrossAxisAlignment.start,
        children: [
          ListingPartnerBadge(),
          SizedBox(height: 8),
          Icon(AppIcons.shield, color: _partnerOrange, size: 28),
        ],
      ),
    ),
  );
}

class _Notice extends StatelessWidget {
  const _Notice({required this.text});
  final String text;

  @override
  Widget build(BuildContext context) => Container(
    padding: const EdgeInsets.all(12),
    decoration: BoxDecoration(
      color: AppColors.warningBg,
      borderRadius: BorderRadius.circular(12),
    ),
    child: Text(
      text,
      style: const TextStyle(fontSize: 13, color: AppColors.warning),
    ),
  );
}

/// Một điều kiện ở Đ1: tick xanh khi đã đủ, vòng cam khi còn phải chuẩn bị
class _Requirement extends StatelessWidget {
  const _Requirement({required this.text, this.met = false, this.detail});
  final String text;
  final bool met;
  final String? detail;

  @override
  Widget build(BuildContext context) => Padding(
    padding: const EdgeInsets.only(bottom: 12),
    child: Row(
      crossAxisAlignment: CrossAxisAlignment.start,
      children: [
        Icon(
          met ? AppIcons.checkCircleActive : AppIcons.checkCircle,
          size: 22,
          color: met ? AppColors.success : _partnerOrange,
        ),
        const SizedBox(width: 10),
        Expanded(
          child: Column(
            crossAxisAlignment: CrossAxisAlignment.start,
            children: [
              Text(text, style: const TextStyle(height: 1.35)),
              if (detail != null) ...[
                const SizedBox(height: 2),
                Text(
                  detail!,
                  style: TextStyle(
                    fontSize: 12.5,
                    color: met ? AppColors.success : AppColors.error,
                  ),
                ),
              ],
            ],
          ),
        ),
      ],
    ),
  );
}

class _Perk extends StatelessWidget {
  const _Perk({required this.icon, required this.title, required this.body});
  final IconData icon;
  final String title;
  final String body;

  @override
  Widget build(BuildContext context) => Padding(
    padding: const EdgeInsets.only(bottom: 16),
    child: Row(
      crossAxisAlignment: CrossAxisAlignment.start,
      children: [
        Container(
          width: 38,
          height: 38,
          decoration: BoxDecoration(
            color: const Color(0xFFFFF4E6),
            borderRadius: BorderRadius.circular(12),
          ),
          child: Icon(icon, size: 19, color: _partnerOrange),
        ),
        const SizedBox(width: 12),
        Expanded(
          child: Column(
            crossAxisAlignment: CrossAxisAlignment.start,
            children: [
              Text(title, style: const TextStyle(fontWeight: FontWeight.w600)),
              const SizedBox(height: 3),
              Text(
                body,
                style: const TextStyle(
                  fontSize: 13,
                  height: 1.4,
                  color: AppColors.textSecondary,
                ),
              ),
            ],
          ),
        ),
      ],
    ),
  );
}

class _RoundIcon extends StatelessWidget {
  const _RoundIcon({required this.icon, this.color = AppColors.actionPrimary});
  final IconData icon;
  final Color color;

  @override
  Widget build(BuildContext context) => Center(
    child: Container(
      width: 68,
      height: 68,
      decoration: BoxDecoration(
        color: color.withValues(alpha: 0.1),
        shape: BoxShape.circle,
      ),
      child: Icon(icon, size: 32, color: color),
    ),
  );
}

enum _Mark { done, current, todo }

class _TimelineItem extends StatelessWidget {
  const _TimelineItem({
    required this.state,
    required this.title,
    required this.detail,
    this.last = false,
  });
  final _Mark state;
  final String title;
  final String detail;
  final bool last;

  @override
  Widget build(BuildContext context) {
    final color = switch (state) {
      _Mark.done => AppColors.success,
      _Mark.current => AppColors.actionPrimary,
      _Mark.todo => AppColors.border,
    };
    return IntrinsicHeight(
      child: Row(
        crossAxisAlignment: CrossAxisAlignment.stretch,
        children: [
          Column(
            children: [
              Icon(
                state == _Mark.done
                    ? AppIcons.checkCircleActive
                    : AppIcons.checkCircle,
                size: 20,
                color: color,
              ),
              if (!last)
                Expanded(child: Container(width: 2, color: AppColors.border)),
            ],
          ),
          const SizedBox(width: 10),
          Expanded(
            child: Padding(
              padding: EdgeInsets.only(bottom: last ? 0 : 14),
              child: Column(
                crossAxisAlignment: CrossAxisAlignment.start,
                children: [
                  Text(
                    title,
                    style: TextStyle(
                      fontWeight: state == _Mark.current
                          ? FontWeight.w600
                          : FontWeight.w500,
                      color: state == _Mark.todo
                          ? AppColors.textSecondary
                          : AppColors.textPrimary,
                    ),
                  ),
                  Text(
                    detail,
                    style: const TextStyle(
                      fontSize: 12.5,
                      color: AppColors.textSecondary,
                    ),
                  ),
                ],
              ),
            ),
          ),
        ],
      ),
    );
  }
}

class _Shortcut extends StatelessWidget {
  const _Shortcut({super.key, required this.label, required this.onTap});
  final String label;
  final VoidCallback onTap;

  @override
  Widget build(BuildContext context) => Padding(
    padding: const EdgeInsets.only(bottom: 8),
    child: Material(
      color: AppColors.surface,
      shape: RoundedRectangleBorder(
        borderRadius: BorderRadius.circular(12),
        side: const BorderSide(color: AppColors.border),
      ),
      child: ListTile(
        dense: true,
        title: Text(label),
        trailing: const Icon(AppIcons.chevronRight, size: 18),
        onTap: onTap,
      ),
    ),
  );
}

/// Hồ sơ đã gửi (chỉ xem): tên, mã số thuế, số ảnh giấy phép, chính sách
class _Summary extends StatelessWidget {
  const _Summary({required this.application});
  final PartnerApplication application;

  @override
  Widget build(BuildContext context) {
    final l = AppLocalizations.of(context)!;
    Widget row(String label, String value) => Padding(
      padding: const EdgeInsets.symmetric(vertical: 4),
      child: Row(
        crossAxisAlignment: CrossAxisAlignment.start,
        children: [
          Expanded(
            child: Text(
              label,
              style: const TextStyle(color: AppColors.textSecondary),
            ),
          ),
          const SizedBox(width: 12),
          Flexible(child: Text(value, textAlign: TextAlign.end)),
        ],
      ),
    );
    return Container(
      key: const ValueKey('partner-application-summary'),
      padding: const EdgeInsets.all(12),
      decoration: BoxDecoration(
        borderRadius: BorderRadius.circular(12),
        border: Border.all(color: AppColors.border),
      ),
      child: Column(
        children: [
          row(l.partnerBusinessName, application.businessName),
          row(l.partnerTaxCode, application.taxCode),
          row(l.partnerDocuments, '${application.documentUrls.length}'),
          row(l.partnerPolicyTitle, application.policy.label),
        ],
      ),
    );
  }
}

/// Bảo hành (3-36 tháng) và đổi trả (7 / 15 / 30 ngày), kèm ô xem trước
class _PolicyFields extends StatelessWidget {
  const _PolicyFields();

  @override
  Widget build(BuildContext context) {
    final l = AppLocalizations.of(context)!;
    final state = context.watch<PartnerProgramCubit>().state;
    final cubit = context.read<PartnerProgramCubit>();
    final partner = state.partner!;
    return Column(
      crossAxisAlignment: CrossAxisAlignment.stretch,
      children: [
        AppDropdownField<int>(
          key: const ValueKey('partner-warranty'),
          label: l.partnerWarrantyLabel,
          value: state.warrantyMonths,
          options: [
            for (
              var months = partner.warrantyMinMonths;
              months <= partner.warrantyMaxMonths;
              months++
            )
              AppSheetOption(months, l.profMonths(months)),
          ],
          onChanged: state.submitting ? null : cubit.setWarranty,
        ),
        const SizedBox(height: 14),
        Text(
          l.partnerReturnLabel,
          style: const TextStyle(fontSize: 13, color: AppColors.textSecondary),
        ),
        const SizedBox(height: 8),
        AppChoiceChips<int>(
          key: const ValueKey('partner-return-days'),
          alignment: WrapAlignment.start,
          items: [
            for (final days in partner.returnDayOptions)
              AppChoiceItem(days, l.partnerReturnDays(days)),
          ],
          selected: state.returnDays,
          onSelected: cubit.setReturnDays,
        ),
        const SizedBox(height: 12),
        Text(
          l.partnerPreviewLabel,
          style: const TextStyle(
            fontSize: 12.5,
            color: AppColors.textSecondary,
          ),
        ),
        const SizedBox(height: 6),
        Container(
          key: const ValueKey('partner-policy-preview'),
          padding: const EdgeInsets.all(12),
          decoration: BoxDecoration(
            borderRadius: BorderRadius.circular(12),
            border: Border.all(color: AppColors.border),
          ),
          child: Column(
            crossAxisAlignment: CrossAxisAlignment.start,
            children: [
              Row(
                children: [
                  const Icon(
                    AppIcons.shield,
                    size: 16,
                    color: AppColors.success,
                  ),
                  const SizedBox(width: 8),
                  Expanded(
                    child: Text(
                      state.policy.label,
                      style: const TextStyle(fontWeight: FontWeight.w600),
                    ),
                  ),
                ],
              ),
              const SizedBox(height: 6),
              Row(
                children: [
                  const Icon(
                    AppIcons.help,
                    size: 16,
                    color: AppColors.actionPrimary,
                  ),
                  const SizedBox(width: 8),
                  Expanded(
                    child: Text(
                      l.partnerPreviewSupport,
                      style: const TextStyle(fontSize: 13),
                    ),
                  ),
                ],
              ),
            ],
          ),
        ),
      ],
    );
  }
}

class _PolicyEditor extends StatelessWidget {
  const _PolicyEditor({required this.onSave});

  final VoidCallback onSave;

  @override
  Widget build(BuildContext context) {
    final l = AppLocalizations.of(context)!;
    final state = context.watch<PartnerProgramCubit>().state;
    return Column(
      key: const ValueKey('partner-policy-card'),
      crossAxisAlignment: CrossAxisAlignment.stretch,
      children: [
        Text(l.partnerPolicyTitle, style: _headingStyle),
        const SizedBox(height: 6),
        Text(l.partnerPolicyHint),
        const SizedBox(height: 16),
        const _PolicyFields(),
        const SizedBox(height: 16),
        AppPrimaryActionButton(
          key: const ValueKey('partner-policy-save'),
          label: l.partnerPolicySave,
          icon: AppIcons.check,
          isLoading: state.submitting,
          onPressed: state.submitting || !state.policyChanged ? null : onSave,
        ),
      ],
    );
  }
}

/// Đ3 · Bước 1/2: tên doanh nghiệp, mã số thuế, ảnh giấy phép
class _ApplicationDocuments extends StatelessWidget {
  const _ApplicationDocuments({
    required this.name,
    required this.taxCode,
    required this.onAddDocument,
    required this.onContinue,
  });

  final TextEditingController name;
  final TextEditingController taxCode;
  final VoidCallback onAddDocument;
  final VoidCallback onContinue;

  @override
  Widget build(BuildContext context) {
    final l = AppLocalizations.of(context)!;
    final state = context.watch<PartnerProgramCubit>().state;
    final cubit = context.read<PartnerProgramCubit>();
    final errors = state.showErrors;
    return Column(
      key: const ValueKey('partner-application-form'),
      crossAxisAlignment: CrossAxisAlignment.stretch,
      children: [
        Text(l.partnerDocumentsStepTitle, style: _titleStyle),
        const SizedBox(height: 16),
        AppLabeledTextField(
          key: const ValueKey('partner-business-name'),
          label: l.partnerBusinessName,
          isRequired: true,
          controller: name,
          maxLength: 120,
          hintText: l.partnerBusinessNameHint,
          errorText: errors && !state.nameValid
              ? l.partnerBusinessNameRequired
              : null,
          onChanged: cubit.setBusinessName,
        ),
        const SizedBox(height: 12),
        AppLabeledTextField(
          key: const ValueKey('partner-tax-code'),
          label: l.partnerTaxCode,
          isRequired: true,
          controller: taxCode,
          maxLength: 14,
          keyboardType: TextInputType.number,
          hintText: '0312345678',
          helperText: l.partnerTaxCodeHelper,
          errorText: errors && !state.taxCodeValid
              ? l.partnerTaxCodeInvalid
              : null,
          onChanged: cubit.setTaxCode,
        ),
        const SizedBox(height: 12),
        Text(
          l.partnerDocuments,
          style: const TextStyle(fontWeight: FontWeight.w500),
        ),
        const SizedBox(height: 8),
        Wrap(
          spacing: 10,
          runSpacing: 10,
          children: [
            for (final (index, url) in state.documents.indexed)
              _DocumentTile(
                key: ValueKey('partner-document-$index'),
                label: l.partnerDocumentN(index + 1),
                onRemove: state.submitting
                    ? null
                    : () => cubit.removeDocument(url),
              ),
            if (state.documents.length < PartnerProgramState.maxDocuments)
              _AddDocumentTile(
                key: const ValueKey('partner-add-document'),
                label: l.partnerAddDocument,
                busy: state.uploading,
                onTap: state.uploading || state.submitting
                    ? null
                    : onAddDocument,
              ),
          ],
        ),
        const SizedBox(height: 6),
        Text(
          l.partnerDocumentsHint,
          style: const TextStyle(
            fontSize: 12.5,
            color: AppColors.textSecondary,
          ),
        ),
        if (errors && !state.documentsValid)
          Padding(
            padding: const EdgeInsets.only(top: 6),
            child: Text(
              l.partnerDocumentsRequired,
              style: const TextStyle(fontSize: 12.5, color: AppColors.error),
            ),
          ),
        const SizedBox(height: 20),
        AppPrimaryActionButton(
          key: const ValueKey('partner-continue'),
          label: l.partnerContinue,
          onPressed: state.uploading ? null : onContinue,
        ),
      ],
    );
  }
}

class _DocumentTile extends StatelessWidget {
  const _DocumentTile({super.key, required this.label, this.onRemove});
  final String label;
  final VoidCallback? onRemove;

  @override
  Widget build(BuildContext context) => SizedBox(
    width: 84,
    height: 84,
    child: Stack(
      clipBehavior: Clip.none,
      children: [
        Positioned.fill(
          child: Container(
            decoration: BoxDecoration(
              color: AppColors.fill,
              borderRadius: BorderRadius.circular(12),
              border: Border.all(color: AppColors.border),
            ),
            child: Column(
              mainAxisAlignment: MainAxisAlignment.center,
              children: [
                const Icon(AppIcons.image, color: AppColors.textSecondary),
                const SizedBox(height: 4),
                Text(label, style: const TextStyle(fontSize: 11.5)),
              ],
            ),
          ),
        ),
        Positioned(
          top: -6,
          right: -6,
          child: Material(
            color: AppColors.textPrimary,
            shape: const CircleBorder(),
            child: InkWell(
              customBorder: const CircleBorder(),
              onTap: onRemove,
              child: Tooltip(
                message: MaterialLocalizations.of(context).deleteButtonTooltip,
                child: const Padding(
                  padding: EdgeInsets.all(3),
                  child: Icon(AppIcons.close, size: 13, color: Colors.white),
                ),
              ),
            ),
          ),
        ),
      ],
    ),
  );
}

class _AddDocumentTile extends StatelessWidget {
  const _AddDocumentTile({
    super.key,
    required this.label,
    required this.busy,
    this.onTap,
  });
  final String label;
  final bool busy;
  final VoidCallback? onTap;

  @override
  Widget build(BuildContext context) => SizedBox(
    width: 84,
    height: 84,
    child: Material(
      color: AppColors.surface,
      shape: RoundedRectangleBorder(
        borderRadius: BorderRadius.circular(12),
        side: const BorderSide(color: AppColors.border),
      ),
      child: InkWell(
        borderRadius: BorderRadius.circular(12),
        onTap: onTap,
        child: Column(
          mainAxisAlignment: MainAxisAlignment.center,
          children: [
            busy
                ? const SizedBox(
                    width: 18,
                    height: 18,
                    child: CircularProgressIndicator(strokeWidth: 2),
                  )
                : const Icon(AppIcons.add, color: AppColors.actionPrimary),
            const SizedBox(height: 4),
            Text(
              label,
              style: const TextStyle(
                fontSize: 11.5,
                color: AppColors.actionPrimary,
              ),
            ),
          ],
        ),
      ),
    ),
  );
}

/// Đ4 · Bước 2/2: chính sách bảo hành, đổi trả và cam kết Đối tác
class _ApplicationPolicy extends StatelessWidget {
  const _ApplicationPolicy({required this.onSubmit});

  final VoidCallback onSubmit;

  @override
  Widget build(BuildContext context) {
    final l = AppLocalizations.of(context)!;
    final state = context.watch<PartnerProgramCubit>().state;
    final cubit = context.read<PartnerProgramCubit>();
    final errors = state.showErrors;
    return Column(
      key: const ValueKey('partner-application-policy'),
      crossAxisAlignment: CrossAxisAlignment.stretch,
      children: [
        Text(l.partnerPolicyTitle, style: _titleStyle),
        const SizedBox(height: 6),
        Text(
          l.partnerPolicyStepHint,
          style: const TextStyle(fontSize: 13, color: AppColors.textSecondary),
        ),
        const SizedBox(height: 16),
        const _PolicyFields(),
        const SizedBox(height: 18),
        Container(
          padding: const EdgeInsets.all(14),
          decoration: BoxDecoration(
            color: AppColors.fill,
            borderRadius: BorderRadius.circular(14),
            border: Border.all(
              color: errors && !state.termsAccepted
                  ? AppColors.error
                  : AppColors.border,
            ),
          ),
          child: Column(
            crossAxisAlignment: CrossAxisAlignment.start,
            children: [
              Text(
                l.partnerTermsTitle,
                style: const TextStyle(fontWeight: FontWeight.w600),
              ),
              const SizedBox(height: 8),
              Text(
                l.partnerTerms,
                style: const TextStyle(
                  fontSize: 12.5,
                  height: 1.5,
                  color: AppColors.textSecondary,
                ),
              ),
              Material(
                color: Colors.transparent,
                child: CheckboxListTile(
                  key: const ValueKey('partner-accept-terms'),
                  value: state.termsAccepted,
                  onChanged: state.submitting
                      ? null
                      : (value) => cubit.acceptTerms(value ?? false),
                  contentPadding: EdgeInsets.zero,
                  controlAffinity: ListTileControlAffinity.leading,
                  dense: true,
                  title: Text(l.partnerAgree),
                ),
              ),
              if (errors && !state.termsAccepted)
                Text(
                  l.partnerTermsRequired,
                  style: const TextStyle(
                    fontSize: 12.5,
                    color: AppColors.error,
                  ),
                ),
            ],
          ),
        ),
        const SizedBox(height: 16),
        AppPrimaryActionButton(
          key: const ValueKey('partner-submit'),
          label: l.partnerSubmit,
          icon: AppIcons.send,
          isLoading: state.submitting,
          onPressed: state.submitting || state.uploading ? null : onSubmit,
        ),
      ],
    );
  }
}
