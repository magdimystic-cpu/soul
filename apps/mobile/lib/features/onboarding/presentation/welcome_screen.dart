import 'package:flutter_riverpod/flutter_riverpod.dart';
import 'package:go_router/go_router.dart';
import 'package:material_ui/material_ui.dart';

import '../../../core/errors/error_mapper.dart';
import '../../../core/errors/failure.dart';
import '../../../core/localization/l10n.dart';
import '../../../core/routing/routes.dart';
import '../../../core/theme/soul_theme.dart';
import '../../../core/theme/soul_tokens.dart';
import '../../../core/widgets/soul_brand.dart';
import '../../../core/widgets/soul_button.dart';
import '../../../core/widgets/soul_feedback.dart';
import '../../authentication/data/api_auth_repository.dart';
import '../../authentication/presentation/auth_form_support.dart';

/// Sign-in entry: Google or phone number, after accepting the Terms and Privacy Policy.
/// Email stays available as a secondary option; preview mode explores demo content.
class WelcomeScreen extends ConsumerStatefulWidget {
  const WelcomeScreen({super.key});

  @override
  ConsumerState<WelcomeScreen> createState() => _WelcomeScreenState();
}

class _WelcomeScreenState extends ConsumerState<WelcomeScreen> {
  bool _agreed = false;
  bool _googleBusy = false;
  Failure? _failure;

  bool _requireAgreement() {
    if (_agreed) return true;
    showSoulNotice(context, context.l10n.welcomeAcceptFirst, type: SoulNoticeType.error);
    return false;
  }

  Future<void> _google() async {
    if (!_requireAgreement()) return;
    setState(() {
      _googleBusy = true;
      _failure = null;
    });
    try {
      await ref.read(authRepositoryProvider).signInWithGoogle();
      if (mounted) context.go(Routes.rooms);
    } catch (error, stack) {
      if (mounted) setState(() => _failure = mapError(error, stack));
    } finally {
      if (mounted) setState(() => _googleBusy = false);
    }
  }

  void _open(String route) {
    if (_requireAgreement()) context.push(route);
  }

