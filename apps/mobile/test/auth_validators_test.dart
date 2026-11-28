import 'package:flutter_test/flutter_test.dart';
import 'package:soul/features/authentication/domain/auth_validators.dart';

void main() {
  group('AuthValidators.email', () {
    test('accepts valid addresses (trimmed)', () {
      expect(AuthValidators.email('user@soul.app'), isNull);
      expect(AuthValidators.email('  user.name+tag@mail.example.org '), isNull);
    });

    test('rejects empty and malformed addresses', () {
      expect(AuthValidators.email(''), AuthFieldError.required);
      expect(AuthValidators.email(null), AuthFieldError.required);
      expect(AuthValidators.email('user@'), AuthFieldError.invalidEmail);
      expect(AuthValidators.email('user soul@app.com'), AuthFieldError.invalidEmail);
    });
  });

  group('AuthValidators.newPassword', () {
    test('requires length and letters + digits (Arabic digits count)', () {
      expect(AuthValidators.newPassword('short1'), AuthFieldError.passwordTooShort);
      expect(AuthValidators.newPassword('onlyletters'), AuthFieldError.passwordTooWeak);
      expect(AuthValidators.newPassword('12345678'), AuthFieldError.passwordTooWeak);
      expect(AuthValidators.newPassword('soulvoice2026'), isNull);
      expect(AuthValidators.newPassword('صوتي١٢٣٤٥'), isNull);
    });

    test('confirmation must match', () {
      expect(AuthValidators.confirmPassword('abc', 'abd'), AuthFieldError.passwordMismatch);
      expect(AuthValidators.confirmPassword('abc', 'abc'), isNull);
      expect(AuthValidators.confirmPassword('', 'abc'), AuthFieldError.required);
    });
  });

  group('AuthValidators.username', () {
    test('allows 3–32 latin letters, digits and underscore', () {
      expect(AuthValidators.username('soul_user1'), isNull);
      expect(AuthValidators.username('ab'), AuthFieldError.invalidUsername);
      expect(AuthValidators.username('a' * 33), AuthFieldError.invalidUsername);
      expect(AuthValidators.username('اسم'), AuthFieldError.invalidUsername);
      expect(AuthValidators.username('has space'), AuthFieldError.invalidUsername);
    });
  });
}
