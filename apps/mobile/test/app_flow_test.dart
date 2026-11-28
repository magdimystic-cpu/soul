import 'package:flutter_riverpod/flutter_riverpod.dart';
import 'package:flutter_test/flutter_test.dart';
import 'package:material_ui/material_ui.dart';
import 'package:shared_preferences/shared_preferences.dart';
import 'package:soul/app.dart';
import 'package:soul/core/constants/app_constants.dart';
import 'package:soul/core/storage/preferences.dart';
import 'package:soul/features/onboarding/presentation/language_screen.dart';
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

/// The welcome screen scrolls on small test viewports; bring targets into view first.
Future<void> tapVisible(WidgetTester tester, Finder finder) async {
  await tester.ensureVisible(finder);
  await tester.pumpAndSettle();
  await tester.tap(finder);
}

const Map<String, Object> _returning = {
  PrefKeys.languageChosen: true,
  PrefKeys.onboardingCompleted: true,
  PrefKeys.locale: 'en',
};

void main() {
  testWidgets('first launch: splash → language picker (Arabic RTL) → onboarding', (tester) async {
    await pumpApp(tester);
    expect(find.text('صوتك. عالمك.'), findsOneWidget);

    await tester.pump(AppConstants.splashDuration);
    await tester.pumpAndSettle();

    expect(find.byType(LanguageScreen), findsOneWidget);
    expect(Directionality.of(tester.element(find.byType(LanguageScreen))), TextDirection.rtl);

    // Picking English flips the screen to LTR immediately.
    await tester.tap(find.text('English').first);
    await tester.pumpAndSettle();
    expect(find.text('Choose your language'), findsOneWidget);
    expect(Directionality.of(tester.element(find.byType(LanguageScreen))), TextDirection.ltr);

    await tester.tap(find.text('Continue'));
    await tester.pumpAndSettle();
    expect(find.byType(OnboardingScreen), findsOneWidget);
  });

  testWidgets('returning user with English saved: splash → welcome, LTR', (tester) async {
    await pumpApp(tester, prefs: _returning);

    await tester.pump(AppConstants.splashDuration);
    await tester.pumpAndSettle();

    expect(find.byType(WelcomeScreen), findsOneWidget);
    expect(find.text('Continue with Google'), findsOneWidget);
    expect(find.text('Continue with phone number'), findsOneWidget);
    final direction = Directionality.of(tester.element(find.byType(WelcomeScreen)));
    expect(direction, TextDirection.ltr);
  });

  testWidgets('preview mode opens the main navigation with five tabs', (tester) async {
    await pumpApp(tester, prefs: _returning);
    await tester.pump(AppConstants.splashDuration);
    await tester.pumpAndSettle();

    await tapVisible(tester, find.text('Explore in preview mode'));
    await tester.pumpAndSettle();

    final bar = find.byType(NavigationBar);
    expect(bar, findsOneWidget);
    for (final label in ['Games', 'Rooms', 'Messages', 'Moments', 'Me']) {
      expect(find.descendant(of: bar, matching: find.text(label)), findsOneWidget);
    }
    // Rooms page opens on Explore, with the five room tabs.
    for (final label in ['Explore', 'Hot', 'PK', 'Family']) {
      expect(find.widgetWithText(Tab, label), findsOneWidget);
    }
    expect(find.text('Wealth ranking'), findsOneWidget);
    // Demo content is always labeled.
    expect(find.text('Demo data'), findsWidgets);
  });

  testWidgets('sign-in options require accepting the terms first', (tester) async {
    await pumpApp(tester, prefs: _returning);
    await tester.pump(AppConstants.splashDuration);
    await tester.pumpAndSettle();

    await tapVisible(tester, find.text('Continue with phone number'));
    await tester.pumpAndSettle();
    expect(find.text('Please accept the Terms of Use and Privacy Policy first.'), findsOneWidget);
    expect(find.byType(WelcomeScreen), findsOneWidget);

    await tapVisible(tester, find.byType(Checkbox));
    await tester.pumpAndSettle();
    await tapVisible(tester, find.text('Continue with phone number'));
    await tester.pumpAndSettle();
    expect(find.text('Send code'), findsOneWidget);
  });

  testWidgets('Google sign-in says it is not live yet instead of faking success', (tester) async {
    await pumpApp(tester, prefs: _returning);
    await tester.pump(AppConstants.splashDuration);
    await tester.pumpAndSettle();

    await tapVisible(tester, find.byType(Checkbox));
    await tester.pump();
    await tapVisible(tester, find.text('Continue with Google'));
    await tester.pumpAndSettle();

    expect(find.byType(WelcomeScreen), findsOneWidget);
    expect(find.text('Continue in preview mode'), findsOneWidget);
  });
}
