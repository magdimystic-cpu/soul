import 'package:material_ui/material_ui.dart';

import '../theme/soul_theme.dart';
import '../theme/soul_tokens.dart';

/// Rounded surface used for every grouped piece of content.
class SoulCard extends StatelessWidget {
  const SoulCard({
    super.key,
    required this.child,
    this.onTap,
    this.padding = const EdgeInsets.all(SoulSpacing.lg),
    this.gradient = false,
    this.semanticLabel,
  });

  final Widget child;
  final VoidCallback? onTap;
  final EdgeInsetsGeometry padding;

  /// Uses the purple brand gradient instead of the flat card color.
  final bool gradient;
  final String? semanticLabel;

  @override
  Widget build(BuildContext context) {
    final colors = context.soulColors;
    final radius = BorderRadius.circular(SoulRadius.lg);
    return Semantics(
      label: semanticLabel,
      button: onTap != null,
      container: true,
      child: Material(
        color: Colors.transparent,
        child: Ink(
          decoration: BoxDecoration(
            color: gradient ? null : colors.card,
            gradient: gradient ? colors.brandGradient : null,
            borderRadius: radius,
            border: Border.all(
              color: gradient ? colors.gold.withValues(alpha: 0.25) : colors.border.withValues(alpha: 0.6),
            ),
          ),
          child: InkWell(
            onTap: onTap,
            borderRadius: radius,
            child: Padding(padding: padding, child: child),
          ),
        ),
      ),
    );
  }
}
