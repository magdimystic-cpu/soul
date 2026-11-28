import 'package:material_ui/material_ui.dart';

import '../../../../core/localization/l10n.dart';
import '../../../../core/theme/soul_theme.dart';
import '../../../../core/theme/soul_tokens.dart';
import '../../../../core/utils/display_format.dart';
import '../../../../core/widgets/soul_avatar.dart';
import '../../domain/voice_room.dart';

String roomCategoryLabel(AppLocalizations l10n, RoomCategory? category) => switch (category) {
      null => l10n.roomsCategoryAll,
      RoomCategory.chat => l10n.roomsCategoryChat,
      RoomCategory.music => l10n.roomsCategoryMusic,
      RoomCategory.learning => l10n.roomsCategoryLearning,
      RoomCategory.gaming => l10n.roomsCategoryGaming,
    };

/// Colour themes for room cards (original SOUL palettes, picked per room).
abstract final class RoomCardThemes {
  static const List<List<Color>> all = [
    [Color(0xFF6B4FA8), Color(0xFF302052)],
    [Color(0xFFC98A3A), Color(0xFF5A2E1A)],
    [Color(0xFFB23A5B), Color(0xFF3D1430)],
    [Color(0xFF2E8C8C), Color(0xFF14303D)],
    [Color(0xFF3A62C9), Color(0xFF16204D)],
    [Color(0xFF3E9F6E), Color(0xFF113A2A)],
    [Color(0xFFE07A4C), Color(0xFF6B2350)],
    [Color(0xFFD86FA8), Color(0xFF4A1F4F)],
  ];

  static List<Color> of(int index) => all[index.abs() % all.length];
}

IconData roomCategoryIcon(RoomCategory category) => switch (category) {
      RoomCategory.chat => Icons.forum_rounded,
      RoomCategory.music => Icons.music_note_rounded,
      RoomCategory.learning => Icons.school_rounded,
      RoomCategory.gaming => Icons.sports_esports_rounded,
    };

/// Colourful grid tile: host avatar, flag + room level, PK tag, title and head-count.
class RoomCard extends StatelessWidget {
  const RoomCard({super.key, required this.room, this.onTap});

  final VoiceRoom room;
  final VoidCallback? onTap;

