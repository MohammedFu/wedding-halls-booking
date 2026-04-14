import 'package:flutter_test/flutter_test.dart';
import 'package:frontend/features/auth/utils/password_validator.dart';

void main() {
  group('PasswordValidator.validateSignUpPassword', () {
    test('accepts strong passwords with common special characters', () {
      expect(
        PasswordValidator.validateSignUpPassword('StrongPass1#'),
        isNull,
      );
      expect(
        PasswordValidator.validateSignUpPassword('Longer_secure9!Password'),
        isNull,
      );
    });

    test('rejects passwords missing required character groups', () {
      expect(
        PasswordValidator.validateSignUpPassword('password1!'),
        isNotNull,
      );
      expect(
        PasswordValidator.validateSignUpPassword('PASSWORD1!'),
        isNotNull,
      );
      expect(
        PasswordValidator.validateSignUpPassword('Password!!'),
        isNotNull,
      );
      expect(
        PasswordValidator.validateSignUpPassword('Password1'),
        isNotNull,
      );
    });

    test('rejects passwords shorter than eight characters', () {
      expect(
        PasswordValidator.validateSignUpPassword('Aa1!abc'),
        isNotNull,
      );
    });
  });
}
