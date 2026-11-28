import 'package:flutter_riverpod/flutter_riverpod.dart';
import 'package:material_ui/material_ui.dart';

import '../constants/app_constants.dart';
import '../storage/preferences.dart';
import 'l10n.dart';

/// Current app locale. Persisted locally; switching rebuilds the app with the new
/// [Locale], which flips text direction (Arabic RTL ↔ English LTR) instantly.
class LocaleController extends Notifier<Locale> {
  @override
  Locale build() {
    final saved = ref.watch(sharedPreferencesProvider).getString(PrefKeys.locale);
    return SoulLocales.resolve(saved);
  }

  Future<void> setLocale(Locale locale) async {
    final resolved = SoulLocales.resolve(locale.languageCode);
    state = resolved;
    await ref.read(sharedPreferencesProvider).setString(PrefKeys.locale, resolved.languageCode);
  }

  Future<void> toggle() =>
      setLocale(state.languageCode == 'ar' ? SoulLocales.english : SoulLocales.arabic);
}

final localeControllerProvider = NotifierProvider<LocaleController, Locale>(LocaleController.new);
