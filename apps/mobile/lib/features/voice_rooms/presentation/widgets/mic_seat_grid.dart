import 'package:material_ui/material_ui.dart';

import '../../../../core/localization/l10n.dart';
import '../../../../core/theme/soul_theme.dart';
import '../../../../core/theme/soul_tokens.dart';
import '../../../../core/widgets/soul_avatar.dart';
import '../../../store/domain/avatar_frame.dart';
import '../../../store/presentation/framed_avatar.dart';
import '../../domain/voice_room.dart';

/// Resolves an equipped frame id to a frame (null = no frame).
typedef FrameResolver = AvatarFrame? Function(String? frameId);

/// The room stage: 16–20 numbered mic seats. Taken seats show the speaker (with their
/// frame when [frameOf] is given), free seats show a mic. 4 columns for 16 seats, 5 above.
class MicSeatGrid extends StatelessWidget {
  const MicSeatGrid({super.key, required this.room, this.onSeatTap, this.frameOf, this.onDark = false});

  final VoiceRoom room;

  /// Called with the 1-based seat number.
  final ValueChanged<int>? onSeatTap;
  final FrameResolver? frameOf;

  /// Seats drawn over a room background image (lighter labels).
  final bool onDark;

  @override
  Widget build(BuildContext context) {
    final seats = room.seatCount;
    final columns = seats > 16 ? 5 : 4;
    return GridView.builder(
      shrinkWrap: true,
      padding: EdgeInsets.zero,
      physics: const NeverScrollableScrollPhysics(),
      itemCount: seats,
      gridDelegate: SliverGridDelegateWithFixedCrossAxisCount(
        crossAxisCount: columns,
        mainAxisSpacing: SoulSpacing.sm,
        crossAxisSpacing: SoulSpacing.xs,
        childAspectRatio: columns == 4 ? 0.78 : 0.68,
      ),
      itemBuilder: (context, index) {
        final speaker = index < room.speakers.length ? room.speakers[index] : null;
        return _Seat(
          number: index + 1,
          speaker: speaker,
          frame: frameOf?.call(speaker?.frameId),
          avatarSize: columns == 4 ? 54 : 44,
          onDark: onDark,
          onTap: onSeatTap == null ? null : () => onSeatTap!(index + 1),
        );
      },
    );
  }
}

class _Seat extends StatelessWidget {
  const _Seat({
    required this.number,
    required this.speaker,
    required this.frame,
    required this.avatarSize,
    required this.onDark,
    this.onTap,
  });

  final int number;
  final RoomSpeaker? speaker;
  final AvatarFrame? frame;
  final double avatarSize;
  final bool onDark;
  final VoidCallback? onTap;

  @override
  Widget build(BuildContext context) {
    final colors = context.soulColors;
    final l10n = context.l10n;
    final occupant = speaker;
    final labelStyle = TextStyle(
      fontSize: 11,
      color: onDark ? Colors.white.withValues(alpha: 0.75) : colors.textSecondary,
      height: 1.2,
    );

    final Widget circle;
    if (occupant == null) {
      circle = Container(
        width: avatarSize,
        height: avatarSize,
        decoration: BoxDecoration(
          shape: BoxShape.circle,
          color: onDark ? Colors.black.withValues(alpha: 0.35) : colors.backgroundSecondary,
          border: Border.all(color: onDark ? Colors.white24 : colors.border, width: 1.5),
        ),
        child: Icon(Icons.mic_none_rounded, color: labelStyle.color, size: avatarSize * 0.42),
      );
    } else if (frame != null) {
      // Framed avatars are larger than the seat circle: scale them into the same box.
      circle = SizedBox(
        width: avatarSize * 1.25,
        height: avatarSize * 1.25,
        child: FittedBox(child: FramedAvatar(name: occupant.displayName, imageUrl: occupant.avatarUrl, frame: frame, size: 80)),
      );
    } else {
      circle = SoulAvatar(
        name: occupant.displayName,
        imageUrl: occupant.avatarUrl,
        size: avatarSize,
        speaking: occupant.isSpeaking,
      );
    }

    return Semantics(
      button: onTap != null,
      label: occupant?.displayName ?? l10n.roomsEmptySeat(number),
      child: InkWell(
        borderRadius: BorderRadius.circular(SoulRadius.md),
        onTap: onTap,
        child: Column(
          mainAxisAlignment: MainAxisAlignment.end,
          children: [
            Stack(
              clipBehavior: Clip.none,
              alignment: Alignment.center,
              children: [
                circle,
                if (occupant?.isHost ?? false)
                  PositionedDirectional(
                    bottom: -2,
                    end: -2,
                    child: Icon(Icons.workspace_premium_rounded, size: 18, color: colors.gold),
                  ),
                if (occupant != null && occupant.isSpeaking && frame != null)
                  PositionedDirectional(
                    bottom: 0,
                    start: 0,
                    child: Icon(Icons.graphic_eq_rounded, size: 16, color: colors.gold),
                  ),
              ],
            ),
            const SizedBox(height: SoulSpacing.xs),
            Text(
              occupant?.displayName ?? '$number',
              maxLines: 1,
              overflow: TextOverflow.ellipsis,
              textAlign: TextAlign.center,
              style: occupant != null
                  ? labelStyle.copyWith(color: onDark ? Colors.white : colors.textPrimary)
                  : labelStyle,
            ),
          ],
        ),
      ),
    );
  }
}
