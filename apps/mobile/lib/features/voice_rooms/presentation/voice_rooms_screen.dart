import 'package:flutter_riverpod/flutter_riverpod.dart';
import 'package:go_router/go_router.dart';
import 'package:material_ui/material_ui.dart';

import '../../../core/localization/l10n.dart';
import '../../../core/routing/routes.dart';
import '../../../core/theme/soul_tokens.dart';
import '../../../core/widgets/soul_brand.dart';
import '../../../core/widgets/soul_states.dart';
import '../domain/voice_room.dart';
import 'rooms_providers.dart';
import 'widgets/room_card.dart';

/// Voice Rooms discovery: search field, category filter and live room list.
class VoiceRoomsScreen extends ConsumerWidget {
  const VoiceRoomsScreen({super.key});

  @override
  Widget build(BuildContext context, WidgetRef ref) {
    final l10n = context.l10n;
    final rooms = ref.watch(liveRoomsProvider);
    final selected = ref.watch(roomCategoryFilterProvider);
    final isDemo = ref.watch(roomsRepositoryProvider).isDemo;
    const categories = <RoomCategory?>[null, ...RoomCategory.values];

    return Scaffold(
      appBar: AppBar(
        title: Text(l10n.roomsTitle),
        actions: [
          if (isDemo) const Padding(padding: EdgeInsetsDirectional.only(end: 8), child: DemoBadge()),
          IconButton(
            tooltip: l10n.notificationsTitle,
            icon: const Icon(Icons.notifications_none_rounded),
            onPressed: () => context.push(Routes.notifications),
          ),
        ],
      ),
      body: RefreshIndicator(
        onRefresh: () => ref.refresh(liveRoomsProvider.future),
        child: CustomScrollView(
          slivers: [
            SliverPadding(
              padding: const EdgeInsets.fromLTRB(SoulSpacing.lg, SoulSpacing.sm, SoulSpacing.lg, 0),
              sliver: SliverToBoxAdapter(
                child: TextField(
                  decoration: InputDecoration(
                    hintText: l10n.roomsSearchHint,
                    prefixIcon: const Icon(Icons.search_rounded),
                  ),
                  enabled: false, // search is wired to the API in the voice-rooms phase
                ),
              ),
            ),
            SliverToBoxAdapter(
              child: SizedBox(
                height: 56,
                child: ListView.separated(
                  scrollDirection: Axis.horizontal,
                  padding: const EdgeInsets.symmetric(horizontal: SoulSpacing.lg, vertical: SoulSpacing.sm),
                  itemCount: categories.length,
                  separatorBuilder: (context, index) => const SizedBox(width: SoulSpacing.sm),
                  itemBuilder: (context, index) {
                    final category = categories[index];
                    return ChoiceChip(
                      label: Text(roomCategoryLabel(l10n, category)),
                      selected: selected == category,
                      onSelected: (_) =>
                          ref.read(roomCategoryFilterProvider.notifier).select(category),
                    );
                  },
                ),
              ),
            ),
            rooms.when(
              data: (list) => list.isEmpty
                  ? SliverFillRemaining(
                      hasScrollBody: false,
                      child: SoulEmptyState(
                        icon: Icons.graphic_eq_rounded,
                        title: l10n.roomsTitle,
                        message: l10n.commonComingSoon,
                      ),
                    )
                  : SliverPadding(
                      padding: const EdgeInsets.all(SoulSpacing.lg),
                      sliver: SliverList.separated(
                        itemCount: list.length,
                        separatorBuilder: (context, index) => const SizedBox(height: SoulSpacing.md),
                        itemBuilder: (context, index) => RoomCard(
                          room: list[index],
                          onTap: () => context.push(Routes.roomPreview(list[index].id)),
                        ),
                      ),
                    ),
              loading: () => const SliverFillRemaining(hasScrollBody: false, child: SoulLoading()),
              error: (error, stack) => SliverFillRemaining(
                hasScrollBody: false,
                child: SoulErrorState(error: error, onRetry: () => ref.invalidate(liveRoomsProvider)),
              ),
            ),
          ],
        ),
      ),
    );
  }
}