  @override
  Widget build(BuildContext context) {
    final l10n = context.l10n;
    final text = Theme.of(context).textTheme;
    final palette = RoomCardThemes.of(room.theme);
    final host = room.host;
    final radius = BorderRadius.circular(SoulRadius.lg + 2);
    final flag = DisplayFormat.flag(room.countryCode);
    const onCard = Colors.white;

    return Semantics(
      button: true,
      label: '${room.title}, ${l10n.roomsListeners(room.audienceCount)}',
      excludeSemantics: true,
      child: Material(
        borderRadius: radius,
        clipBehavior: Clip.antiAlias,
        child: InkWell(
          onTap: onTap,
          child: Ink(
            decoration: BoxDecoration(
              gradient: LinearGradient(
                begin: AlignmentDirectional.topStart,
                end: AlignmentDirectional.bottomEnd,
                colors: palette,
              ),
            ),
            child: Stack(
              children: [
                // Large faint category mark as texture.
                PositionedDirectional(
                  end: -18,
                  top: 26,
                  child: Icon(
                    roomCategoryIcon(room.category),
                    size: 110,
                    color: onCard.withValues(alpha: 0.08),
                  ),
                ),
                Padding(
                  padding: const EdgeInsets.all(SoulSpacing.sm + 2),
                  child: Column(
                    crossAxisAlignment: CrossAxisAlignment.start,
                    children: [
                      Row(
                        children: [
                          if (flag.isNotEmpty) Text(flag, style: const TextStyle(fontSize: 16)),
                          const SizedBox(width: SoulSpacing.xs),
                          _RoomLevelChip(level: room.level),
                          const Spacer(),
                          if (room.inPk) const PkTag(),
                        ],
                      ),
                      const Spacer(),
                      Center(
                        child: Container(
                          padding: const EdgeInsets.all(2.5),
                          decoration: BoxDecoration(
                            shape: BoxShape.circle,
                            border: Border.all(color: onCard.withValues(alpha: 0.85), width: 2),
                          ),
                          child: SoulAvatar(name: host?.displayName ?? room.title, size: 58),
                        ),
                      ),
                      const Spacer(),
                      Text(
                        room.title,
                        style: text.titleMedium?.copyWith(color: onCard, fontWeight: FontWeight.w700),
                        maxLines: 1,
                        overflow: TextOverflow.ellipsis,
                      ),
                      if (room.familyName != null)
                        Row(
                          children: [
                            Icon(Icons.shield_rounded, size: 12, color: onCard.withValues(alpha: 0.8)),
                            const SizedBox(width: 3),
                            Flexible(
                              child: Text(
                                room.familyName!,
                                style: text.labelSmall?.copyWith(color: onCard.withValues(alpha: 0.85)),
                                maxLines: 1,
                                overflow: TextOverflow.ellipsis,
                              ),
                            ),
                          ],
                        )
                      else if (room.topic != null)
                        Text(
                          room.topic!,
                          style: text.labelSmall?.copyWith(color: onCard.withValues(alpha: 0.75)),
                          maxLines: 1,
                          overflow: TextOverflow.ellipsis,
                        ),
                      const SizedBox(height: SoulSpacing.xs),
                      Row(
                        children: [
                          const Icon(Icons.graphic_eq_rounded, size: 14, color: onCard),
                          const SizedBox(width: 3),
                          Text(
                            DisplayFormat.compact(room.audienceCount),
                            style: text.labelMedium?.copyWith(color: onCard, fontWeight: FontWeight.w700),
                          ),
                          const Spacer(),
                          Icon(Icons.mic_rounded, size: 13, color: onCard.withValues(alpha: 0.8)),
                          Text(
                            '${room.speakers.length}/${room.seatCount}',
                            style: text.labelSmall?.copyWith(color: onCard.withValues(alpha: 0.8)),
                          ),
                        ],
                      ),
                    ],
                  ),
                ),
              ],
            ),
          ),
        ),
      ),
    );
  }
}

class _RoomLevelChip extends StatelessWidget {
  const _RoomLevelChip({required this.level});

  final int level;

  @override
  Widget build(BuildContext context) {
    return Directionality(
      textDirection: TextDirection.ltr,
      child: Container(
        padding: const EdgeInsets.symmetric(horizontal: 6, vertical: 1),
        decoration: BoxDecoration(
          color: Colors.black.withValues(alpha: 0.28),
          borderRadius: BorderRadius.circular(SoulRadius.pill),
        ),
        child: Row(
          mainAxisSize: MainAxisSize.min,
          children: [
            const Icon(Icons.local_fire_department_rounded, size: 11, color: Color(0xFFFFC266)),
            Text(
              'Lv.$level',
              style: const TextStyle(color: Colors.white, fontSize: 10, fontWeight: FontWeight.w700, height: 1.3),
            ),
          ],
        ),
      ),
    );
  }
}

/// Red-vs-blue "PK" tag for rooms in a cross-room battle.
class PkTag extends StatelessWidget {
  const PkTag({super.key});

  @override
  Widget build(BuildContext context) {
    return Directionality(
      textDirection: TextDirection.ltr,
      child: Container(
        padding: const EdgeInsets.symmetric(horizontal: 7, vertical: 1),
        decoration: BoxDecoration(
          gradient: const LinearGradient(colors: [Color(0xFF3A7BFF), Color(0xFFFF3D5A)]),
          borderRadius: BorderRadius.circular(SoulRadius.pill),
          boxShadow: [BoxShadow(color: Colors.black.withValues(alpha: 0.25), blurRadius: 4)],
        ),
        child: const Text(
          'PK',
          style: TextStyle(
            color: Colors.white,
            fontSize: 11,
            fontWeight: FontWeight.w900,
            fontStyle: FontStyle.italic,
            height: 1.3,
          ),
        ),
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
