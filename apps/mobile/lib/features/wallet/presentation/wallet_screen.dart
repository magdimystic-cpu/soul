import 'package:flutter_riverpod/flutter_riverpod.dart';
import 'package:go_router/go_router.dart';
import 'package:material_ui/material_ui.dart';

import '../../../core/localization/l10n.dart';
import '../../../core/routing/routes.dart';
import '../../../core/theme/soul_theme.dart';
import '../../../core/theme/soul_tokens.dart';
import '../../../core/widgets/soul_brand.dart';
import '../../../core/widgets/soul_card.dart';
import '../../../core/widgets/soul_feedback.dart';
import '../../../core/widgets/soul_states.dart';
import '../data/demo_wallet_repository.dart';
import '../domain/wallet.dart';

final walletRepositoryProvider = Provider<WalletRepository>((ref) => const DemoWalletRepository());

final walletSummaryProvider = FutureProvider<WalletSummary>(
  (ref) => ref.watch(walletRepositoryProvider).fetchSummary(),
);

final coinPackagesProvider = FutureProvider<List<CoinPackage>>(
  (ref) => ref.watch(walletRepositoryProvider).fetchPackages(),
);

/// Gold coin glyph used next to every coin amount.
class CoinIcon extends StatelessWidget {
  const CoinIcon({super.key, this.size = 20});

  final double size;

  @override
  Widget build(BuildContext context) {
    final colors = context.soulColors;
    return Container(
      width: size,
      height: size,
      decoration: BoxDecoration(shape: BoxShape.circle, gradient: colors.goldGradient),
      alignment: Alignment.center,
      child: Text(
        'S',
        style: TextStyle(
          color: colors.background,
          fontSize: size * 0.55,
          fontWeight: FontWeight.w800,
          height: 1,
        ),
      ),
    );
  }
}

/// Balance card shown on the profile; opens the wallet.
class WalletCard extends ConsumerWidget {
  const WalletCard({super.key, this.opensWallet = true});

  /// False on the wallet screen itself (the card is informational there).
  final bool opensWallet;

  @override
  Widget build(BuildContext context, WidgetRef ref) {
    final l10n = context.l10n;
    final colors = context.soulColors;
    final text = Theme.of(context).textTheme;
    final balance = ref.watch(walletSummaryProvider);

    return SoulCard(
      gradient: true,
      onTap: opensWallet ? () => context.push(Routes.wallet) : null,
      child: Row(
        children: [
          const CoinIcon(size: 40),
          const SizedBox(width: SoulSpacing.md),
          Expanded(
            child: Column(
              crossAxisAlignment: CrossAxisAlignment.start,
              children: [
                Text(l10n.walletBalance, style: text.labelMedium),
                Text(
                  balance.when(
                    data: (w) => '${w.balanceCoins} ${l10n.walletCoins}',
                    loading: () => '…',
                    error: (e, s) => '—',
                  ),
                  style: text.titleLarge?.copyWith(color: colors.gold),
                ),
              ],
            ),
          ),
          FilledButton.icon(
            style: FilledButton.styleFrom(minimumSize: const Size(0, 40)),
            onPressed: opensWallet
                ? () => context.push(Routes.wallet)
                : () => showSoulNotice(context, l10n.walletPaymentsLater),
            icon: const Icon(Icons.add_rounded, size: 18),
            label: Text(l10n.walletRecharge),
          ),
        ],
      ),
    );
  }
}

class WalletScreen extends ConsumerWidget {
  const WalletScreen({super.key});

  @override
  Widget build(BuildContext context, WidgetRef ref) {
    final l10n = context.l10n;
    final colors = context.soulColors;
    final text = Theme.of(context).textTheme;

    return Scaffold(
      appBar: AppBar(
        title: Text(l10n.walletTitle),
        actions: [
          if (ref.watch(walletRepositoryProvider).isDemo)
            const Padding(padding: EdgeInsetsDirectional.only(end: 16), child: DemoBadge()),
        ],
      ),
      body: ListView(
        padding: const EdgeInsets.all(SoulSpacing.lg),
        children: [
          const WalletCard(opensWallet: false),
          const SizedBox(height: SoulSpacing.xl),
          SectionHeader(title: l10n.walletPackages),
          AsyncValueView<List<CoinPackage>>(
            value: ref.watch(coinPackagesProvider),
            data: (packages) => GridView.builder(
              shrinkWrap: true,
              physics: const NeverScrollableScrollPhysics(),
              itemCount: packages.length,
              gridDelegate: const SliverGridDelegateWithFixedCrossAxisCount(
                crossAxisCount: 2,
                mainAxisSpacing: SoulSpacing.md,
                crossAxisSpacing: SoulSpacing.md,
                childAspectRatio: 1.25,
              ),
              itemBuilder: (context, index) {
                final p = packages[index];
                return SoulCard(
                  onTap: () => showSoulNotice(context, l10n.walletPaymentsLater),
                  child: Column(
                    mainAxisAlignment: MainAxisAlignment.center,
                    children: [
                      Row(
                        mainAxisAlignment: MainAxisAlignment.center,
                        children: [
                          const CoinIcon(),
                          const SizedBox(width: SoulSpacing.xs),
                          Text('${p.coins}', style: text.titleLarge),
                        ],
                      ),
                      if (p.bonusCoins > 0)
                        Text('+${p.bonusCoins}', style: TextStyle(color: colors.success, fontSize: 12)),
                      const SizedBox(height: SoulSpacing.sm),
                      Text(
                        'US\$${p.priceUsd.toStringAsFixed(2)}',
                        style: TextStyle(color: colors.gold, fontWeight: FontWeight.w700),
                        textDirection: TextDirection.ltr,
                      ),
                    ],
                  ),
                );
              },
            ),
          ),
          const SizedBox(height: SoulSpacing.lg),
          Text(l10n.walletPaymentsLater, style: text.bodySmall, textAlign: TextAlign.center),
        ],
      ),
    );
  }
}
