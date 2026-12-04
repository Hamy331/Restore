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
import 'package:restore/modules/professional/models/professional.dart';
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

  @override
  void dispose() {
    _name.dispose();
    _taxCode.dispose();
    super.dispose();
  }

  void _back() => context.canPop() ? context.pop() : context.go('/account');

  String _date(DateTime value) => DateFormat('dd/MM/yyyy').format(value);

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

  Future<void> _submit() async {
    final l = AppLocalizations.of(context)!;
    final error = await context.read<PartnerProgramCubit>().submit();
    if (!mounted) return;
    if (error == null) {
      TSnackBarHelper.showSuccess(context, message: l.partnerSubmitted);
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
          child: Column(
            children: [
              AppPageTitleRow(title: l.partnerProgramTitle, onBack: _back),
              Expanded(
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
                    if (partner == null) {
                      return state.status == PartnerProgramStatus.failure
                          ? AppLoadErrorView(
                              title: l.partnerLoadError,
                              onRetry: cubit.load,
                            )
                          : const Center(child: AppLoadingIndicator());
                    }
                    return AppPullToRefresh(
                      onRefresh: cubit.load,
                      child: ListView(
                        key: const ValueKey('partner-program-list'),
                        padding: const EdgeInsets.fromLTRB(16, 16, 16, 32),
                        children: [
                          Center(
                            child: ConstrainedBox(
                              constraints: const BoxConstraints(maxWidth: 680),
                              child: _content(context, state, partner),
                            ),
                          ),
                        ],
                      ),
                    );
                  },
                ),
              ),
            ],
          ),
        ),
      ),
    );
  }

  Widget _content(
    BuildContext context,
    PartnerProgramState state,
    MyPartner partner,
  ) {
    final l = AppLocalizations.of(context)!;
    final application = partner.application;
    final professional = partner.professional.statusAt(DateTime.now());
    final needsProfessional =
        professional != ProfessionalStatus.active &&
        partner.state != PartnerState.suspended;
    return Column(
      crossAxisAlignment: CrossAxisAlignment.stretch,
      children: [
        _StatusCard(
          key: ValueKey('partner-state-${partner.state.name}'),
          title: switch (partner.state) {
            PartnerState.approved => l.partnerStateApproved,
            PartnerState.pending => l.partnerStatePending,
            PartnerState.suspended => l.partnerStateSuspended,
            PartnerState.rejected => l.partnerStateRejected,
            PartnerState.expired => l.partnerStateExpired,
            PartnerState.none => l.partnerProgramTitle,
          },
          body: switch (partner.state) {
            PartnerState.approved => l.partnerApprovedBody(
              _date(application?.approvedAt ?? DateTime.now()),
            ),
            PartnerState.pending => l.partnerPendingBody(
              _date(application?.submittedAt ?? DateTime.now()),
            ),
            PartnerState.suspended => l.partnerSuspendedBody(
              _date(partner.graceEndsAt ?? DateTime.now()),
            ),
            PartnerState.rejected =>
              application?.rejectNote?.isNotEmpty == true
                  ? l.partnerRejectedBody(application!.rejectNote!)
                  : l.partnerResubmitHint,
            PartnerState.expired => l.partnerExpiredBody,
            PartnerState.none => l.partnerIntro,
          },
          badge: partner.canEditPolicy,
          warning:
              partner.state == PartnerState.suspended ||
              partner.state == PartnerState.rejected ||
              partner.state == PartnerState.expired,
          action: partner.state == PartnerState.suspended
              ? AppPrimaryActionButton(
                  key: const ValueKey('partner-renew-professional'),
                  label: l.professionalRenew,
                  icon: AppIcons.wallet,
                  onPressed: _openProfessional,
                )
              : partner.canEditPolicy
              ? AppSecondaryActionButton(
                  key: const ValueKey('partner-open-posters'),
                  label: l.spTitle,
                  onPressed: () => context.push(PartnerPostersView.path),
                )
              : null,
        ),
        const SizedBox(height: 16),
        if (needsProfessional)
          _StatusCard(
            key: const ValueKey('partner-needs-professional'),
            title: l.partnerNeedsProfessionalTitle,
            body: l.partnerNeedsProfessionalBody,
            warning: true,
            action: AppPrimaryActionButton(
              key: const ValueKey('partner-open-professional'),
              label: professional == ProfessionalStatus.expired
                  ? l.professionalRenew
                  : l.professionalActivate,
              icon: AppIcons.pro,
              onPressed: _openProfessional,
            ),
          )
        else if (partner.canApply)
          _ApplicationForm(
            name: _name,
            taxCode: _taxCode,
            onAddDocument: _addDocument,
            onSubmit: _submit,
          )
        else if (partner.canEditPolicy)
          _PolicyCard(onSave: _savePolicy),
        if (partner.state == PartnerState.none) ...[
          const SizedBox(height: 16),
          _Benefits(),
        ],
      ],
    );
  }
}

class _StatusCard extends StatelessWidget {
  const _StatusCard({
    super.key,
    required this.title,
    required this.body,
    this.badge = false,
    this.warning = false,
    this.action,
  });

  final String title;
  final String body;
  final bool badge;
  final bool warning;
  final Widget? action;

