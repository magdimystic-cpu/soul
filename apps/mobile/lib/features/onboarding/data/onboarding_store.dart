import 'package:flutter_riverpod/flutter_riverpod.dart';
import 'package:shared_preferences/shared_preferences.dart';

import '../../../core/constants/app_constants.dart';
import '../../../core/storage/preferences.dart';

/// Remembers whether the onboarding slides were completed on this device.
class OnboardingStore {
  const OnboardingStore(this._prefs);

  final SharedPreferences _prefs;

  bool get isCompleted => _prefs.getBool(PrefKeys.onboardingCompleted) ?? false;

  Future<void> markCompleted() => _prefs.setBool(PrefKeys.onboardingCompleted, true);
}

final onboardingStoreProvider = Provider<OnboardingStore>(
  (ref) => OnboardingStore(ref.watch(sharedPreferencesProvider)),
);
