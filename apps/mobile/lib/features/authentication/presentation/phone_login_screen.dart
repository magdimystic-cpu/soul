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
import '../../../core/constants/countries.dart';
import '../domain/dial_codes.dart';
import 'auth_form_support.dart';

/// Phone sign-in, step 1: country code + number → request an SMS code.
/// Until the live server exists the request ends in a clear notice (never fake success).
class PhoneLoginScreen extends ConsumerStatefulWidget {
  const PhoneLoginScreen({super.key});

  @override
  ConsumerState<PhoneLoginScreen> createState() => _PhoneLoginScreenState();
}

class _PhoneLoginScreenState extends ConsumerState<PhoneLoginScreen> {
  final _formKey = GlobalKey<FormState>();
  final _number = TextEditingController();
  Country _country = DialCodes.yemen;
  bool _submitting = false;
  Failure? _failure;

  @override
  void dispose() {
    _number.dispose();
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
          .requestPhoneCode(PhoneCodeRequest(phoneE164: PhoneNumbers.e164(_country.dialCode, _number.text)));
      // Code verification ships with the live server; reaching here means the API accepted it.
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

    return AuthScaffold(
      title: l10n.phoneTitle,
      subtitle: l10n.phoneSubtitle,
      children: [
        Form(
          key: _formKey,
          // Phone numbers always read left-to-right, also in Arabic.
          child: Directionality(
            textDirection: TextDirection.ltr,
            child: Row(
              crossAxisAlignment: CrossAxisAlignment.start,
              children: [
                Container(
                  height: 56,
                  padding: const EdgeInsets.symmetric(horizontal: SoulSpacing.sm),
                  decoration: BoxDecoration(
                    color: colors.card,
                    borderRadius: BorderRadius.circular(SoulRadius.md),
                    border: Border.all(color: colors.border),
                  ),
                  child: DropdownButtonHideUnderline(
                    child: DropdownButton<Country>(
                      value: _country,
                      dropdownColor: colors.card,
                      menuMaxHeight: 420,
                      // Closed: flag + code. Open: flag, code and country name.
                      selectedItemBuilder: (context) => [
                        for (final code in DialCodes.all) Center(child: Text('${code.flag}  ${code.dialCode}')),
                      ],
                      borderRadius: BorderRadius.circular(SoulRadius.md),
                      items: [
                        for (final code in DialCodes.all)
                          DropdownMenuItem(
                            value: code,
                            child: Text('${code.flag}  ${code.dialCode}  ${code.localizedName(Localizations.localeOf(context).languageCode)}'),
                          ),
                      ],
                      onChanged: (code) => setState(() => _country = code ?? _country),
                    ),
                  ),
                ),
                const SizedBox(width: SoulSpacing.sm),
                Expanded(
                  child: SoulTextField(
                    label: l10n.phoneNumber,
                    controller: _number,
                    prefixIcon: Icons.phone_iphone_rounded,
                    keyboardType: TextInputType.phone,
                    textInputAction: TextInputAction.done,
                    autofillHints: const [AutofillHints.telephoneNumberNational],
                    forceLtr: true,
                    onFieldSubmitted: (_) => _submit(),
                    validator: (v) => authErrorText(l10n, AuthValidators.phone(v)),
                  ),
                ),
              ],
            ),
          ),
        ),
        const SizedBox(height: SoulSpacing.xl),
        if (_failure != null) ...[
          AuthFailureBanner(failure: _failure!),
          const SizedBox(height: SoulSpacing.lg),
        ],
        SoulButton(label: l10n.phoneSendCode, loading: _submitting, onPressed: _submit),
      ],
    );
  }
}
