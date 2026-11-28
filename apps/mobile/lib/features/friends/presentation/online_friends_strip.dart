import 'package:flutter_riverpod/flutter_riverpod.dart';
import 'package:material_ui/material_ui.dart';

import '../../../core/theme/soul_tokens.dart';
import '../../../core/widgets/soul_avatar.dart';
import '../../../core/widgets/soul_states.dart';
import '../data/demo_friends_repository.dart';
import '../domain/friend.dart';

final friendsRepositoryProvider = Provider<FriendsRepository>((ref) => const DemoFriendsRepository());

final onlineFriendsProvider = FutureProvider<List<Friend>>((ref) async {
  final friends = await ref.watch(friendsRepositoryProvider).fetchFriends();
  return friends.where((f) => f.isOnline).toList();
});

/// Horizontal strip of friends who are online right now.
class OnlineFriendsStrip extends ConsumerWidget {
  const OnlineFriendsStrip({super.key});

  @override
  Widget build(BuildContext context, WidgetRef ref) {
    return SizedBox(
      height: 96,
      child: AsyncValueView<List<Friend>>(
        value: ref.watch(onlineFriendsProvider),
        onRetry: () => ref.invalidate(onlineFriendsProvider),
        data: (friends) => ListView.separated(
          scrollDirection: Axis.horizontal,
          padding: const EdgeInsets.symmetric(horizontal: SoulSpacing.lg),
          itemCount: friends.length,
          separatorBuilder: (context, index) => const SizedBox(width: SoulSpacing.lg),
          itemBuilder: (context, index) {
            final friend = friends[index];
            return SizedBox(
              width: 64,
              child: Column(
                children: [
                  SoulAvatar(
                    name: friend.displayName,
                    imageUrl: friend.avatarUrl,
                    size: 56,
                    online: friend.isOnline,
                    speaking: friend.currentRoomTitle != null,
                  ),
                  const SizedBox(height: SoulSpacing.xs),
                  Text(
                    friend.displayName,
                    style: Theme.of(context).textTheme.labelMedium,
                    maxLines: 1,
                    overflow: TextOverflow.ellipsis,
                  ),
                ],
              ),
            );
          },
        ),
      ),
    );
  }
}
