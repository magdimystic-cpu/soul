import 'package:flutter_riverpod/flutter_riverpod.dart';
import 'package:shared_preferences/shared_preferences.dart';

import '../../../core/constants/app_constants.dart';
import '../../../core/networking/token_storage.dart';
import '../../../core/storage/preferences.dart';

/// Local session housekeeping for Settings → Sign out.
/// Clears secure tokens (none exist in preview mode) and the onboarding flag.
class SessionRepository {
  const SessionRepository({required this.tokens, required this.preferences});

  final TokenStorage tokens;
  final SharedPreferences preferences;

  Future<void> signOut() async {
    await tokens.clear();
    await preferences.remove(PrefKeys.onboardingCompleted);
  }
}

final sessionRepositoryProvider = Provider<SessionRepository>(
  (ref) => SessionRepository(
    tokens: ref.watch(tokenStorageProvider),
    preferences: ref.watch(sharedPreferencesProvider),
  ),
);
