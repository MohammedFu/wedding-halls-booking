import 'package:frontend/l10n/app_localizations.dart';

class PasswordValidator {
  static final RegExp _securePasswordPattern = RegExp(
    r'^(?=.*[A-Z])(?=.*[a-z])(?=.*\d)(?=.*[^A-Za-z0-9\s]).{8,}$',
  );

  static String? validateSignUpPassword(
    String? value, {
    AppLocalizations? l10n,
  }) {
    final strings = l10n ?? AppLocalizations.current();
    final password = value?.trim() ?? '';
    if (password.isEmpty) {
      return strings.passwordCannotBeEmpty;
    }

    if (!_securePasswordPattern.hasMatch(password)) {
      return strings.passwordRequirements;
    }

    return null;
  }

  static bool isSecure(String value) {
    return _securePasswordPattern.hasMatch(value.trim());
  }
}
