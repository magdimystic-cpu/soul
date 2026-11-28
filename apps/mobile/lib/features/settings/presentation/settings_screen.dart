import 'package:flutter_riverpod/flutter_riverpod.dart';
import 'package:go_router/go_router.dart';
import 'package:material_ui/material_ui.dart';

import '../../../core/config/app_config.dart';
import '../../../core/errors/error_mapper.dart';
import '../../../core/localization/l10n.dart';
import '../../../core/localization/locale_controller.dart';
import '../../../core/routing/routes.dart';
import '../../../core/theme/soul_theme.dart';
import '../../../core/theme/soul_tokens.dart';
import '../../../core/widgets/soul_card.dart';
import '../../../core/widgets/soul_feedback.dart';
import '../data/session_repository.dart';
import '../domain/app_language.dart';

class SettingsScreen extends ConsumerWidget {
  const SettingsScreen({super.key});

  static const String appVersion = '0.1.0';

  @override
  Widget build(BuildContext context, WidgetRef ref) {
    final l10n = context.l10n;
    final colors = context.soulColors;
    final current = AppLanguage.fromLocale(ref.watch(localeControllerProvider));

    return Scaffold(
      appBar: AppBar(title: Text(l10n.settingsTitle)),
      body: ListView(
        padding: const EdgeInsets.all(SoulSpacing.lg),
        children: [
          _SectionLabel(l10n.settingsLanguage),
          SoulCard(
            padding: EdgeInsets.zero,
            child: RadioGroup<AppLanguage>(
              groupValue: current,
              onChanged: (value) {
                if (value != null) {
                  ref.read(localeControllerProvider.notifier).setLocale(value.locale);
                }
              },
              child: Column(
                children: [
                  for (final language in AppLanguage.values)
                    RadioListTile<AppLanguage>(
                      value: language,
                      title: Text(language.label(l10n)),
                      activeColor: colors.gold,
                    ),
                ],
              ),
            ),
          ),
          const SizedBox(height: SoulSpacing.xl),
          _SectionLabel(l10n.settingsTheme),
          SoulCard(
            padding: EdgeInsets.zero,
            child: Column(
              children: [
                ListTile(
                  leading: const Icon(Icons.dark_mode_rounded),
                  title: Text(l10n.settingsThemeDark),
                  trailing: Icon(Icons.check_rounded, color: colors.gold),
                ),
                ListTile(
                  enabled: false,
                  leading: const Icon(Icons.light_mode_outlined),
                  title: Text(l10n.settingsThemeLightSoon),
                ),
              ],
            ),
          ),
          const SizedBox(height: SoulSpacing.xl),
          SoulCard(
            padding: EdgeInsets.zero,
            child: Column(
              children: [
                _ComingSoonTile(icon: Icons.shield_outlined, label: l10n.settingsPrivacy),
                _ComingSoonTile(icon: Icons.notifications_outlined, label: l10n.settingsNotifications),
                ListTile(
                  leading: const Icon(Icons.info_outline_rounded),
                  title: Text(l10n.settingsAbout),
                  subtitle: Text(
                    '${l10n.settingsVersion(appVersion)} · ${AppConfig.environment}',
                    textDirection: TextDirection.ltr,
                  ),
                ),
              ],
            ),
          ),
          const SizedBox(height: SoulSpacing.xl),
          SoulCard(
            padding: EdgeInsets.zero,
            child: ListTile(
              leading: Icon(Icons.logout_rounded, color: colors.error),
              title: Text(l10n.settingsLogout, style: TextStyle(color: colors.error)),
              onTap: () => _signOut(context, ref),
            ),
          ),
        ],
      ),
    );
  }

  Future<void> _signOut(BuildContext context, WidgetRef ref) async {
    final l10n = context.l10n;
    final confirmed = await showSoulConfirmDialog(
      context,
      title: l10n.settingsLogoutConfirm,
      confirmLabel: l10n.settingsLogout,
      cancelLabel: l10n.commonCancel,
      destructive: true,
    );
    if (!confirmed || !context.mounted) return;
    try {
      await ref.read(sessionRepositoryProvider).signOut();
      if (context.mounted) context.go(Routes.welcome);
    } catch (error, stack) {
      if (context.mounted) {
        showSoulNotice(context, failureMessage(mapError(error, stack), l10n), type: SoulNoticeType.error);
      }
    }
  }
}

class _SectionLabel extends StatelessWidget {
  const _SectionLabel(this.text);

  final String text;

  @override
  Widget build(BuildContext context) => Padding(
        padding: const EdgeInsetsDirectional.only(start: SoulSpacing.xs, bottom: SoulSpacing.sm),
        child: Text(text, style: Theme.of(context).textTheme.labelMedium),
      );
}

class _ComingSoonTile extends StatelessWidget {
  const _ComingSoonTile({required this.icon, required this.label});

  final IconData icon;
  final String label;

  @override
  Widget build(BuildContext context) => ListTile(
        leading: Icon(icon),
        title: Text(label),
        trailing: Text(context.l10n.commonComingSoon, style: Theme.of(context).textTheme.labelMedium),
        onTap: () => showSoulNotice(context, context.l10n.commonComingSoon),
      );
}
