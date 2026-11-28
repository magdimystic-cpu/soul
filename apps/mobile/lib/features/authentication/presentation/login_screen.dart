import 'package:flutter_riverpod/flutter_riverpod.dart';
import 'package:go_router/go_router.dart';
import 'package:material_ui/material_ui.dart';

import '../../../core/errors/error_mapper.dart';
import '../../../core/errors/failure.dart';
import '../../../core/localization/l10n.dart';
import '../../../core/routing/routes.dart';
import '../../../core/theme/soul_tokens.dart';
import '../../../core/widgets/soul_button.dart';
import '../../../core/widgets/soul_feedback.dart';
import '../../../core/widgets/soul_text_field.dart';
import '../data/api_auth_repository.dart';
import '../domain/auth_repository.dart';
import '../domain/auth_validators.dart';
import 'auth_form_support.dart';

class LoginScreen extends ConsumerStatefulWidget {
  const LoginScreen({super.key});

  @override
  ConsumerState<LoginScreen> createState() => _LoginScreenState();
}

class _LoginScreenState extends ConsumerState<LoginScreen> {
  final _formKey = GlobalKey<FormState>();
  final _email = TextEditingController();
  final _password = TextEditingController();
  bool _submitting = false;
  Failure? _failure;

  @override
  void dispose() {
    _email.dispose();
    _password.dispose();
    super.dispose();
  }

  Future<void> _submit() async {
    FocusScope.of(context).unfocus();
    if (!(_formKey.currentState?.validate() ?? false)) return;
    setState(() {
      _submitting = true;
      _failure = null;
    });
    try {
      await ref
          .read(authRepositoryProvider)
          .login(LoginRequest(email: _email.text, password: _password.text));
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
    return AuthScaffold(
      title: l10n.authLoginTitle,
      subtitle: l10n.authLoginSubtitle,
      children: [
        Form(
          key: _formKey,
          child: AutofillGroup(
            child: Column(
              children: [
                SoulTextField(
                  label: l10n.authEmail,
                  controller: _email,
                  prefixIcon: Icons.alternate_email_rounded,
                  keyboardType: TextInputType.emailAddress,
                  textInputAction: TextInputAction.next,
                  autofillHints: const [AutofillHints.email],
                  forceLtr: true,
                  validator: (v) => authErrorText(l10n, AuthValidators.email(v)),
                ),
                const SizedBox(height: SoulSpacing.lg),
                SoulTextField(
                  label: l10n.authPassword,
                  controller: _password,
                  prefixIcon: Icons.lock_outline_rounded,
                  obscure: true,
                  forceLtr: true,
                  textInputAction: TextInputAction.done,
                  autofillHints: const [AutofillHints.password],
                  onFieldSubmitted: (_) => _submit(),
                  validator: (v) => authErrorText(l10n, AuthValidators.loginPassword(v)),
                ),
              ],
            ),
          ),
        ),
        Align(
          alignment: AlignmentDirectional.centerEnd,
          child: TextButton(
            onPressed: () => showSoulNotice(context, l10n.commonComingSoon),
            child: Text(l10n.authForgotPassword),
          ),
        ),
        const SizedBox(height: SoulSpacing.md),
        if (_failure != null) ...[
          AuthFailureBanner(failure: _failure!),
          const SizedBox(height: SoulSpacing.lg),
        ],
        SoulButton(label: l10n.authLoginButton, loading: _submitting, onPressed: _submit),
        const SizedBox(height: SoulSpacing.lg),
        Row(
          mainAxisAlignment: MainAxisAlignment.center,
          children: [
            Text(l10n.authNoAccount, style: Theme.of(context).textTheme.bodyMedium),
            TextButton(
              onPressed: () => context.pushReplacement(Routes.register),
              child: Text(l10n.authRegisterTitle),
            ),
          ],
        ),
      ],
    );
  }
}
