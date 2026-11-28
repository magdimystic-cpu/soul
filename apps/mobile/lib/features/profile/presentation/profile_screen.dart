import 'package:flutter_riverpod/flutter_riverpod.dart';
import 'package:go_router/go_router.dart';
import 'package:material_ui/material_ui.dart';

import '../../../core/localization/l10n.dart';
import '../../../core/routing/routes.dart';
import '../../../core/theme/soul_theme.dart';
import '../../../core/theme/soul_tokens.dart';
import '../../../core/widgets/soul_avatar.dart';
import '../../../core/widgets/soul_brand.dart';
import '../../../core/widgets/soul_button.dart';
import '../../../core/widgets/soul_card.dart';
import '../../../core/widgets/soul_feedback.dart';
import '../../../core/widgets/soul_states.dart';
import '../data/demo_profile_repository.dart';
import '../domain/user_profile.dart';

final profileRepositoryProvider = Provider<ProfileRepository>((ref) => const DemoProfileRepository());

final myProfileProvider = FutureProvider<UserProfile>(
  (ref) => ref.watch(profileRepositoryProvider).fetchMyProfile(),
);

class ProfileScreen extends ConsumerWidget {
  const ProfileScreen({super.key});

  @override
  Widget build(BuildContext context, WidgetRef ref) {
    final l10n = context.l10n;
    return Scaffold(
      appBar: AppBar(
        title: Text(l10n.profileTitle),
        actions: [
          if (ref.watch(profileRepositoryProvider).isDemo) const DemoBadge(),
          IconButton(
            tooltip: l10n.settingsTitle,
            icon: const Icon(Icons.settings_outlined),
            onPressed: () => context.push(Routes.settings),
          ),
        ],
      ),
      body: AsyncValueView<UserProfile>(
        value: ref.watch(myProfileProvider),
        onRetry: () => ref.invalidate(myProfileProvider),
        data: (profile) => _ProfileBody(profile: profile),
      ),
    );
  }
}

class _ProfileBody extends StatelessWidget {
  const _ProfileBody({required this.profile});

  final UserProfile profile;

  @override
  Widget build(BuildContext context) {
    final l10n = context.l10n;
    final colors = context.soulColors;
    final text = Theme.of(context).textTheme;

    return ListView(
      padding: const EdgeInsets.all(SoulSpacing.xl),
      children: [
        Center(child: SoulAvatar(name: profile.displayName, imageUrl: profile.avatarUrl, size: 104, speaking: true)),
        const SizedBox(height: SoulSpacing.lg),
        Text(profile.displayName, style: text.headlineMedium, textAlign: TextAlign.center),
        Text(
          '@${profile.username}',
          style: text.bodyMedium,
          textAlign: TextAlign.center,
          textDirection: TextDirection.ltr,
        ),
        if (profile.bio != null) ...[
          const SizedBox(height: SoulSpacing.md),
          Text(profile.bio!, style: text.bodyLarge, textAlign: TextAlign.center),
        ],
        const SizedBox(height: SoulSpacing.xl),
        SoulCard(
          child: Row(
            children: [
              _Stat(value: profile.followerCount, label: l10n.profileFollowers),
              _divider(colors.border),
              _Stat(value: profile.friendCount, label: l10n.profileFriends),
              _divider(colors.border),
              _Stat(value: profile.roomsHosted, label: l10n.profileRooms),
            ],
          ),
        ),
        const SizedBox(height: SoulSpacing.md),
        SoulCard(
          gradient: true,
          child: Row(
            children: [
              Icon(Icons.card_giftcard_rounded, color: colors.gold),
              const SizedBox(width: SoulSpacing.md),
              Expanded(child: Text(l10n.profileGiftsReceived, style: text.titleMedium)),
              Text('${profile.giftsReceived}', style: text.titleLarge?.copyWith(color: colors.gold)),
            ],
          ),
        ),
        const SizedBox(height: SoulSpacing.xl),
        SoulButton(
          label: l10n.profileEdit,
          icon: Icons.edit_outlined,
          variant: SoulButtonVariant.secondary,
          onPressed: () => showSoulNotice(context, l10n.commonComingSoon),
        ),
      ],
    );
  }

  Widget _divider(Color color) => Container(width: 1, height: 36, color: color);
}

class _Stat extends StatelessWidget {
  const _Stat({required this.value, required this.label});

  final int value;
  final String label;

  @override
  Widget build(BuildContext context) {
    final text = Theme.of(context).textTheme;
    return Expanded(
      child: Column(
        children: [
          Text('$value', style: text.titleLarge),
          const SizedBox(height: 2),
          Text(label, style: text.labelMedium),
        ],
      ),
    );
  }
}
