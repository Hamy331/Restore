import 'package:restore/l10n/app_localizations.dart';

import '../bloc/forms/auth_form_cubit.dart';
import '../repositories/auth_repository.dart';

/// Câu báo lỗi đăng nhập / đăng ký / OTP theo ngôn ngữ của app.
///
/// Backend trả câu tiếng Việt kèm mã lỗi ([AuthException.code]), nên đổi mã
/// sang chuỗi trong l10n. Mã lạ: app tiếng Việt dùng câu của backend, app
/// tiếng Anh dùng câu chung để không lẫn tiếng Việt vào giao diện tiếng Anh.
String authErrorText(AppLocalizations l10n, {String? code, String? message}) {
  final known = switch (code) {
    'PASSWORD_REQUIRED' => l10n.authErrPasswordRequired,
    'INVALID_CREDENTIALS' => l10n.authErrInvalidCredentials,
    'EMAIL_NOT_VERIFIED' => l10n.authErrEmailNotVerified,
    'ACCOUNT_DISABLED' => l10n.authErrAccountDisabled,
    'ACCOUNT_UNAVAILABLE' => l10n.authErrAccountUnavailable,
    'ACCOUNT_NOT_FOUND' => l10n.authErrAccountNotFound,
    'EMAIL_TAKEN' || 'EMAIL_EXISTS' => l10n.authErrEmailTaken,
    'USERNAME_TAKEN' => l10n.authErrUsernameTaken,
    'INVALID_EMAIL' => l10n.authErrInvalidEmail,
    'INVALID_USERNAME' => l10n.authErrInvalidUsername,
    'INVALID_FULL_NAME' => l10n.authErrInvalidFullName,
    'WEAK_PASSWORD' => l10n.authErrWeakPassword,
    'WRONG_PASSWORD' => l10n.authErrWrongPassword,
    'SAME_PASSWORD' => l10n.authErrSamePassword,
    'INVALID_OTP' || 'INVALID_OTP_FORMAT' => l10n.invalidOtpError,
    'OTP_EXPIRED' => l10n.authErrOtpExpired,
    'OTP_ATTEMPTS_EXCEEDED' => l10n.authErrOtpAttempts,
    'INVALID_RESET_SESSION' || 'TOKEN_REQUIRED' => l10n.authErrResetSession,
    'ALREADY_VERIFIED' => l10n.authErrAlreadyVerified,
    'RATE_LIMITED' => l10n.authErrRateLimited,
    'OTP_RATE_LIMITED' => l10n.authErrOtpWait,
    'EMAIL_DELIVERY_FAILED' ||
    'EMAIL_PROVIDER_RESTRICTED' => l10n.authErrEmailDelivery,
    'NETWORK_ERROR' => l10n.authErrNetwork,
    _ => null,
  };
  if (known != null) return known;
  if (message != null &&
      message.isNotEmpty &&
      l10n.localeName.startsWith('vi')) {
    return message;
  }
  return l10n.commonActionFailed;
}

/// [authErrorText] cho một lỗi bắt được trong `catch`
String authErrorOf(AppLocalizations l10n, Object error) =>
    error is AuthException
    ? authErrorText(l10n, code: error.code, message: error.message)
    : authErrorText(l10n);

/// Câu báo lỗi của một form auth, `null` khi form không có lỗi
String? authFormErrorText(AppLocalizations l10n, AuthFormState<Object?> state) {
  final error = state.error;
  return error == null
      ? null
      : authErrorText(l10n, code: error.code, message: error.message);
}
