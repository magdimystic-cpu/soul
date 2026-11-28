import 'package:flutter_riverpod/flutter_riverpod.dart';
import 'package:go_router/go_router.dart';
import 'package:material_ui/material_ui.dart';

import '../../../core/errors/error_mapper.dart';
import '../../../core/errors/failure.dart';
import '../../../core/localization/l10n.dart';
import '../../../core/routing/routes.dart';
import '../../../core/theme/soul_theme.dart';
import '../../../core/theme/soul_tokens.dart';
import '../../../core/widgets/soul_button.dart';
import '../../../core/widgets/soul_text_field.dart';
import '../data/api_auth_repository.dart';
import '../domain/auth_repository.dart';
import '../domain/auth_validators.dart';
import 'auth_form_support.dart';

class RegisterScreen extends ConsumerStatefulWidget {
  const RegisterScreen({super.key});

  @override
  ConsumerState<RegisterScreen> createState() => _RegisterScreenState();
}

class _RegisterScreenState extends ConsumerState<RegisterScreen> {
  final _formKey = GlobalKey<FormState>();
  final _displayName = TextEditingController();
  final _username = TextEditingController();
  final _email = TextEditingController();
  final _password = TextEditingController();
  final _confirm = TextEditingController();
  bool _ageConfirmed = false;
  bool _ageError = false;
  bool _submitting = false;
  Failure? _failure;

  @override
  void dispose() {
    for (final c in [_displayName, _username, _email, _password, _confirm]) {
      c.dispose();
    }
    super.dispose();
  }

  Future<void> _submit() async {
    FocusScope.of(context).unfocus();
    final formValid = _formKey.currentState?.validate() ?? false;
    setState(() => _ageError = !_ageConfirmed);
    if (!formValid || !_ageConfirmed) return;

    setState(() {
      _submitting = true;
      _failure = null;
    });
    try {
      await ref.read(authRepositoryProvider).register(
            RegisterRequest(
              email: _email.text,
              username: _username.text,
              displayName: _displayName.text,
              password: _password.text,
              ageConfirmed: _ageConfirmed,
            ),
          );
      if (mounted) context.go(Routes.rooms);
    } catch (error, stack) {
      if (mounted) setState(() => _failure = mapError(error, stack));
    } finally {
      if (mounted) setState(() => _submitting = false);
    }
  }

  @override
  Widget build(BuildContext context) {
    final l10n = context.l10n;
    final colors = context.soulColors;
    final text = Theme.of(context).textTheme;
    const gap = SizedBox(height: SoulSpacing.lg);

    return AuthScaffold(
      title: l10n.authRegisterTitle,
      subtitle: l10n.authRegisterSubtitle,
      children: [
        Form(
          key: _formKey,
          child: AutofillGroup(
            child: Column(
              children: [
                SoulTextField(
                  label: l10n.authDisplayName,
                  controller: _displayName,
                  prefixIcon: Icons.badge_outlined,
                  textInputAction: TextInputAction.next,
                  autofillHints: const [AutofillHints.name],
                  validator: (v) => authErrorText(l10n, AuthValidators.requiredText(v)),
                ),
                gap,
                SoulTextField(
                  label: l10n.authUsername,
                  controller: _username,
                  prefixIcon: Icons.alternate_email_rounded,
                  textInputAction: TextInputAction.next,
                  autofillHints: const [AutofillHints.newUsername],
                  forceLtr: true,
                  validator: (v) => authErrorText(l10n, AuthValidators.username(v)),
                ),
                gap,
                SoulTextField(
                  label: l10n.authEmail,
                  controller: _email,
                  prefixIcon: Icons.mail_outline_rounded,
                  keyboardType: TextInputType.emailAddress,
                  textInputAction: TextInputAction.next,
                  autofillHints: const [AutofillHints.email],
                  forceLtr: true,
                  validator: (v) => authErrorText(l10n, AuthValidators.email(v)),
                ),
                gap,
                SoulTextField(
                  label: l10n.authPassword,
                  controller: _password,
                  prefixIcon: Icons.lock_outline_rounded,
                  obscure: true,
                  forceLtr: true,
                  textInputAction: TextInputAction.next,
                  autofillHints: const [AutofillHints.newPassword],
                  validator: (v) => authErrorText(l10n, AuthValidators.newPassword(v)),
                ),
                gap,
                SoulTextField(
                  label: l10n.authConfirmPassword,
                  controller: _confirm,
                  prefixIcon: Icons.lock_reset_rounded,
                  obscure: true,
                  forceLtr: true,
                  textInputAction: TextInputAction.done,
                  validator: (v) => authErrorText(l10n, AuthValidators.confirmPassword(v, _password.text)),
                ),
              ],
            ),
          ),
        ),
        const SizedBox(height: SoulSpacing.md),
        CheckboxListTile(
          value: _ageConfirmed,
          onChanged: (v) => setState(() {
            _ageConfirmed = v ?? false;
            if (_ageConfirmed) _ageError = false;
          }),
          controlAffinity: ListTileControlAffinity.leading,
          contentPadding: EdgeInsets.zero,
          activeColor: colors.gold,
          title: Text(l10n.authAgeConfirm, style: text.bodyLarge),
          subtitle: _ageError ? Text(l10n.validationAge, style: TextStyle(color: colors.error)) : null,
        ),
        Text(l10n.authTermsNotice, style: text.bodySmall),
        const SizedBox(height: SoulSpacing.lg),
        if (_failure != null) ...[
          AuthFailureBanner(failure: _failure!),
          const SizedBox(height: SoulSpacing.lg),
        ],
        SoulButton(label: l10n.authRegisterButton, loading: _submitting, onPressed: _submit),
        const SizedBox(height: SoulSpacing.lg),
        Row(
          mainAxisAlignment: MainAxisAlignment.center,
          children: [
            Text(l10n.authHaveAccount, style: text.bodyMedium),
            TextButton(
              onPressed: () => context.pushReplacement(Routes.login),
              child: Text(l10n.authLoginTitle),
            ),
          ],
        ),
      ],
    );
  }
}
