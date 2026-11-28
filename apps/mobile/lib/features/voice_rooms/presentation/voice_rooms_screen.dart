import 'package:flutter_riverpod/flutter_riverpod.dart';
import 'package:go_router/go_router.dart';
import 'package:material_ui/material_ui.dart';

import '../../../core/localization/l10n.dart';
import '../../../core/routing/routes.dart';
import '../../../core/theme/soul_tokens.dart';
import '../../../core/widgets/soul_brand.dart';
import '../../../core/widgets/soul_feedback.dart';
import '../../../core/widgets/soul_states.dart';
import '../domain/voice_room.dart';
import 'rooms_providers.dart';
import 'widgets/room_card.dart';
import 'widgets/rooms_banner_carousel.dart';
import 'widgets/wealth_podium.dart';

String roomsTabLabel(AppLocalizations l10n, RoomsTab tab) => switch (tab) {
      RoomsTab.explore => l10n.roomsTabExplore,
      RoomsTab.hot => l10n.roomsTabHot,
      RoomsTab.pk => l10n.roomsTabPk,
      RoomsTab.family => l10n.roomsTabFamily,
      RoomsTab.game => l10n.roomsTabGame,
    };

/// Rooms page: Explore · Hot · PK · Family · Games, each a grid of live rooms.
/// Explore also shows event banners and the weekly wealth ranking.
class VoiceRoomsScreen extends StatelessWidget {
  const VoiceRoomsScreen({super.key});

  @override
  Widget build(BuildContext context) {
    final l10n = context.l10n;
    return DefaultTabController(
      length: RoomsTab.values.length,
      child: Scaffold(
        appBar: AppBar(
          titleSpacing: 0,
          title: TabBar(
            isScrollable: true,
            tabAlignment: TabAlignment.start,
            dividerColor: Colors.transparent,
            labelStyle: Theme.of(context).textTheme.titleLarge?.copyWith(fontWeight: FontWeight.w800),
            unselectedLabelStyle: Theme.of(context).textTheme.titleSmall,
            tabs: [for (final tab in RoomsTab.values) Tab(text: roomsTabLabel(l10n, tab))],
          ),
          actions: [
            IconButton(
              tooltip: l10n.roomsSearchHint,
              icon: const Icon(Icons.search_rounded),
              onPressed: () => showSoulNotice(context, l10n.commonComingSoon),
            ),
            IconButton(
              tooltip: l10n.notificationsTitle,
              icon: const Icon(Icons.notifications_none_rounded),
              onPressed: () => context.push(Routes.notifications),
            ),
          ],
        ),
        body: TabBarView(
          children: [for (final tab in RoomsTab.values) _RoomsTabBody(tab: tab)],
        ),
      ),
    );
  }
}

class _RoomsTabBody extends ConsumerWidget {
  const _RoomsTabBody({required this.tab});

  final RoomsTab tab;

  @override
  Widget build(BuildContext context, WidgetRef ref) {
    final l10n = context.l10n;
    final rooms = ref.watch(liveRoomsProvider(tab));
    final isDemo = ref.watch(roomsRepositoryProvider).isDemo;
    final explore = tab == RoomsTab.explore;

    return RefreshIndicator(
      onRefresh: () async {
        ref.invalidate(liveRoomsProvider(tab));
        if (explore) ref.invalidate(wealthTopProvider);
        await ref.read(liveRoomsProvider(tab).future);
      },
      child: CustomScrollView(
        slivers: [
          if (isDemo)
            const SliverPadding(
              padding: EdgeInsetsDirectional.fromSTEB(SoulSpacing.lg, SoulSpacing.sm, SoulSpacing.lg, 0),
              sliver: SliverToBoxAdapter(
                child: Align(alignment: AlignmentDirectional.centerStart, child: DemoBadge()),
              ),
            ),
          if (explore) ...[
            const SliverPadding(
              padding: EdgeInsets.only(top: SoulSpacing.md),
              sliver: SliverToBoxAdapter(child: RoomsBannerCarousel()),
            ),
            SliverPadding(
              padding: const EdgeInsets.fromLTRB(SoulSpacing.lg, SoulSpacing.md, SoulSpacing.lg, 0),
              sliver: SliverToBoxAdapter(
                child: ref.watch(wealthTopProvider).maybeWhen(
                      data: (top) => WealthPodium(
                        top: top,
                        onTap: () => showSoulNotice(context, l10n.commonComingSoon),
                      ),
                      orElse: () => const SizedBox.shrink(),
                    ),
              ),
            ),
          ],
          rooms.when(
            data: (list) => list.isEmpty
                ? SliverFillRemaining(
                    hasScrollBody: false,
                    child: SoulEmptyState(
                      icon: Icons.graphic_eq_rounded,
                      title: roomsTabLabel(l10n, tab),
                      message: l10n.roomsEmptyTab,
                    ),
                  )
                : SliverPadding(
                    padding: const EdgeInsets.all(SoulSpacing.lg),
                    sliver: SliverGrid.builder(
                      gridDelegate: const SliverGridDelegateWithFixedCrossAxisCount(
                        crossAxisCount: 2,
                        mainAxisSpacing: SoulSpacing.md,
                        crossAxisSpacing: SoulSpacing.md,
                        childAspectRatio: 0.78,
                      ),
                      itemCount: list.length,
                      itemBuilder: (context, index) => RoomCard(
                        room: list[index],
                        onTap: () => context.push(Routes.roomPreview(list[index].id)),
                      ),
                    ),
                  ),
            loading: () => const SliverFillRemaining(hasScrollBody: false, child: SoulLoading()),
            error: (error, stack) => SliverFillRemaining(
              hasScrollBody: false,
              child: SoulErrorState(error: error, onRetry: () => ref.invalidate(liveRoomsProvider(tab))),
            ),
          ),
        ],
      ),
    );
  }
}