  @override
  Widget build(BuildContext context) {
    final l10n = context.l10n;
    final colors = context.soulColors;
    final text = Theme.of(context).textTheme;

    return Scaffold(
      body: SoulBackground(
        child: SafeArea(
          child: LayoutBuilder(
            builder: (context, constraints) => SingleChildScrollView(
              padding: const EdgeInsets.all(SoulSpacing.xl),
              child: ConstrainedBox(
                constraints: BoxConstraints(minHeight: constraints.maxHeight - SoulSpacing.xl * 2),
                child: IntrinsicHeight(
                  child: Column(
                    crossAxisAlignment: CrossAxisAlignment.stretch,
                    children: [
                      const Spacer(flex: 2),
                      const Center(child: _GlowingLogo()),
                      const SizedBox(height: SoulSpacing.xl),
                      const Center(child: SoulWordmark(fontSize: 30)),
                      const SizedBox(height: SoulSpacing.sm),
                      Text(
                        l10n.welcomeSubtitle,
                        style: text.bodyLarge?.copyWith(color: colors.textSecondary),
                        textAlign: TextAlign.center,
                      ),
                      const Spacer(flex: 3),
                      _AuthOptionButton(
                        label: l10n.welcomeGoogle,
                        leading: const _GoogleMark(),
                        background: Colors.white,
                        foreground: const Color(0xFF1F1F1F),
                        busy: _googleBusy,
                        onPressed: _google,
                      ),
                      const SizedBox(height: SoulSpacing.md),
                      _AuthOptionButton(
                        label: l10n.welcomePhone,
                        leading: const Icon(Icons.phone_iphone_rounded, size: 22),
                        background: colors.gold,
                        foreground: colors.background,
                        onPressed: () => _open(Routes.phoneLogin),
                      ),
                      TextButton(
                        onPressed: () => _open(Routes.login),
                        child: Text(l10n.welcomeEmail),
                      ),
                      if (_failure != null) ...[
                        const SizedBox(height: SoulSpacing.sm),
                        AuthFailureBanner(failure: _failure!),
                      ],
                      const SizedBox(height: SoulSpacing.md),
                      _TermsAgreement(
                        value: _agreed,
                        onChanged: (value) => setState(() => _agreed = value),
                      ),
                      Text(
                        l10n.welcomeAgeNote,
                        style: text.bodySmall?.copyWith(color: colors.textSecondary),
                        textAlign: TextAlign.center,
                      ),
                      const SizedBox(height: SoulSpacing.sm),
                      SoulButton(
                        label: l10n.welcomePreview,
                        variant: SoulButtonVariant.ghost,
                        icon: Icons.visibility_outlined,
                        onPressed: () => context.go(Routes.rooms),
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

class _GlowingLogo extends StatelessWidget {
  const _GlowingLogo();

  @override
  Widget build(BuildContext context) {
    final colors = context.soulColors;
    return Container(
      padding: const EdgeInsets.all(SoulSpacing.lg),
      decoration: BoxDecoration(
        shape: BoxShape.circle,
        boxShadow: [
          BoxShadow(color: colors.purpleGlow.withValues(alpha: 0.45), blurRadius: 60, spreadRadius: 8),
          BoxShadow(color: colors.gold.withValues(alpha: 0.12), blurRadius: 90, spreadRadius: 20),
        ],
      ),
      child: const SoulLogo(size: 120),
    );
  }
}

class _AuthOptionButton extends StatelessWidget {
  const _AuthOptionButton({
    required this.label,
    required this.leading,
    required this.background,
    required this.foreground,
    required this.onPressed,
    this.busy = false,
  });

  final String label;
  final Widget leading;
  final Color background;
  final Color foreground;
  final VoidCallback onPressed;
  final bool busy;

  @override
  Widget build(BuildContext context) {
    return SizedBox(
      height: 54,
      child: FilledButton(
        style: FilledButton.styleFrom(
          backgroundColor: background,
          foregroundColor: foreground,
          shape: RoundedRectangleBorder(borderRadius: BorderRadius.circular(SoulRadius.pill)),
          textStyle: Theme.of(context).textTheme.titleMedium,
        ),
        onPressed: busy ? null : onPressed,
        child: busy
            ? SizedBox.square(
                dimension: 22,
                child: CircularProgressIndicator(strokeWidth: 2.5, color: foreground),
              )
            : Row(
                children: [
                  IconTheme.merge(data: IconThemeData(color: foreground), child: leading),
                  Expanded(child: Text(label, textAlign: TextAlign.center)),
                  const SizedBox(width: 24), // balances the leading mark so the label stays centered
                ],
              ),
      ),
    );
  }
}

/// Neutral "G" mark drawn in code (no third-party image assets bundled).
class _GoogleMark extends StatelessWidget {
  const _GoogleMark();

  @override
  Widget build(BuildContext context) {
    return Container(
      width: 24,
      height: 24,
      alignment: Alignment.center,
      decoration: BoxDecoration(
        shape: BoxShape.circle,
        border: Border.all(color: const Color(0xFFDADCE0)),
      ),
      child: const Text(
        'G',
        style: TextStyle(fontWeight: FontWeight.w800, fontSize: 14, color: Color(0xFF4285F4), height: 1),
      ),
    );
  }
}

class _TermsAgreement extends StatelessWidget {
  const _TermsAgreement({required this.value, required this.onChanged});

  final bool value;
  final ValueChanged<bool> onChanged;

  @override
  Widget build(BuildContext context) {
    final l10n = context.l10n;
    final colors = context.soulColors;
    final base = Theme.of(context).textTheme.bodySmall?.copyWith(color: colors.textSecondary);
    final link = base?.copyWith(color: colors.gold, fontWeight: FontWeight.w600);

    void showPending() => showSoulNotice(context, l10n.welcomeTermsPending);

    return Row(
      mainAxisAlignment: MainAxisAlignment.center,
      children: [
        Checkbox(
          value: value,
          onChanged: (checked) => onChanged(checked ?? false),
          activeColor: colors.gold,
          checkColor: colors.background,
          shape: const CircleBorder(),
        ),
        Flexible(
          child: Wrap(
            crossAxisAlignment: WrapCrossAlignment.center,
            children: [
              GestureDetector(
                onTap: () => onChanged(!value),
                child: Text(l10n.welcomeAgreePrefix, style: base),
              ),
              GestureDetector(onTap: showPending, child: Text(l10n.welcomeTerms, style: link)),
              Text(l10n.welcomeAnd, style: base),
              GestureDetector(onTap: showPending, child: Text(l10n.welcomePrivacy, style: link)),
            ],
          ),
        ),
      ],
    );
  }
}
