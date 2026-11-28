/// Build-time configuration, injected with `--dart-define` (never hard-code secrets here).
///
/// ```sh
/// flutter run --dart-define=SOUL_API_URL=http://10.0.2.2:3000 --dart-define=SOUL_ENV=development
/// ```
/// Android emulator → `10.0.2.2` reaches the host machine; iOS simulator → `localhost`.
abstract final class AppConfig {
  static const String apiBaseUrl = String.fromEnvironment(
    'SOUL_API_URL',
    defaultValue: 'http://localhost:3000',
  );

  static const String environment = String.fromEnvironment('SOUL_ENV', defaultValue: 'development');

  static bool get isProduction => environment == 'production';

  /// REST contract shared with the API: `/api/v{n}` (see packages/shared-config).
  static const String apiPrefix = '/api/v1';

  static const Duration connectTimeout = Duration(seconds: 10);
  static const Duration receiveTimeout = Duration(seconds: 20);
}