  @override
  Widget build(BuildContext context) => AppGlassContainer(
    padding: const EdgeInsets.all(18),
    child: Column(
      crossAxisAlignment: CrossAxisAlignment.start,
      children: [
        Row(
          children: [
            if (badge) ...[
              const ListingPartnerBadge(),
              const SizedBox(width: 8),
            ],
            Expanded(
              child: Text(
                title,
                style: TextStyle(
                  fontSize: 16,
                  fontWeight: FontWeight.w600,
                  color: warning ? AppColors.warning : AppColors.textPrimary,
                ),
              ),
            ),
          ],
        ),
        const SizedBox(height: 8),
        Text(body, style: const TextStyle(height: 1.45)),
        if (action != null) ...[const SizedBox(height: 14), action!],
      ],
    ),
  );
}

class _Benefits extends StatelessWidget {
  @override
  Widget build(BuildContext context) {
    final l = AppLocalizations.of(context)!;
    return AppGlassContainer(
      padding: const EdgeInsets.all(18),
      child: Column(
        crossAxisAlignment: CrossAxisAlignment.start,
        children: [
          for (final benefit in [
            l.partnerBenefitBadge,
            l.partnerBenefitPolicy,
            l.partnerBenefitDirectory,
            l.partnerBenefitPosters,
          ])
            Padding(
              padding: const EdgeInsets.only(bottom: 6),
              child: Row(
                crossAxisAlignment: CrossAxisAlignment.start,
                children: [
                  const Icon(
                    AppIcons.check,
                    size: 16,
                    color: AppColors.primaryDark,
                  ),
                  const SizedBox(width: 8),
                  Expanded(child: Text(benefit)),
                ],
              ),
            ),
        ],
      ),
    );
  }
}

/// Bảo hành (3-36 tháng) và đổi trả (7 / 15 / 30 ngày)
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
        const SizedBox(height: 8),
        Text(
          '🛡 ${state.policy.label}',
          key: const ValueKey('partner-policy-preview'),
          style: const TextStyle(
            fontSize: 13,
            fontWeight: FontWeight.w600,
            color: AppColors.primaryDark,
          ),
        ),
      ],
    );
  }
}

class _PolicyCard extends StatelessWidget {
  const _PolicyCard({required this.onSave});

  final VoidCallback onSave;

  @override
  Widget build(BuildContext context) {
    final l = AppLocalizations.of(context)!;
    final state = context.watch<PartnerProgramCubit>().state;
    return AppGlassContainer(
      key: const ValueKey('partner-policy-card'),
      padding: const EdgeInsets.all(18),
      child: Column(
        crossAxisAlignment: CrossAxisAlignment.stretch,
        children: [
          Text(
            l.partnerPolicyTitle,
            style: const TextStyle(fontSize: 17, fontWeight: FontWeight.w600),
          ),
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
      ),
    );
  }
}

class _ApplicationForm extends StatelessWidget {
  const _ApplicationForm({
    required this.name,
    required this.taxCode,
    required this.onAddDocument,
    required this.onSubmit,
  });

  final TextEditingController name;
  final TextEditingController taxCode;
  final VoidCallback onAddDocument;
  final VoidCallback onSubmit;

  @override
  Widget build(BuildContext context) {
    final l = AppLocalizations.of(context)!;
    final state = context.watch<PartnerProgramCubit>().state;
    final cubit = context.read<PartnerProgramCubit>();
    final errors = state.showErrors;
    return AppGlassContainer(
      key: const ValueKey('partner-application-form'),
      padding: const EdgeInsets.all(18),
      child: Column(
        crossAxisAlignment: CrossAxisAlignment.stretch,
        children: [
          Text(
            l.partnerApplicationTitle,
            style: const TextStyle(fontSize: 17, fontWeight: FontWeight.w600),
          ),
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
          const SizedBox(height: 4),
          Text(
            l.partnerDocumentsHint,
            style: const TextStyle(
              fontSize: 12.5,
              color: AppColors.textSecondary,
            ),
          ),
          const SizedBox(height: 8),
          Wrap(
            spacing: 8,
            runSpacing: 8,
            children: [
              for (final (index, url) in state.documents.indexed)
                InputChip(
                  key: ValueKey('partner-document-$index'),
                  avatar: const Icon(AppIcons.checkCircle, size: 16),
                  label: Text(l.partnerDocumentN(index + 1)),
                  onDeleted: state.submitting
                      ? null
                      : () => cubit.removeDocument(url),
                ),
              if (state.documents.length < PartnerProgramState.maxDocuments)
                ActionChip(
                  key: const ValueKey('partner-add-document'),
                  avatar: state.uploading
                      ? const SizedBox(
                          width: 16,
                          height: 16,
                          child: CircularProgressIndicator(strokeWidth: 2),
                        )
                      : const Icon(AppIcons.add, size: 16),
                  label: Text(l.partnerAddDocument),
                  onPressed: state.uploading || state.submitting
                      ? null
                      : onAddDocument,
                ),
            ],
          ),
          if (errors && !state.documentsValid)
            Padding(
              padding: const EdgeInsets.only(top: 6),
              child: Text(
                l.partnerDocumentsRequired,
                style: const TextStyle(fontSize: 12.5, color: AppColors.error),
              ),
            ),
          const SizedBox(height: 18),
          Text(
            l.partnerPolicyTitle,
            style: const TextStyle(fontWeight: FontWeight.w500),
          ),
          const SizedBox(height: 10),
          const _PolicyFields(),
          const SizedBox(height: 18),
          Container(
            padding: const EdgeInsets.all(14),
            decoration: BoxDecoration(
              color: AppColors.cream,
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
                  style: const TextStyle(fontWeight: FontWeight.w500),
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
      ),
    );
  }
}
