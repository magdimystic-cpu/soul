import '../../../core/constants/app_constants.dart';

/// Validation rules shared by login and registration (pure Dart → unit-tested).
/// Return values are error *keys*; the UI maps them to localized strings.
enum AuthFieldError { required, invalidEmail, passwordTooShort, passwordTooWeak, passwordMismatch, invalidUsername }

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
}
