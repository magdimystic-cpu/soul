import 'package:flutter_riverpod/flutter_riverpod.dart';
import 'package:material_ui/material_ui.dart';

import 'core/localization/l10n.dart';
import 'core/localization/locale_controller.dart';
import 'core/routing/app_router.dart';
import 'core/theme/soul_theme.dart';

/// Root widget: theme, localization (Arabic RTL / English LTR) and routing.
class SoulApp extends ConsumerWidget {
  const SoulApp({super.key});

  @override
  Widget build(BuildContext context, WidgetRef ref) {
    final locale = ref.watch(localeControllerProvider);
    final router = ref.watch(appRouterProvider);
    final arabic = locale.languageCode == 'ar';

    return MaterialApp.router(
      title: 'SOUL',
      debugShowCheckedModeBanner: false,
      routerConfig: router,
      locale: locale,
      supportedLocales: SoulLocales.supported,
      localizationsDelegates: const [
        AppLocalizations.delegate,
        ...GlobalMaterialLocalizations.delegates,
      ],
      // Dark is the launch default; the light theme is built but not exposed yet.
      themeMode: ThemeMode.dark,
      theme: SoulTheme.dark(arabic: arabic),
      darkTheme: SoulTheme.dark(arabic: arabic),
    );
  }
}
