/// Route paths. Keep in one place so deep links and navigation calls never drift.
abstract final class Routes {
  static const splash = '/splash';
  static const onboarding = '/onboarding';
  static const welcome = '/welcome';
  static const login = '/login';
  static const register = '/register';

  // Main navigation tabs (bottom bar).
  static const home = '/home';
  static const discover = '/discover';
  static const rooms = '/rooms';
  static const messages = '/messages';
  static const profile = '/profile';

  // Full-screen routes above the tabs.
  static const roomPreviewPattern = '/room/:roomId';
  static String roomPreview(String roomId) => '/room/${Uri.encodeComponent(roomId)}';
  static const notifications = '/notifications';
  static const settings = '/settings';
}
