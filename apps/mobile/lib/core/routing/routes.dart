/// Route paths. Keep in one place so deep links and navigation calls never drift.
abstract final class Routes {
  static const splash = '/splash';
  static const language = '/language';
  static const onboarding = '/onboarding';
  static const welcome = '/welcome';
  static const phoneLogin = '/login/phone';
  static const login = '/login';
  static const register = '/register';

  // Main navigation tabs (bottom bar): Games · Rooms · Messages · Moments · Me.
  static const games = '/games';
  static const rooms = '/rooms';
  static const messages = '/messages';
  static const moments = '/moments';
  static const profile = '/profile';

  // Full-screen routes above the tabs.
  static const roomPreviewPattern = '/room/:roomId';
  static String roomPreview(String roomId) => '/room/${Uri.encodeComponent(roomId)}';
  static const roomLivePattern = '/room/:roomId/live';
  static String roomLive(String roomId) => '/room/${Uri.encodeComponent(roomId)}/live';
  static const notifications = '/notifications';
  static const settings = '/settings';
  static const wallet = '/wallet';
  static const store = '/store';
  static const dailyRewards = '/daily-rewards';
  static const agency = '/agency';
}
