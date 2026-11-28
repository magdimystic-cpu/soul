import 'package:material_ui/material_ui.dart';

import '../theme/soul_theme.dart';
import '../theme/soul_tokens.dart';

enum SoulButtonVariant { primary, secondary, ghost }

/// The single button component of the design system.
/// Shows a spinner and blocks taps while [loading] is true.
class SoulButton extends StatelessWidget {
  const SoulButton({
    super.key,
    required this.label,
    required this.onPressed,
    this.variant = SoulButtonVariant.primary,
    this.icon,
    this.loading = false,
    this.expand = true,
  });

  final String label;
  final VoidCallback? onPressed;
  final SoulButtonVariant variant;
  final IconData? icon;
  final bool loading;
  final bool expand;

  @override
  Widget build(BuildContext context) {
    final colors = context.soulColors;
    final effectiveOnPressed = loading ? null : onPressed;

    final Widget content = AnimatedSwitcher(
      duration: SoulMotion.fast,
      child: loading
          ? SizedBox(
              key: const ValueKey('loading'),
              width: 22,
              height: 22,
              child: CircularProgressIndicator(
                strokeWidth: 2.4,
                color: variant == SoulButtonVariant.primary ? colors.background : colors.gold,
              ),
            )
          : Row(
              key: const ValueKey('label'),
              mainAxisSize: MainAxisSize.min,
              children: [
                if (icon != null) ...[
                  Icon(icon, size: 20),
                  const SizedBox(width: SoulSpacing.sm),
                ],
                Flexible(child: Text(label, overflow: TextOverflow.ellipsis)),
              ],
            ),
    );

    final Widget button = switch (variant) {
      SoulButtonVariant.primary => FilledButton(onPressed: effectiveOnPressed, child: content),
      SoulButtonVariant.secondary => OutlinedButton(onPressed: effectiveOnPressed, child: content),
      SoulButtonVariant.ghost => TextButton(onPressed: effectiveOnPressed, child: content),
    };

    return Semantics(
      button: true,
      enabled: effectiveOnPressed != null,
      child: expand ? SizedBox(width: double.infinity, child: button) : button,
    );
  }
}
