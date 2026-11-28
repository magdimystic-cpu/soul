import 'package:material_ui/material_ui.dart';

import '../../../core/localization/l10n.dart';

/// Languages offered in Settings. Order = display order.
enum AppLanguage {
  arabic(SoulLocales.arabic, TextDirection.rtl),
  english(SoulLocales.english, TextDirection.ltr);

  const AppLanguage(this.locale, this.direction);

  final Locale locale;
  final TextDirection direction;

  static AppLanguage fromLocale(Locale locale) =>
      values.firstWhere((l) => l.locale.languageCode == locale.languageCode, orElse: () => arabic);

  String label(AppLocalizations l10n) => switch (this) {
        AppLanguage.arabic => l10n.settingsLanguageArabic,
        AppLanguage.english => l10n.settingsLanguageEnglish,
      };
}
