import 'package:flutter_riverpod/flutter_riverpod.dart';
import 'package:shared_preferences/shared_preferences.dart';

import '../../../core/constants/app_constants.dart';
import '../../../core/storage/preferences.dart';

/// Remembers first-launch steps (language picked, onboarding slides seen) on this device.
class OnboardingStore {
  const OnboardingStore(this._prefs);

  final SharedPreferences _prefs;

  bool get isCompleted => _prefs.getBool(PrefKeys.onboardingCompleted) ?? false;

  Future<void> markCompleted() => _prefs.setBool(PrefKeys.onboardingCompleted, true);

  /// The language picker is the very first screen; it is shown once per device.
  bool get isLanguageChosen => _prefs.getBool(PrefKeys.languageChosen) ?? false;

  Future<void> markLanguageChosen() => _prefs.setBool(PrefKeys.languageChosen, true);
}

final onboardingStoreProvider = Provider<OnboardingStore>(
  (ref) => OnboardingStore(ref.watch(sharedPreferencesProvider)),
);
