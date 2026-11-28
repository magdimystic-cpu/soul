import 'package:material_ui/material_ui.dart';

import '../../../core/theme/soul_theme.dart';
import '../../../core/widgets/soul_avatar.dart';
import '../domain/avatar_frame.dart';

/// Avatar wrapped in a purchasable frame: sweep-gradient ring + emblem on top.
class FramedAvatar extends StatelessWidget {
  const FramedAvatar({super.key, required this.name, required this.frame, this.imageUrl, this.size = 64});

  final String name;
  final String? imageUrl;
  final AvatarFrame? frame;
  final double size;

  @override
  Widget build(BuildContext context) {
    final f = frame;
    if (f == null) return SoulAvatar(name: name, imageUrl: imageUrl, size: size);

    final colors = context.soulColors;
    final ring = size * 0.09;
    return SizedBox(
      width: size + ring * 2,
      height: size + ring * 2 + size * 0.18,
      child: Stack(
        clipBehavior: Clip.none,
        alignment: Alignment.bottomCenter,
        children: [
          Container(
            padding: EdgeInsets.all(ring),
            decoration: BoxDecoration(
              shape: BoxShape.circle,
              gradient: SweepGradient(colors: [...f.colors, f.colors.first]),
              boxShadow: [BoxShadow(color: f.colors.first.withValues(alpha: 0.45), blurRadius: size * 0.25)],
            ),
            child: Container(
              padding: EdgeInsets.all(ring * 0.35),
              decoration: BoxDecoration(shape: BoxShape.circle, color: colors.background),
              child: SoulAvatar(name: name, imageUrl: imageUrl, size: size - ring * 0.7),
            ),
          ),
          Positioned(
            top: 0,
            child: Text(f.emblem, style: TextStyle(fontSize: size * 0.3)),
          ),
        ],
      ),
    );
  }
}
