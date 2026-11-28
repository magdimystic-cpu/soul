import '../../../core/constants/app_constants.dart';

/// Validation rules shared by login and registration (pure Dart → unit-tested).
/// Return values are error *keys*; the UI maps them to localized strings.
enum AuthFieldError { required, invalidEmail, passwordTooShort, passwordTooWeak, passwordMismatch, invalidUsername, invalidPhone }

abstract final class AuthValidators {
  static final RegExp _email = RegExp(r'^[^\s@]+@[^\s@]+\.[^\s@]{2,}$');
  static final RegExp _username = RegExp(r'^[A-Za-z0-9_]+$');
  static final RegExp _hasLetter = RegExp(r'[A-Za-z؀-ۿ]');
  static final RegExp _hasDigit = RegExp(r'[0-9٠-٩]');

  static AuthFieldError? email(String? value) {
    final v = value?.trim() ?? '';
    if (v.isEmpty) return AuthFieldError.required;
    if (!_email.hasMatch(v)) return AuthFieldError.invalidEmail;
    return null;
  }

  static AuthFieldError? loginPassword(String? value) =>
      (value == null || value.isEmpty) ? AuthFieldError.required : null;

  static AuthFieldError? newPassword(String? value) {
    final v = value ?? '';
    if (v.isEmpty) return AuthFieldError.required;
    if (v.length < AppConstants.minPasswordLength) return AuthFieldError.passwordTooShort;
    if (!_hasLetter.hasMatch(v) || !_hasDigit.hasMatch(v)) return AuthFieldError.passwordTooWeak;
    return null;
  }

  static AuthFieldError? confirmPassword(String? value, String original) {
    if (value == null || value.isEmpty) return AuthFieldError.required;
    return value == original ? null : AuthFieldError.passwordMismatch;
  }

  static AuthFieldError? username(String? value) {
    final v = value?.trim() ?? '';
    if (v.isEmpty) return AuthFieldError.required;
    final validLength = v.length >= AppConstants.minUsernameLength && v.length <= AppConstants.maxUsernameLength;
    if (!validLength || !_username.hasMatch(v)) return AuthFieldError.invalidUsername;
    return null;
  }

  static AuthFieldError? requiredText(String? value) =>
      (value == null || value.trim().isEmpty) ? AuthFieldError.required : null;

  /// National phone number (without the country code). Accepts spaces, dashes and
  /// Arabic-Indic digits; a single leading trunk `0` is dropped.
  static AuthFieldError? phone(String? value) {
    final digits = PhoneNumbers.national(value ?? '');
    if (digits.isEmpty) return AuthFieldError.required;
    if (digits.length < 6 || digits.length > 14 || !RegExp(r'^[0-9]+$').hasMatch(digits)) {
      return AuthFieldError.invalidPhone;
    }
    return null;
  }
}

abstract final class PhoneNumbers {
  static const _arabicIndic = '٠١٢٣٤٥٦٧٨٩';
  static const _easternArabicIndic = '۰۱۲۳۴۵۶۷۸۹';

  /// Normalizes user input to plain national digits.
  static String national(String input) {
    final buffer = StringBuffer();
    for (final rune in input.runes) {
      final char = String.fromCharCode(rune);
      final a = _arabicIndic.indexOf(char);
      final e = _easternArabicIndic.indexOf(char);
      if (a >= 0) {
        buffer.write(a);
      } else if (e >= 0) {
        buffer.write(e);
      } else if (!' -()'.contains(char)) {
        buffer.write(char);
      }
    }
    final digits = buffer.toString();
    return digits.startsWith('0') ? digits.substring(1) : digits;
  }

  /// E.164 form, e.g. `+967` + `771234567` → `+967771234567`.
  static String e164(String dialCode, String input) => '$dialCode${national(input)}';
}
