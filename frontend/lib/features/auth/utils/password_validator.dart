class PasswordValidator {
  static final RegExp _securePasswordPattern = RegExp(
    r'^(?=.*[A-Z])(?=.*[a-z])(?=.*\d)(?=.*[^A-Za-z0-9\s]).{8,}$',
  );

  static String? validateSignUpPassword(String? value) {
    final password = value?.trim() ?? '';
    if (password.isEmpty) {
      return 'Password cannot be empty';
    }

    if (!_securePasswordPattern.hasMatch(password)) {
      return 'Password must be at least 8 characters long and include '
          'uppercase, lowercase, number, and special character.';
    }

    return null;
  }

  static bool isSecure(String value) {
    return _securePasswordPattern.hasMatch(value.trim());
  }
}
