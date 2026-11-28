/// Product identity — mirrors `APP_IDENTITY` in packages/shared-config.
abstract final class AppConstants {
  static const String appName = 'SOUL';
  static const String taglineEn = 'Your Voice. Your World.';
  static const String taglineAr = 'صوتك. عالمك.';

  static const String brandMarkAsset = 'assets/brand/soul_mark.svg';
  static const String brandIconAsset = 'assets/brand/soul_icon.svg';

  /// Minimum password length — kept in sync with the API validation (Phase 02).
  static const int minPasswordLength = 8;
  static const int minUsernameLength = 3;
  static const int maxUsernameLength = 32;

  /// Voice-room stage: 16 mic seats by default, up to 20.
  static const int roomMicSeatsDefault = 16;
  static const int roomMicSeatsMin = 16;
  static const int roomMicSeatsMax = 20;

  /// Store price reference for coins (placeholder until the payments phase).
  static const int coinsPerUsd = 100;

  static const Duration splashDuration = Duration(milliseconds: 1600);
}

/// Keys for non-sensitive local preferences (SharedPreferences).
abstract final class PrefKeys {
  static const String locale = 'soul.locale';
  static const String onboardingCompleted = 'soul.onboarding_completed';
  static const String languageChosen = 'soul.language_chosen';
}

/// Keys for sensitive values (Keychain / Android Keystore via flutter_secure_storage).
abstract final class SecureKeys {
  static const String accessToken = 'soul.access_token';
  static const String refreshToken = 'soul.refresh_token';
}
