import 'package:go_router/go_router.dart';
import 'package:material_ui/material_ui.dart';

import '../../../core/localization/l10n.dart';
import '../../../core/routing/routes.dart';
import '../../../core/theme/soul_theme.dart';
import '../../../core/theme/soul_tokens.dart';
import '../../../core/widgets/soul_brand.dart';
import '../../../core/widgets/soul_button.dart';

class WelcomeScreen extends StatelessWidget {
  const WelcomeScreen({super.key});

  @override
  Widget build(BuildContext context) {
    final l10n = context.l10n;
    final colors = context.soulColors;
    final text = Theme.of(context).textTheme;

    return Scaffold(
      body: SoulBackground(
        child: SafeArea(
          // Scrolls on short screens, fills the height (with spacers) on tall ones.
          child: LayoutBuilder(
            builder: (context, constraints) => SingleChildScrollView(
              padding: const EdgeInsets.all(SoulSpacing.xl),
              child: ConstrainedBox(
                constraints: BoxConstraints(minHeight: constraints.maxHeight - SoulSpacing.xl * 2),
                child: IntrinsicHeight(
                  child: Column(
                    children: [
                const Spacer(flex: 2),
                const SoulLogo(size: 120),
                const SizedBox(height: SoulSpacing.xl),
                const SoulWordmark(fontSize: 30),
                const SizedBox(height: SoulSpacing.xl),
                Text(l10n.welcomeTitle, style: text.headlineMedium, textAlign: TextAlign.center),
                const SizedBox(height: SoulSpacing.sm),
                Text(
                  l10n.welcomeSubtitle,
                  style: text.bodyLarge?.copyWith(color: colors.textSecondary),
                  textAlign: TextAlign.center,
                ),
                const Spacer(flex: 3),
                SoulButton(
                  label: l10n.welcomeCreateAccount,
                  onPressed: () => context.push(Routes.register),
                ),
                const SizedBox(height: SoulSpacing.md),
                SoulButton(
                  label: l10n.welcomeLogin,
                  variant: SoulButtonVariant.secondary,
                  onPressed: () => context.push(Routes.login),
                ),
                const SizedBox(height: SoulSpacing.sm),
                SoulButton(
                  label: l10n.welcomePreview,
                  variant: SoulButtonVariant.ghost,
                  icon: Icons.visibility_outlined,
                  onPressed: () => context.go(Routes.home),
                ),
                    ],
                  ),
                ),
              ),
            ),
          ),
        ),
      ),
    );
  }
}
