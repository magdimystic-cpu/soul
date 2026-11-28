import 'package:flutter/services.dart';
import 'package:material_ui/material_ui.dart';

import '../localization/l10n.dart';
import '../theme/soul_tokens.dart';

/// Labeled text input with validation, password visibility toggle and
/// direction control (emails/usernames stay LTR inside Arabic layouts).
class SoulTextField extends StatefulWidget {
  const SoulTextField({
    super.key,
    required this.label,
    this.controller,
    this.hint,
    this.prefixIcon,
    this.validator,
    this.keyboardType,
    this.textInputAction,
    this.obscure = false,
    this.forceLtr = false,
    this.autofillHints,
    this.onFieldSubmitted,
    this.inputFormatters,
    this.enabled = true,
  });

  final String label;
  final TextEditingController? controller;
  final String? hint;
  final IconData? prefixIcon;
  final FormFieldValidator<String>? validator;
  final TextInputType? keyboardType;
  final TextInputAction? textInputAction;
  final bool obscure;
  final bool forceLtr;
  final Iterable<String>? autofillHints;
  final ValueChanged<String>? onFieldSubmitted;
  final List<TextInputFormatter>? inputFormatters;
  final bool enabled;

  @override
  State<SoulTextField> createState() => _SoulTextFieldState();
}

class _SoulTextFieldState extends State<SoulTextField> {
  late bool _hidden = widget.obscure;

  @override
  Widget build(BuildContext context) {
    final theme = Theme.of(context);
    return Column(
      crossAxisAlignment: CrossAxisAlignment.start,
      children: [
        Text(widget.label, style: theme.textTheme.labelLarge),
        const SizedBox(height: SoulSpacing.sm),
        TextFormField(
          controller: widget.controller,
          enabled: widget.enabled,
          validator: widget.validator,
          keyboardType: widget.keyboardType,
          textInputAction: widget.textInputAction,
          obscureText: _hidden,
          autocorrect: !widget.obscure && !widget.forceLtr,
          enableSuggestions: !widget.obscure,
          autofillHints: widget.autofillHints,
          onFieldSubmitted: widget.onFieldSubmitted,
          inputFormatters: widget.inputFormatters,
          textDirection: widget.forceLtr ? TextDirection.ltr : null,
          autovalidateMode: AutovalidateMode.onUserInteraction,
          decoration: InputDecoration(
            hintText: widget.hint,
            prefixIcon: widget.prefixIcon != null ? Icon(widget.prefixIcon, size: 20) : null,
            suffixIcon: widget.obscure
                ? IconButton(
                    tooltip: _hidden ? context.l10n.commonShowPassword : context.l10n.commonHidePassword,
                    icon: Icon(_hidden ? Icons.visibility_outlined : Icons.visibility_off_outlined),
                    onPressed: () => setState(() => _hidden = !_hidden),
                  )
                : null,
          ),
        ),
      ],
    );
  }
}
