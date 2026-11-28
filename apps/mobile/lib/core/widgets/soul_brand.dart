import 'package:flutter_svg/flutter_svg.dart';
import 'package:material_ui/material_ui.dart';

import '../constants/app_constants.dart';
import '../localization/l10n.dart';
import '../theme/soul_theme.dart';
import '../theme/soul_tokens.dart';

/// The SOUL sound-wave mark (vector asset, see docs/design-system/brand).
class SoulLogo extends StatelessWidget {
  const SoulLogo({super.key, this.size = 96});

  final double size;

  @override
  Widget build(BuildContext context) {
    return SvgPicture.asset(
      AppConstants.brandMarkAsset,
      width: size,
      height: size,
      semanticsLabel: AppConstants.appName,
    );
  }
}

/// "SOUL" wordmark in the gold gradient. Always LTR, whatever the app locale.
class SoulWordmark extends StatelessWidget {
  const SoulWordmark({super.key, this.fontSize = 32});

  final double fontSize;

  @override
  Widget build(BuildContext context) {
    final colors = context.soulColors;
    return Directionality(
      textDirection: TextDirection.ltr,
      child: ShaderMask(
        shaderCallback: (bounds) => colors.goldGradient.createShader(bounds),
        child: Text(
          AppConstants.appName,
          style: TextStyle(
            fontFamily: SoulFonts.latin,
            fontSize: fontSize,
            fontWeight: FontWeight.w700,
            letterSpacing: fontSize * 0.35,
            color: Colors.white,
          ),
        ),
      ),
    );
  }
}

/// Full-screen brand background (vertical night gradient + soft purple glow).
class SoulBackground extends StatelessWidget {
  const SoulBackground({super.key, required this.child});

  final Widget child;

  @override
  Widget build(BuildContext context) {
    final colors = context.soulColors;
    return DecoratedBox(
      decoration: BoxDecoration(gradient: colors.backgroundGradient),
      child: Stack(
        children: [
          PositionedDirectional(
            top: -120,
            end: -80,
            child: IgnorePointer(
              child: Container(
                width: 320,
                height: 320,
                decoration: BoxDecoration(
                  shape: BoxShape.circle,
                  gradient: RadialGradient(
                    colors: [colors.purpleGlow.withValues(alpha: 0.35), Colors.transparent],
                  ),
                ),
              ),
            ),
          ),
          Positioned.fill(child: child),
        ],
      ),
    );
  }
}

/// Marks UI that renders demo data. Required on every screen using demo repositories.
class DemoBadge extends StatelessWidget {
  const DemoBadge({super.key});

  @override
  Widget build(BuildContext context) {
    final colors = context.soulColors;
    return Tooltip(
      message: context.l10n.commonDemoNotice,
      triggerMode: TooltipTriggerMode.tap,
      child: Container(
        padding: const EdgeInsets.symmetric(horizontal: SoulSpacing.sm + 2, vertical: SoulSpacing.xs),
        decoration: BoxDecoration(
          color: colors.gold.withValues(alpha: 0.12),
          borderRadius: BorderRadius.circular(SoulRadius.pill),
          border: Border.all(color: colors.gold.withValues(alpha: 0.4)),
        ),
        child: Row(
          mainAxisSize: MainAxisSize.min,
          children: [
            Icon(Icons.science_outlined, size: 14, color: colors.gold),
            const SizedBox(width: SoulSpacing.xs),
            Text(
              context.l10n.commonDemoBadge,
              style: TextStyle(color: colors.gold, fontSize: 11, fontWeight: FontWeight.w600),
            ),
          ],
        ),
      ),
    );
  }
}

/// Section title with an optional trailing action ("See all").
class SectionHeader extends StatelessWidget {
  const SectionHeader({super.key, required this.title, this.actionLabel, this.onAction, this.trailing});

  final String title;
  final String? actionLabel;
  final VoidCallback? onAction;
  final Widget? trailing;

  @override
  Widget build(BuildContext context) {
    return Padding(
      padding: const EdgeInsets.only(bottom: SoulSpacing.md),
      child: Row(
        children: [
          Expanded(child: Text(title, style: Theme.of(context).textTheme.titleLarge)),
          if (trailing != null) trailing!,
          if (actionLabel != null && onAction != null)
            TextButton(onPressed: onAction, child: Text(actionLabel!)),
        ],
      ),
    );
  }
}
