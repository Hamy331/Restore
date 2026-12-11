import '../../../l10n/app_localizations.dart';

class AuthValidators {
  AuthValidators._();

  static String? email(String? value, AppLocalizations l) {
    final email = value?.trim() ?? '';
    if (email.isEmpty) return l.authEmailRequired;
    return RegExp(r'^[^@\s]+@[^@\s]+\.[^@\s]+$').hasMatch(email)
        ? null
        : l.authEmailInvalid;
  }

  static String? fullName(String? value, AppLocalizations l) {
    final name = value?.trim().replaceAll(RegExp(r'\s+'), ' ') ?? '';
    return name.length >= 2 && name.length <= 80 ? null : l.authFullNameLength;
  }

  /// Khớp `USERNAME_PATTERN` ở backend (auth.type.ts): 3-30 ký tự a-z, 0-9,
  /// `.`, `_`; có ít nhất một chữ cái; dấu chấm không đứng đầu, cuối hoặc hai
  /// dấu liền nhau.
  static final usernamePattern = RegExp(
    r'^(?=.{3,30}$)(?=.*[a-z])(?!\.)(?!.*\.$)(?!.*\.\.)[a-z0-9._]+$',
  );

  static String? username(String? value, AppLocalizations l) {
    final username = value?.trim().toLowerCase() ?? '';
    return usernamePattern.hasMatch(username) ? null : l.authUsernameInvalid;
  }

  static String? password(String? value, AppLocalizations l) {
    final password = value ?? '';
    return RegExp(r'^(?=.*[a-z])(?=.*[A-Z])(?=.*\d).{8,72}$').hasMatch(password)
        ? null
        : l.authPasswordInvalid;
  }

  static String? requiredPassword(String? value, AppLocalizations l) =>
      (value == null || value.isEmpty) ? l.authPasswordRequired : null;

  static String? confirmation(
    String? value,
    String password,
    AppLocalizations l,
  ) => value == password ? null : l.authPasswordMismatch;
}
