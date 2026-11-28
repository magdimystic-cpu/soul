import 'package:flutter_riverpod/flutter_riverpod.dart';
import 'package:flutter_test/flutter_test.dart';
import 'package:material_ui/material_ui.dart';
import 'package:shared_preferences/shared_preferences.dart';
import 'package:soul/app.dart';
import 'package:soul/core/constants/app_constants.dart';
import 'package:soul/core/storage/preferences.dart';
import 'package:soul/features/onboarding/presentation/onboarding_screen.dart';
import 'package:soul/features/onboarding/presentation/welcome_screen.dart';

Future<void> pumpApp(WidgetTester tester, {Map<String, Object> prefs = const {}}) async {
  SharedPreferences.setMockInitialValues(prefs);
  final instance = await SharedPreferences.getInstance();
  await tester.pumpWidget(
    ProviderScope(
      overrides: [sharedPreferencesProvider.overrideWithValue(instance)],
      child: const SoulApp(),
    ),
  );
}

void main() {
  testWidgets('first launch: splash → onboarding, Arabic RTL by default', (tester) async {
    await pumpApp(tester);
    expect(find.text('صوتك. عالمك.'), findsOneWidget);

    await tester.pump(AppConstants.splashDuration);
    await tester.pumpAndSettle();

    expect(find.byType(OnboardingScreen), findsOneWidget);
    final direction = Directionality.of(tester.element(find.byType(OnboardingScreen)));
    expect(direction, TextDirection.rtl);
  });

  testWidgets('returning user with English saved: splash → welcome, LTR', (tester) async {
    await pumpApp(tester, prefs: {PrefKeys.onboardingCompleted: true, PrefKeys.locale: 'en'});

    await tester.pump(AppConstants.splashDuration);
    await tester.pumpAndSettle();

    expect(find.byType(WelcomeScreen), findsOneWidget);
    expect(find.text('Welcome to SOUL'), findsOneWidget);
    final direction = Directionality.of(tester.element(find.byType(WelcomeScreen)));
    expect(direction, TextDirection.ltr);
  });

  testWidgets('preview mode opens the main navigation with five tabs', (tester) async {
    await pumpApp(tester, prefs: {PrefKeys.onboardingCompleted: true, PrefKeys.locale: 'en'});
    await tester.pump(AppConstants.splashDuration);
    await tester.pumpAndSettle();

    await tester.tap(find.text('Explore in preview mode'));
    await tester.pumpAndSettle();

    final bar = find.byType(NavigationBar);
    expect(bar, findsOneWidget);
    for (final label in ['Home', 'Discover', 'Rooms', 'Messages', 'Profile']) {
      expect(find.descendant(of: bar, matching: find.text(label)), findsOneWidget);
    }
    // Demo content is always labeled.
    expect(find.text('Demo data'), findsWidgets);
  });
}
