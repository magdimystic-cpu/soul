import 'package:material_ui/material_ui.dart';

import '../../../../core/localization/l10n.dart';
import '../../../../core/theme/soul_theme.dart';
import '../../../../core/theme/soul_tokens.dart';
import '../../../../core/widgets/soul_avatar.dart';
import '../../../../core/widgets/soul_card.dart';
import '../../domain/voice_room.dart';

String roomCategoryLabel(AppLocalizations l10n, RoomCategory? category) => switch (category) {
      null => l10n.roomsCategoryAll,
      RoomCategory.chat => l10n.roomsCategoryChat,
      RoomCategory.music => l10n.roomsCategoryMusic,
      RoomCategory.learning => l10n.roomsCategoryLearning,
      RoomCategory.gaming => l10n.roomsCategoryGaming,
    };

/// Live room tile: title, topic, overlapping speaker avatars, listener count.
class RoomCard extends StatelessWidget {
  const RoomCard({super.key, required this.room, this.onTap});

  final VoiceRoom room;
  final VoidCallback? onTap;

  @override
  Widget build(BuildContext context) {
    final colors = context.soulColors;
    final text = Theme.of(context).textTheme;
    final l10n = context.l10n;
    final visibleSpeakers = room.speakers.take(4).toList();

    return SoulCard(
      onTap: onTap,
      semanticLabel: '${room.title}, ${l10n.roomsListeners(room.listenerCount)}',
      child: Column(
        crossAxisAlignment: CrossAxisAlignment.start,
        children: [
          Row(
            children: [
              if (room.isLive) const LiveBadge(),
              const SizedBox(width: SoulSpacing.sm),
              Text(roomCategoryLabel(l10n, room.category), style: text.labelMedium),
              const Spacer(),
              Icon(Icons.mic_rounded, size: 16, color: colors.textSecondary),
              const SizedBox(width: 2),
              Text(l10n.roomsSeatsCount(room.speakers.length, room.seatCount), style: text.labelMedium),
              const SizedBox(width: SoulSpacing.sm),
              Icon(Icons.headphones_rounded, size: 16, color: colors.textSecondary),
              const SizedBox(width: SoulSpacing.xs),
              Text(l10n.roomsListeners(room.listenerCount), style: text.labelMedium),
            ],
          ),
          const SizedBox(height: SoulSpacing.md),
          Text(room.title, style: text.titleLarge, maxLines: 2, overflow: TextOverflow.ellipsis),
          if (room.topic != null) ...[
            const SizedBox(height: SoulSpacing.xs),
            Text(room.topic!, style: text.bodyMedium, maxLines: 1, overflow: TextOverflow.ellipsis),
          ],
          const SizedBox(height: SoulSpacing.lg),
          Row(
            children: [
              SizedBox(
                height: 40,
                width: 40.0 + (visibleSpeakers.length - 1).clamp(0, 3) * 26,
                child: Stack(
                  children: [
                    for (var i = 0; i < visibleSpeakers.length; i++)
                      PositionedDirectional(
                        start: i * 26.0,
                        child: SoulAvatar(name: visibleSpeakers[i].displayName, size: 36),
                      ),
                  ],
                ),
              ),
              const SizedBox(width: SoulSpacing.sm),
              Expanded(
                child: Text(
                  room.speakers.map((s) => s.displayName).join(' · '),
                  style: text.bodySmall,
                  maxLines: 1,
                  overflow: TextOverflow.ellipsis,
                ),
              ),
            ],
          ),
        ],
      ),
    );
  }
}

class LiveBadge extends StatelessWidget {
  const LiveBadge({super.key});

  @override
  Widget build(BuildContext context) {
    final colors = context.soulColors;
    return Container(
      padding: const EdgeInsets.symmetric(horizontal: SoulSpacing.sm, vertical: 2),
      decoration: BoxDecoration(
        color: colors.error.withValues(alpha: 0.15),
        borderRadius: BorderRadius.circular(SoulRadius.pill),
      ),
      child: Row(
        mainAxisSize: MainAxisSize.min,
        children: [
          Container(
            width: 6,
            height: 6,
            decoration: BoxDecoration(color: colors.error, shape: BoxShape.circle),
          ),
          const SizedBox(width: SoulSpacing.xs),
          Text(
            context.l10n.roomsLive,
            style: TextStyle(color: colors.error, fontSize: 11, fontWeight: FontWeight.w700),
          ),
        ],
      ),
    );
  }
}
