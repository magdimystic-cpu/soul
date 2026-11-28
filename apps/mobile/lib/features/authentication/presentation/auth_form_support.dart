import 'package:go_router/go_router.dart';
import 'package:material_ui/material_ui.dart';

import '../../../core/constants/app_constants.dart';
import '../../../core/errors/error_mapper.dart';
import '../../../core/errors/failure.dart';
import '../../../core/localization/l10n.dart';
import '../../../core/routing/routes.dart';
import '../../../core/theme/soul_theme.dart';
import '../../../core/theme/soul_tokens.dart';
import '../../../core/widgets/soul_brand.dart';
import '../../../core/widgets/soul_button.dart';
import '../domain/auth_validators.dart';

/// Maps validator error keys to localized messages.
String? authErrorText(AppLocalizations l10n, AuthFieldError? error) => switch (error) {
      null => null,
      AuthFieldError.required => l10n.validationRequired,
      AuthFieldError.invalidEmail => l10n.validationEmail,
      AuthFieldError.passwordTooShort => l10n.validationPasswordLength(AppConstants.minPasswordLength),
      AuthFieldError.passwordTooWeak => l10n.validationPasswordStrength,
      AuthFieldError.passwordMismatch => l10n.validationPasswordMatch,
      AuthFieldError.invalidPhone => l10n.validationPhone,
      AuthFieldError.invalidUsername =>
        l10n.validationUsername(AppConstants.minUsernameLength, AppConstants.maxUsernameLength),
    };

/// Shared layout for the authentication screens.
class AuthScaffold extends StatelessWidget {
  const AuthScaffold({super.key, required this.title, required this.subtitle, required this.children});

  final String title;
  final String subtitle;
  final List<Widget> children;

  @override
  Widget build(BuildContext context) {
    final text = Theme.of(context).textTheme;
    return Scaffold(
      appBar: AppBar(),
      body: SoulBackground(
        child: SafeArea(
          top: false,
          child: SingleChildScrollView(
            padding: const EdgeInsets.fromLTRB(SoulSpacing.xl, 0, SoulSpacing.xl, SoulSpacing.xl),
            child: Column(
              crossAxisAlignment: CrossAxisAlignment.stretch,
              children: [
                const Align(alignment: AlignmentDirectional.centerStart, child: SoulLogo(size: 56)),
                const SizedBox(height: SoulSpacing.lg),
                Text(title, style: text.headlineMedium),
                const SizedBox(height: SoulSpacing.xs),
                Text(subtitle, style: text.bodyMedium),
                const SizedBox(height: SoulSpacing.xxl),
                ...children,
              ],
            ),
          ),
        ),
      ),
    );
  }
}

/// Shown after a submit attempt. When the endpoint is not available yet (Phase 01),
/// it explains why and offers preview mode instead of pretending to sign in.
class AuthFailureBanner extends StatelessWidget {
  const AuthFailureBanner({super.key, required this.failure});

  final Failure failure;

  @override
  Widget build(BuildContext context) {
    final l10n = context.l10n;
    final colors = context.soulColors;
    final phaseNotice = failure is NotAvailableFailure || failure is NetworkFailure;
    final tint = phaseNotice ? colors.gold : colors.error;

    return Container(
      padding: const EdgeInsets.all(SoulSpacing.lg),
      decoration: BoxDecoration(
        color: tint.withValues(alpha: 0.08),
        borderRadius: BorderRadius.circular(SoulRadius.lg),
        border: Border.all(color: tint.withValues(alpha: 0.4)),
      ),
      child: Column(
        crossAxisAlignment: CrossAxisAlignment.stretch,
        children: [
          Row(
            crossAxisAlignment: CrossAxisAlignment.start,
            children: [
              Icon(phaseNotice ? Icons.info_outline_rounded : Icons.error_outline_rounded, color: tint),
              const SizedBox(width: SoulSpacing.md),
              Expanded(
                child: Text(
                  phaseNotice ? l10n.authPhaseNotice : failureMessage(failure, l10n),
                  style: TextStyle(color: colors.textPrimary),
                ),
              ),
            ],
          ),
          if (phaseNotice) ...[
            const SizedBox(height: SoulSpacing.md),
            SoulButton(
              label: l10n.authContinuePreview,
              variant: SoulButtonVariant.secondary,
              icon: Icons.visibility_outlined,
              onPressed: () => context.go(Routes.rooms),
            ),
          ],
        ],
      ),
    );
  }
}
