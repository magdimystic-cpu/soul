import 'package:material_ui/material_ui.dart';

import '../../../../core/localization/l10n.dart';
import '../../../../core/theme/soul_theme.dart';
import '../../../../core/theme/soul_tokens.dart';
import '../../../../core/widgets/soul_avatar.dart';
import '../../domain/voice_room.dart';

/// The room stage: 16–20 numbered mic seats. Taken seats show the speaker,
/// free seats show a mic. 4 columns for 16 seats, 5 columns above that.
class MicSeatGrid extends StatelessWidget {
  const MicSeatGrid({super.key, required this.room, this.onSeatTap});

  final VoiceRoom room;

  /// Called with the 1-based seat number.
  final ValueChanged<int>? onSeatTap;

  @override
  Widget build(BuildContext context) {
    final seats = room.seatCount;
    final columns = seats > 16 ? 5 : 4;
    return GridView.builder(
      shrinkWrap: true,
      physics: const NeverScrollableScrollPhysics(),
      itemCount: seats,
      gridDelegate: SliverGridDelegateWithFixedCrossAxisCount(
        crossAxisCount: columns,
        mainAxisSpacing: SoulSpacing.md,
        crossAxisSpacing: SoulSpacing.sm,
        childAspectRatio: columns == 4 ? 0.82 : 0.7,
      ),
      itemBuilder: (context, index) {
        final speaker = index < room.speakers.length ? room.speakers[index] : null;
        return _Seat(
          number: index + 1,
          speaker: speaker,
          avatarSize: columns == 4 ? 56 : 46,
          onTap: onSeatTap == null ? null : () => onSeatTap!(index + 1),
        );
      },
    );
  }
}

class _Seat extends StatelessWidget {
  const _Seat({required this.number, required this.speaker, required this.avatarSize, this.onTap});

  final int number;
  final RoomSpeaker? speaker;
  final double avatarSize;
  final VoidCallback? onTap;

  @override
  Widget build(BuildContext context) {
    final colors = context.soulColors;
    final l10n = context.l10n;
    final occupant = speaker;
    final labelStyle = TextStyle(fontSize: 11, color: colors.textSecondary, height: 1.2);

    final Widget circle = occupant != null
        ? SoulAvatar(
            name: occupant.displayName,
            imageUrl: occupant.avatarUrl,
            size: avatarSize,
            speaking: occupant.isSpeaking,
          )
        : Container(
            width: avatarSize,
            height: avatarSize,
            decoration: BoxDecoration(
              shape: BoxShape.circle,
              color: colors.backgroundSecondary,
              border: Border.all(color: colors.border, width: 1.5),
            ),
            child: Icon(Icons.mic_none_rounded, color: colors.textSecondary, size: avatarSize * 0.42),
          );

    return Semantics(
      button: onTap != null,
      label: occupant?.displayName ?? l10n.roomsEmptySeat(number),
      child: InkWell(
        borderRadius: BorderRadius.circular(SoulRadius.md),
        onTap: onTap,
        child: Column(
          mainAxisAlignment: MainAxisAlignment.center,
          children: [
            Stack(
              clipBehavior: Clip.none,
              alignment: Alignment.center,
              children: [
                circle,
                if (occupant?.isHost ?? false)
                  PositionedDirectional(
                    top: -6,
                    end: -2,
                    child: Icon(Icons.workspace_premium_rounded, size: 18, color: colors.gold),
                  ),
              ],
            ),
            const SizedBox(height: SoulSpacing.xs),
            Text(
              occupant?.displayName ?? '$number',
              maxLines: 1,
              overflow: TextOverflow.ellipsis,
              textAlign: TextAlign.center,
              style: occupant != null ? labelStyle.copyWith(color: colors.textPrimary) : labelStyle,
            ),
          ],
        ),
      ),
    );
  }
}
