import 'package:flutter_riverpod/flutter_riverpod.dart';
import 'package:go_router/go_router.dart';
import 'package:material_ui/material_ui.dart';

import '../../../core/localization/l10n.dart';
import '../../../core/routing/routes.dart';
import '../../../core/theme/soul_theme.dart';
import '../../../core/theme/soul_tokens.dart';
import '../../../core/widgets/soul_brand.dart';
import '../../../core/widgets/soul_button.dart';
import '../../../core/widgets/soul_feedback.dart';
import '../../../core/widgets/soul_states.dart';
import '../../events/presentation/event_card.dart';
import '../../friends/presentation/online_friends_strip.dart';
import '../../voice_rooms/presentation/rooms_providers.dart';
import '../../voice_rooms/presentation/widgets/room_card.dart';
import '../data/home_feed_repository.dart';
import '../domain/home_feed.dart';

final homeFeedRepositoryProvider = Provider<HomeFeedRepository>(
  (ref) => HomeFeedRepository(
    rooms: ref.watch(roomsRepositoryProvider),
    events: ref.watch(eventsRepositoryProvider),
  ),
);

final homeFeedProvider = FutureProvider<HomeFeed>((ref) => ref.watch(homeFeedRepositoryProvider).load());

class HomeScreen extends ConsumerWidget {
  const HomeScreen({super.key});

  @override
  Widget build(BuildContext context, WidgetRef ref) {
    final l10n = context.l10n;
    final colors = context.soulColors;
    final feed = ref.watch(homeFeedProvider);

    return Scaffold(
      body: SoulBackground(
        child: SafeArea(
          bottom: false,
          child: RefreshIndicator(
            onRefresh: () async {
              ref.invalidate(onlineFriendsProvider);
              ref.invalidate(homeFeedProvider);
              await ref.read(homeFeedProvider.future);
            },
            child: ListView(
              padding: const EdgeInsets.only(bottom: SoulSpacing.xxl),
              children: [
                Padding(
                  padding: const EdgeInsets.fromLTRB(SoulSpacing.lg, SoulSpacing.lg, SoulSpacing.sm, SoulSpacing.lg),
                  child: Row(
                    children: [
                      const SoulLogo(size: 40),
                      const SizedBox(width: SoulSpacing.md),
                      Expanded(
                        child: Column(
                          crossAxisAlignment: CrossAxisAlignment.start,
                          children: [
                            Text(l10n.homeGreeting, style: Theme.of(context).textTheme.titleLarge),
                            Text(l10n.tagline, style: Theme.of(context).textTheme.bodySmall),
                          ],
                        ),
                      ),
                      if (feed.hasValue && feed.requireValue.isDemo) const DemoBadge(),
                      IconButton(
                        tooltip: l10n.notificationsTitle,
                        onPressed: () => context.push(Routes.notifications),
                        icon: Badge(
                          smallSize: 8,
                          backgroundColor: colors.gold,
                          child: const Icon(Icons.notifications_none_rounded),
                        ),
                      ),
                    ],
                  ),
                ),
                Padding(
                  padding: const EdgeInsets.symmetric(horizontal: SoulSpacing.lg),
                  child: SectionHeader(title: l10n.homeOnlineFriends),
                ),
                const OnlineFriendsStrip(),
                const SizedBox(height: SoulSpacing.lg),
                Padding(
                  padding: const EdgeInsets.symmetric(horizontal: SoulSpacing.lg),
                  child: AsyncValueView<HomeFeed>(
                    value: feed,
                    onRetry: () => ref.invalidate(homeFeedProvider),
                    data: (data) => Column(
                      crossAxisAlignment: CrossAxisAlignment.stretch,
                      children: [
                        SectionHeader(
                          title: l10n.homeLiveNow,
                          actionLabel: l10n.commonSeeAll,
                          onAction: () => context.go(Routes.rooms),
                        ),
                        for (final room in data.liveRooms) ...[
                          RoomCard(room: room, onTap: () => context.push(Routes.roomPreview(room.id))),
                          const SizedBox(height: SoulSpacing.md),
                        ],
                        const SizedBox(height: SoulSpacing.sm),
                        SoulButton(
                          label: l10n.homeStartRoom,
                          icon: Icons.add_rounded,
                          onPressed: () => showSoulNotice(context, l10n.roomsJoinPhaseNotice),
                        ),
                        const SizedBox(height: SoulSpacing.xl),
                        SectionHeader(title: l10n.homeUpcomingEvents),
                        for (final event in data.upcomingEvents) ...[
                          EventCard(event: event),
                          const SizedBox(height: SoulSpacing.md),
                        ],
                      ],
                    ),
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
