import 'package:flutter/material.dart';
import 'package:intl/intl.dart';
import 'package:restore/core/constants/app_colors.dart';
import 'package:restore/l10n/app_localizations.dart';

import '../models/partner_poster.dart';

/// Nhãn, màu và thông báo lỗi dùng chung cho các trang poster
extension PosterLabels on AppLocalizations {
  String posterState(PartnerPosterState state) => switch (state) {
    PartnerPosterState.pending => spFilterPending,
    PartnerPosterState.scheduled => spFilterScheduled,
    PartnerPosterState.running => spFilterRunning,
    PartnerPosterState.ended => spFilterEnded,
    PartnerPosterState.rejected => spFilterRejected,
    PartnerPosterState.stopped => spStateStopped,
  };

  String rejectReason(PosterRejectReason reason) => switch (reason) {
    PosterRejectReason.wrongSize => spReasonWrongSize,
    PosterRejectReason.misleadingPrice => spReasonMisleadingPrice,
    PosterRejectReason.brandMisuse => spReasonBrandMisuse,
    PosterRejectReason.prohibited => spReasonProhibited,
    PosterRejectReason.tooMuchText => spReasonTooMuchText,
    PosterRejectReason.other => spReasonOther,
  };

  /// Thông báo cho mã lỗi backend
  String posterError(String code) => switch (code) {
    'POSTER_SLOT_FULL' => spErrSlotFull,
    'POSTER_MONTHLY_LIMIT' => spErrMonthly,
    'POSTER_COOLDOWN' => spErrCooldown,
    'PARTNER_REQUIRED' || 'PROFESSIONAL_REQUIRED' => spErrPartner,
    'POSTER_ACTIVE_LIMIT' => spErrActive,
    'POSTER_AFTER_PROFESSIONAL' => spErrAfterProfessionalShort,
    'NOT_ENOUGH_CREDITS' => spErrCredits,
    'POSTER_DISABLED' => spDisabled,
    'POSTER_LISTING_INVALID' => spErrListing,
    'POSTER_START_TOO_LATE' => spErrStartLate,
    'INVALID_IMAGE_URL' || 'INVALID_IMAGE' || 'IMAGE_TOO_LARGE' => spErrImage,
    'POSTER_NOT_EDITABLE' || 'POSTER_NOT_STOPPABLE' => spErrNotEditable,
    _ => spErrGeneric,
  };
}

/// Màu chữ / nền của nhãn trạng thái
(Color, Color) posterStateColors(PartnerPosterState state) => switch (state) {
  PartnerPosterState.running => (AppColors.success, AppColors.successBg),
  PartnerPosterState.pending => (AppColors.warning, AppColors.warningBg),
  PartnerPosterState.scheduled => (AppColors.info, AppColors.infoBg),
  PartnerPosterState.rejected => (AppColors.error, AppColors.errorBg),
  PartnerPosterState.ended ||
  PartnerPosterState.stopped => (AppColors.textSecondary, AppColors.cream),
};

/// Ngày ngắn kiểu 12/11
String posterDay(DateTime date) => DateFormat('dd/MM').format(date);
