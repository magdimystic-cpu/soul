import 'package:flutter_riverpod/flutter_riverpod.dart';
import 'package:material_ui/material_ui.dart';

import '../../../core/localization/l10n.dart';
import '../../../core/theme/soul_theme.dart';
import '../../../core/theme/soul_tokens.dart';
import '../../../core/widgets/soul_avatar.dart';
import '../../../core/widgets/soul_brand.dart';
import '../../../core/widgets/soul_card.dart';
import '../../../core/widgets/soul_states.dart';
import '../../events/domain/community_event.dart';
import '../../events/presentation/event_card.dart';
import '../data/demo_feed_repository.dart';
import '../domain/post.dart';

final feedRepositoryProvider = Provider<FeedRepository>((ref) => DemoFeedRepository());

final trendingPostsProvider = FutureProvider<List<Post>>(
  (ref) => ref.watch(feedRepositoryProvider).fetchTrending(),
);

/// Discover tab: upcoming events and trending posts from the community feed.
class DiscoverScreen extends ConsumerWidget {
  const DiscoverScreen({super.key});

  @override
  Widget build(BuildContext context, WidgetRef ref) {
    final l10n = context.l10n;
    final posts = ref.watch(trendingPostsProvider);
    final events = ref.watch(upcomingEventsProvider);

    return Scaffold(
      appBar: AppBar(
        title: Text(l10n.discoverTitle),
        actions: [
          if (ref.watch(feedRepositoryProvider).isDemo)
            const Padding(padding: EdgeInsetsDirectional.only(end: 16), child: DemoBadge()),
        ],
      ),
      body: RefreshIndicator(
        onRefresh: () async {
          ref.invalidate(upcomingEventsProvider);
          ref.invalidate(trendingPostsProvider);
          await ref.read(trendingPostsProvider.future);
        },
        child: ListView(
          padding: const EdgeInsets.all(SoulSpacing.lg),
          children: [
            SectionHeader(title: l10n.discoverEvents),
            AsyncValueView<List<CommunityEvent>>(
              value: events,
              data: (list) => Column(
                children: [
                  for (final event in list) ...[
                    EventCard(event: event),
                    const SizedBox(height: SoulSpacing.md),
                  ],
                ],
              ),
            ),
            const SizedBox(height: SoulSpacing.lg),
            SectionHeader(title: l10n.discoverTrending),
            AsyncValueView<List<Post>>(
              value: posts,
              onRetry: () => ref.invalidate(trendingPostsProvider),
              data: (list) => Column(
                children: [
                  for (final post in list) ...[
                    _PostCard(post: post),
                    const SizedBox(height: SoulSpacing.md),
                  ],
                ],
              ),
            ),
          ],
        ),
      ),
    );
  }
}

class _PostCard extends StatelessWidget {
  const _PostCard({required this.post});

  final Post post;

  @override
  Widget build(BuildContext context) {
    final colors = context.soulColors;
    final text = Theme.of(context).textTheme;
    return SoulCard(
      child: Column(
        crossAxisAlignment: CrossAxisAlignment.start,
        children: [
          Row(
            children: [
              SoulAvatar(name: post.authorName, size: 40),
              const SizedBox(width: SoulSpacing.md),
              Expanded(
                child: Column(
                  crossAxisAlignment: CrossAxisAlignment.start,
                  children: [
                    Text(post.authorName, style: text.titleMedium),
                    Text('@${post.authorUsername}', style: text.bodySmall, textDirection: TextDirection.ltr),
                  ],
                ),
              ),
            ],
          ),
          const SizedBox(height: SoulSpacing.md),
          Text(post.body, style: text.bodyLarge),
          const SizedBox(height: SoulSpacing.md),
          Row(
            children: [
              Icon(Icons.favorite_border_rounded, size: 18, color: colors.textSecondary),
              const SizedBox(width: SoulSpacing.xs),
              Text('${post.likeCount}', style: text.labelMedium),
              const SizedBox(width: SoulSpacing.lg),
              Icon(Icons.mode_comment_outlined, size: 18, color: colors.textSecondary),
              const SizedBox(width: SoulSpacing.xs),
              Text('${post.commentCount}', style: text.labelMedium),
            ],
          ),
        ],
      ),
    );
  }
}
