import 'package:material_ui/material_ui.dart';

import '../theme/soul_theme.dart';
import '../theme/soul_tokens.dart';

/// "VIP5"-style badge. Higher levels get warmer, richer gradients.
class VipBadge extends StatelessWidget {
  const VipBadge({super.key, required this.level});

  final int level;

  static List<Color> colorsFor(int level) => switch (level) {
        >= 7 => const [Color(0xFFFFE29A), Color(0xFFE6A23C), Color(0xFFB8641A)],
        >= 5 => const [Color(0xFFF3DDA2), Color(0xFFB8934A)],
        >= 3 => const [Color(0xFFB79CFF), Color(0xFF6B4FA8)],
        _ => const [Color(0xFF9FD8C3), Color(0xFF3E8F72)],
      };

  @override
  Widget build(BuildContext context) {
    if (level <= 0) return const SizedBox.shrink();
    return Directionality(
      textDirection: TextDirection.ltr,
      child: Container(
        padding: const EdgeInsets.symmetric(horizontal: 6, vertical: 1),
        decoration: BoxDecoration(
          gradient: LinearGradient(colors: colorsFor(level)),
          borderRadius: BorderRadius.circular(SoulRadius.pill),
        ),
        child: Text(
          'VIP$level',
          style: const TextStyle(
            color: Color(0xFF100D20),
            fontSize: 10,
            fontWeight: FontWeight.w800,
            fontStyle: FontStyle.italic,
            height: 1.3,
          ),
        ),
      ),
    );
  }
}

/// User level chip (activity level), e.g. "Lv.18".
class LevelBadge extends StatelessWidget {
  const LevelBadge({super.key, required this.level});

  final int level;

  @override
  Widget build(BuildContext context) {
    final colors = context.soulColors;
    return Directionality(
      textDirection: TextDirection.ltr,
      child: Container(
        padding: const EdgeInsets.symmetric(horizontal: 6, vertical: 1),
        decoration: BoxDecoration(
          color: colors.success.withValues(alpha: 0.2),
          borderRadius: BorderRadius.circular(SoulRadius.pill),
          border: Border.all(color: colors.success.withValues(alpha: 0.6)),
        ),
        child: Text(
          'Lv.$level',
          style: TextStyle(color: colors.success, fontSize: 10, fontWeight: FontWeight.w700, height: 1.3),
        ),
      ),
    );
  }
}
