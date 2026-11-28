import 'package:flutter_riverpod/flutter_riverpod.dart';
import 'package:go_router/go_router.dart';
import 'package:material_ui/material_ui.dart';

import '../../features/agency/presentation/agency_screen.dart';
import '../../features/authentication/presentation/login_screen.dart';
import '../../features/authentication/presentation/register_screen.dart';
import '../../features/feed/presentation/discover_screen.dart';
import '../../features/games/presentation/games_screen.dart';
import '../../features/home/presentation/home_screen.dart';
import '../../features/messages/presentation/messages_screen.dart';
import '../../features/notifications/presentation/notifications_screen.dart';
import '../../features/onboarding/presentation/onboarding_screen.dart';
import '../../features/onboarding/presentation/splash_screen.dart';
import '../../features/onboarding/presentation/welcome_screen.dart';
import '../../features/profile/presentation/profile_screen.dart';
import '../../features/rewards/presentation/daily_rewards_screen.dart';
import '../../features/settings/presentation/settings_screen.dart';
import '../../features/store/presentation/store_screen.dart';
import '../../features/voice_rooms/presentation/room_live_screen.dart';
import '../../features/voice_rooms/presentation/room_preview_screen.dart';
import '../../features/voice_rooms/presentation/voice_rooms_screen.dart';
import '../../features/wallet/presentation/wallet_screen.dart';
import 'app_shell.dart';
import 'routes.dart';

final rootNavigatorKey = GlobalKey<NavigatorState>(debugLabel: 'root');

final appRouterProvider = Provider<GoRouter>((ref) {
  final router = GoRouter(
    navigatorKey: rootNavigatorKey,
    initialLocation: Routes.splash,
    debugLogDiagnostics: false,
    routes: [
      GoRoute(path: Routes.splash, builder: (context, state) => const SplashScreen()),
      GoRoute(path: Routes.onboarding, builder: (context, state) => const OnboardingScreen()),
      GoRoute(path: Routes.welcome, builder: (context, state) => const WelcomeScreen()),
      GoRoute(path: Routes.login, builder: (context, state) => const LoginScreen()),
      GoRoute(path: Routes.register, builder: (context, state) => const RegisterScreen()),

      StatefulShellRoute.indexedStack(
        builder: (context, state, navigationShell) => AppShell(navigationShell: navigationShell),
        branches: [
          StatefulShellBranch(
            routes: [GoRoute(path: Routes.home, builder: (context, state) => const HomeScreen())],
          ),
          StatefulShellBranch(
            routes: [
              GoRoute(path: Routes.discover, builder: (context, state) => const DiscoverScreen()),
            ],
          ),
          StatefulShellBranch(
            routes: [
              GoRoute(path: Routes.rooms, builder: (context, state) => const VoiceRoomsScreen()),
            ],
          ),
          StatefulShellBranch(
            routes: [
              GoRoute(path: Routes.messages, builder: (context, state) => const MessagesScreen()),
            ],
          ),
          StatefulShellBranch(
            routes: [
              GoRoute(path: Routes.profile, builder: (context, state) => const ProfileScreen()),
            ],
          ),
        ],
      ),

      GoRoute(
        path: Routes.roomPreviewPattern,
        parentNavigatorKey: rootNavigatorKey,
        builder: (context, state) =>
            RoomPreviewScreen(roomId: state.pathParameters['roomId'] ?? ''),
      ),
      GoRoute(
        path: Routes.roomLivePattern,
        parentNavigatorKey: rootNavigatorKey,
        builder: (context, state) => RoomLiveScreen(roomId: state.pathParameters['roomId'] ?? ''),
      ),
      GoRoute(
        path: Routes.notifications,
        parentNavigatorKey: rootNavigatorKey,
        builder: (context, state) => const NotificationsScreen(),
      ),
      GoRoute(
        path: Routes.settings,
        parentNavigatorKey: rootNavigatorKey,
        builder: (context, state) => const SettingsScreen(),
      ),
      GoRoute(
        path: Routes.wallet,
        parentNavigatorKey: rootNavigatorKey,
        builder: (context, state) => const WalletScreen(),
      ),
      GoRoute(
        path: Routes.store,
        parentNavigatorKey: rootNavigatorKey,
        builder: (context, state) => const StoreScreen(),
      ),
      GoRoute(
        path: Routes.dailyRewards,
        parentNavigatorKey: rootNavigatorKey,
        builder: (context, state) => const DailyRewardsScreen(),
      ),
      GoRoute(
        path: Routes.agency,
        parentNavigatorKey: rootNavigatorKey,
        builder: (context, state) => const AgencyScreen(),
      ),
      GoRoute(
        path: Routes.games,
        parentNavigatorKey: rootNavigatorKey,
        builder: (context, state) => const GamesScreen(),
      ),
    ],
  );
  ref.onDispose(router.dispose);
  return router;
});
