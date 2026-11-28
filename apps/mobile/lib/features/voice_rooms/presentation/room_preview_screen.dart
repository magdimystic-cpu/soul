import 'package:flutter_riverpod/flutter_riverpod.dart';
import 'package:material_ui/material_ui.dart';

import '../../../core/localization/l10n.dart';
import '../../../core/theme/soul_theme.dart';
import '../../../core/theme/soul_tokens.dart';
import '../../../core/widgets/soul_avatar.dart';
import '../../../core/widgets/soul_brand.dart';
import '../../../core/widgets/soul_button.dart';
import '../../../core/widgets/soul_feedback.dart';
import '../../../core/widgets/soul_states.dart';
import '../../gifts/presentation/gift_sheet.dart';
import '../domain/voice_room.dart';
import 'rooms_providers.dart';
import 'widgets/room_card.dart';

/// Room preview before joining: host, speakers, listeners and actions.
class RoomPreviewScreen extends ConsumerWidget {
  const RoomPreviewScreen({super.key, required this.roomId});

  final String roomId;

  @override
  Widget build(BuildContext context, WidgetRef ref) {
    final l10n = context.l10n;
    final room = ref.watch(roomDetailsProvider(roomId));
    final isDemo = ref.watch(roomsRepositoryProvider).isDemo;

    return Scaffold(
      appBar: AppBar(
        actions: [
          if (isDemo) const Padding(padding: EdgeInsetsDirectional.only(end: 16), child: DemoBadge()),
        ],
      ),
      body: SoulBackground(
        child: AsyncValueView<VoiceRoom?>(
          value: room,
          onRetry: () => ref.invalidate(roomDetailsProvider(roomId)),
          data: (data) => data == null
              ? SoulEmptyState(icon: Icons.search_off_rounded, title: l10n.roomsNotFound)
              : _RoomPreviewBody(room: data),
        ),
      ),
    );
  }
}

class _RoomPreviewBody extends StatelessWidget {
  const _RoomPreviewBody({required this.room});

  final VoiceRoom room;

  @override
  Widget build(BuildContext context) {
    final l10n = context.l10n;
    final colors = context.soulColors;
    final text = Theme.of(context).textTheme;

    return SafeArea(
      top: false,
      child: Column(
        children: [
          Expanded(
            child: ListView(
              padding: const EdgeInsets.all(SoulSpacing.xl),
              children: [
                Row(
                  children: [
                    if (room.isLive) const LiveBadge(),
                    const SizedBox(width: SoulSpacing.sm),
                    Text(roomCategoryLabel(l10n, room.category), style: text.labelMedium),
                  ],
                ),
                const SizedBox(height: SoulSpacing.md),
                Text(room.title, style: text.headlineMedium),
                if (room.topic != null) ...[
                  const SizedBox(height: SoulSpacing.sm),
                  Text(room.topic!, style: text.bodyLarge?.copyWith(color: colors.textSecondary)),
                ],
                const SizedBox(height: SoulSpacing.sm),
                Row(
                  children: [
                    Icon(Icons.headphones_rounded, size: 18, color: colors.gold),
                    const SizedBox(width: SoulSpacing.xs),
                    Text(l10n.roomsListeners(room.listenerCount), style: text.labelLarge),
                  ],
                ),
                const SizedBox(height: SoulSpacing.xxl),
                Text(l10n.roomsSpeakers, style: text.titleLarge),
                const SizedBox(height: SoulSpacing.lg),
                Wrap(
                  spacing: SoulSpacing.xl,
                  runSpacing: SoulSpacing.xl,
                  children: [
                    for (final speaker in room.speakers)
                      SizedBox(
                        width: 84,
                        child: Column(
                          children: [
                            SoulAvatar(
                              name: speaker.displayName,
                              imageUrl: speaker.avatarUrl,
                              size: 68,
                              speaking: speaker.isSpeaking,
                            ),
                            const SizedBox(height: SoulSpacing.sm),
                            Text(
                              speaker.displayName,
                              style: text.labelLarge,
                              maxLines: 1,
                              overflow: TextOverflow.ellipsis,
                            ),
                            if (speaker.isHost)
                              Text(l10n.roomsHost, style: text.labelMedium?.copyWith(color: colors.gold)),
                          ],
                        ),
                      ),
                  ],
                ),
              ],
            ),
          ),
          Padding(
            padding: const EdgeInsets.fromLTRB(SoulSpacing.xl, 0, SoulSpacing.xl, SoulSpacing.lg),
            child: Row(
              children: [
                Expanded(
                  flex: 3,
                  child: SoulButton(
                    label: l10n.roomsJoin,
                    icon: Icons.mic_none_rounded,
                    onPressed: () => showSoulNotice(context, l10n.roomsJoinPhaseNotice),
                  ),
                ),
                const SizedBox(width: SoulSpacing.md),
                Expanded(
                  flex: 2,
                  child: SoulButton(
                    label: l10n.roomsSendGift,
                    icon: Icons.card_giftcard_rounded,
                    variant: SoulButtonVariant.secondary,
                    onPressed: () => showGiftSheet(context),
                  ),
                ),
              ],
            ),
          ),
        ],
      ),
    );
  }
}
