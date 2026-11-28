import 'package:flutter_riverpod/flutter_riverpod.dart';
import 'package:go_router/go_router.dart';
import 'package:material_ui/material_ui.dart';

import '../../../core/localization/l10n.dart';
import '../../../core/localization/locale_controller.dart';
import '../../../core/routing/routes.dart';
import '../../../core/theme/soul_theme.dart';
import '../../../core/theme/soul_tokens.dart';
import '../../../core/widgets/soul_brand.dart';
import '../../../core/widgets/soul_button.dart';
import '../data/onboarding_store.dart';

/// First screen on a new device. Picking a language applies it immediately
/// (the whole screen flips between RTL and LTR), then onboarding follows.
class LanguageScreen extends ConsumerWidget {
  const LanguageScreen({super.key});

  static const _options = [
    (locale: SoulLocales.arabic, native: 'العربية', english: 'Arabic'),
    (locale: SoulLocales.english, native: 'English', english: 'English'),
  ];

  Future<void> _continue(BuildContext context, WidgetRef ref) async {
    final store = ref.read(onboardingStoreProvider);
    await store.markLanguageChosen();
    if (context.mounted) context.go(store.isCompleted ? Routes.welcome : Routes.onboarding);
  }

  @override
  Widget build(BuildContext context, WidgetRef ref) {
    final l10n = context.l10n;
    final colors = context.soulColors;
    final text = Theme.of(context).textTheme;
    final current = ref.watch(localeControllerProvider);

    return Scaffold(
      body: SoulBackground(
        child: SafeArea(
          child: Padding(
            padding: const EdgeInsets.all(SoulSpacing.xl),
            child: Column(
              crossAxisAlignment: CrossAxisAlignment.stretch,
              children: [
                const SizedBox(height: SoulSpacing.xxl),
                const Center(child: SoulLogo(size: 88)),
                const SizedBox(height: SoulSpacing.xl),
                Text(l10n.languageTitle, style: text.headlineMedium, textAlign: TextAlign.center),
                const SizedBox(height: SoulSpacing.sm),
                Text(
                  l10n.languageSubtitle,
                  style: text.bodyMedium?.copyWith(color: colors.textSecondary),
                  textAlign: TextAlign.center,
                ),
                const SizedBox(height: SoulSpacing.xxl),
                for (final option in _options) ...[
                  _LanguageTile(
                    native: option.native,
                    secondary: option.english,
                    selected: current.languageCode == option.locale.languageCode,
                    onTap: () => ref.read(localeControllerProvider.notifier).setLocale(option.locale),
                  ),
                  const SizedBox(height: SoulSpacing.md),
                ],
                const Spacer(),
                SoulButton(label: l10n.commonContinue, onPressed: () => _continue(context, ref)),
              ],
            ),
          ),
        ),
      ),
    );
  }
}

class _LanguageTile extends StatelessWidget {
  const _LanguageTile({
    required this.native,
    required this.secondary,
    required this.selected,
    required this.onTap,
  });

  final String native;
  final String secondary;
  final bool selected;
  final VoidCallback onTap;

  @override
  Widget build(BuildContext context) {
    final colors = context.soulColors;
    final text = Theme.of(context).textTheme;
    final radius = BorderRadius.circular(SoulRadius.lg);

    return Semantics(
      selected: selected,
      button: true,
      child: Material(
        color: selected ? colors.purple.withValues(alpha: 0.35) : colors.card,
        borderRadius: radius,
        child: InkWell(
          borderRadius: radius,
          onTap: onTap,
          child: AnimatedContainer(
            duration: SoulMotion.fast,
            padding: const EdgeInsets.symmetric(horizontal: SoulSpacing.lg, vertical: SoulSpacing.lg),
            decoration: BoxDecoration(
              borderRadius: radius,
              border: Border.all(color: selected ? colors.gold : colors.border, width: selected ? 1.5 : 1),
            ),
            child: Row(
              children: [
                Expanded(
                  child: Column(
                    crossAxisAlignment: CrossAxisAlignment.start,
                    children: [
                      Text(native, style: text.titleLarge),
                      if (secondary != native)
                        Text(secondary, style: text.bodySmall?.copyWith(color: colors.textSecondary)),
                    ],
                  ),
                ),
                Icon(
                  selected ? Icons.check_circle_rounded : Icons.radio_button_unchecked_rounded,
                  color: selected ? colors.gold : colors.textSecondary,
                ),
              ],
            ),
          ),
        ),
      ),
    );
  }
}
