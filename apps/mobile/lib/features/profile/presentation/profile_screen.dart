import 'package:flutter_riverpod/flutter_riverpod.dart';
import 'package:go_router/go_router.dart';
import 'package:material_ui/material_ui.dart';

import '../../../core/localization/l10n.dart';
import '../../../core/routing/routes.dart';
import '../../../core/theme/soul_theme.dart';
import '../../../core/theme/soul_tokens.dart';
import '../../../core/widgets/soul_brand.dart';
import '../../../core/widgets/soul_button.dart';
import '../../../core/widgets/soul_card.dart';
import '../../../core/widgets/soul_feedback.dart';
import '../../../core/widgets/soul_states.dart';
import '../../store/domain/avatar_frame.dart';
import '../../store/presentation/framed_avatar.dart';
import '../../store/presentation/store_screen.dart';
import '../../wallet/presentation/wallet_screen.dart';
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
        data: (profile) => _ProfileBody(
          profile: profile,
          // Preview: show the first legendary frame as "equipped".
          frame: ref.watch(framesProvider).whenData((frames) {
            for (final f in frames) {
              if (f.rarity == FrameRarity.legendary) return f;
            }
            return null;
          }).value,
        ),
      ),
    );
  }
}

class _ProfileBody extends StatelessWidget {
  const _ProfileBody({required this.profile, this.frame});

  final UserProfile profile;
  final AvatarFrame? frame;

  @override
  Widget build(BuildContext context) {
    final l10n = context.l10n;
    final colors = context.soulColors;
    final text = Theme.of(context).textTheme;

    return ListView(
      padding: const EdgeInsets.all(SoulSpacing.xl),
      children: [
        Center(
          child: FramedAvatar(
            name: profile.displayName,
            imageUrl: profile.avatarUrl,
            frame: frame,
            size: 104,
          ),
        ),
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
        const WalletCard(),
        const SizedBox(height: SoulSpacing.md),
        _ProfileMenu(
          items: [
            _MenuItem(Icons.account_balance_wallet_rounded, l10n.profileWallet, Routes.wallet),
            _MenuItem(Icons.storefront_rounded, l10n.profileStore, Routes.store),
            _MenuItem(Icons.card_giftcard_rounded, l10n.profileDaily, Routes.dailyRewards),
            _MenuItem(Icons.apartment_rounded, l10n.profileAgency, Routes.agency),
            _MenuItem(Icons.sports_esports_rounded, l10n.profileGames, Routes.games),
            _MenuItem(Icons.settings_rounded, l10n.settingsTitle, Routes.settings),
          ],
        ),
        const SizedBox(height: SoulSpacing.md),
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

class _MenuItem {
  const _MenuItem(this.icon, this.label, this.route);

  final IconData icon;
  final String label;
  final String route;
}

/// Grid of shortcuts: wallet, store, daily gifts, agency, games, settings.
class _ProfileMenu extends StatelessWidget {
  const _ProfileMenu({required this.items});

  final List<_MenuItem> items;

  @override
  Widget build(BuildContext context) {
    final colors = context.soulColors;
    return SoulCard(
      padding: const EdgeInsets.symmetric(vertical: SoulSpacing.md, horizontal: SoulSpacing.sm),
      child: GridView.count(
        crossAxisCount: 3,
        shrinkWrap: true,
        physics: const NeverScrollableScrollPhysics(),
        mainAxisSpacing: SoulSpacing.sm,
        childAspectRatio: 1.15,
        children: [
          for (final item in items)
            InkWell(
              borderRadius: BorderRadius.circular(SoulRadius.md),
              // Tab destinations switch branches; everything else opens above the tabs.
              onTap: () => item.route == Routes.games ? context.go(item.route) : context.push(item.route),
              child: Column(
                mainAxisAlignment: MainAxisAlignment.center,
                children: [
                  Container(
                    width: 46,
                    height: 46,
                    decoration: BoxDecoration(shape: BoxShape.circle, gradient: colors.brandGradient),
                    child: Icon(item.icon, color: colors.gold, size: 24),
                  ),
                  const SizedBox(height: SoulSpacing.xs),
                  Text(item.label, style: Theme.of(context).textTheme.labelMedium, maxLines: 1, overflow: TextOverflow.ellipsis),
                ],
              ),
            ),
        ],
      ),
    );
  }
}
