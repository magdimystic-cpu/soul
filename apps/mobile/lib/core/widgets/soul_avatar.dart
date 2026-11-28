import 'package:material_ui/material_ui.dart';

import '../theme/soul_colors.dart';
import '../theme/soul_theme.dart';

/// Circular avatar: network image when available, otherwise initials on the
/// brand gradient. Optional gold "speaking" ring and online dot.
class SoulAvatar extends StatelessWidget {
  const SoulAvatar({
    super.key,
    required this.name,
    this.imageUrl,
    this.size = 48,
    this.online = false,
    this.speaking = false,
  });

  final String name;
  final String? imageUrl;
  final double size;
  final bool online;
  final bool speaking;

  String get _initials {
    final parts = name.trim().split(RegExp(r'\s+')).where((p) => p.isNotEmpty).toList();
    if (parts.isEmpty) return '?';
    final first = parts.first.characters.first;
    final second = parts.length > 1 ? parts[1].characters.first : '';
    return (first + second).toUpperCase();
  }

  @override
  Widget build(BuildContext context) {
    final colors = context.soulColors;
    final ring = speaking ? 3.0 : 0.0;
    final url = imageUrl;

    final Widget face = ClipOval(
      child: url != null && url.isNotEmpty
          ? Image.network(
              url,
              width: size,
              height: size,
              fit: BoxFit.cover,
              errorBuilder: (context, error, stack) => _initialsCircle(colors),
            )
          : _initialsCircle(colors),
    );

    return Semantics(
      label: name,
      image: true,
      child: SizedBox(
        width: size + ring * 2,
        height: size + ring * 2,
        child: Stack(
          clipBehavior: Clip.none,
          children: [
            Container(
              padding: EdgeInsets.all(ring),
              decoration: BoxDecoration(
                shape: BoxShape.circle,
                gradient: speaking ? colors.goldGradient : null,
              ),
              child: face,
            ),
            if (online)
              PositionedDirectional(
                end: 0,
                bottom: 0,
                child: Container(
                  width: size * 0.26,
                  height: size * 0.26,
                  decoration: BoxDecoration(
                    color: colors.success,
                    shape: BoxShape.circle,
                    border: Border.all(color: colors.background, width: 2),
                  ),
                ),
              ),
          ],
        ),
      ),
    );
  }

  Widget _initialsCircle(SoulColors colors) {
    return Container(
      width: size,
      height: size,
      alignment: Alignment.center,
      decoration: BoxDecoration(shape: BoxShape.circle, gradient: colors.brandGradient),
      child: Text(
        _initials,
        style: TextStyle(
          color: colors.gold,
          fontWeight: FontWeight.w700,
          fontSize: size * 0.36,
        ),
      ),
    );
  }
}
