import 'package:flutter_riverpod/flutter_riverpod.dart';
import 'package:material_ui/material_ui.dart';

import '../../../core/localization/l10n.dart';
import '../../../core/theme/soul_theme.dart';
import '../../../core/theme/soul_tokens.dart';
import '../../../core/widgets/soul_brand.dart';
import '../../../core/widgets/soul_card.dart';
import '../../../core/widgets/soul_feedback.dart';
import '../../../core/widgets/soul_states.dart';
import '../../wallet/presentation/wallet_screen.dart';
import '../data/demo_store_repository.dart';
import '../domain/avatar_frame.dart';
import 'framed_avatar.dart';

final storeRepositoryProvider = Provider<StoreRepository>((ref) => const DemoStoreRepository());

final framesProvider = FutureProvider<List<AvatarFrame>>(
  (ref) => ref.watch(storeRepositoryProvider).fetchFrames(),
);

String rarityLabel(AppLocalizations l10n, FrameRarity rarity) => switch (rarity) {
      FrameRarity.rare => l10n.rarityRare,
      FrameRarity.epic => l10n.rarityEpic,
      FrameRarity.legendary => l10n.rarityLegendary,
    };

class StoreScreen extends ConsumerWidget {
  const StoreScreen({super.key});

  @override
  Widget build(BuildContext context, WidgetRef ref) {
    final l10n = context.l10n;
    final colors = context.soulColors;
    final text = Theme.of(context).textTheme;
    final language = Localizations.localeOf(context).languageCode;

    return Scaffold(
      appBar: AppBar(
        title: Text(l10n.storeTitle),
        actions: [
          if (ref.watch(storeRepositoryProvider).isDemo)
            const Padding(padding: EdgeInsetsDirectional.only(end: 16), child: DemoBadge()),
        ],
      ),
      body: ListView(
        padding: const EdgeInsets.all(SoulSpacing.lg),
        children: [
          Text(l10n.storeSubtitle, style: text.bodyMedium),
          const SizedBox(height: SoulSpacing.lg),
          AsyncValueView<List<AvatarFrame>>(
            value: ref.watch(framesProvider),
            data: (frames) => GridView.builder(
              shrinkWrap: true,
              physics: const NeverScrollableScrollPhysics(),
              itemCount: frames.length,
              gridDelegate: const SliverGridDelegateWithFixedCrossAxisCount(
                crossAxisCount: 2,
                mainAxisSpacing: SoulSpacing.md,
                crossAxisSpacing: SoulSpacing.md,
                childAspectRatio: 0.72,
              ),
              itemBuilder: (context, index) {
                final frame = frames[index];
                final legendary = frame.rarity == FrameRarity.legendary;
                return SoulCard(
                  gradient: legendary,
                  padding: const EdgeInsets.all(SoulSpacing.md),
                  child: Column(
                    children: [
                      Align(
                        alignment: AlignmentDirectional.centerStart,
                        child: Text(
                          rarityLabel(l10n, frame.rarity),
                          style: TextStyle(
                            color: legendary ? colors.gold : colors.textSecondary,
                            fontSize: 11,
                            fontWeight: FontWeight.w700,
                          ),
                        ),
                      ),
                      Expanded(
                        child: Center(child: FramedAvatar(name: 'SOUL', frame: frame, size: 72)),
                      ),
                      Text(frame.localizedName(language), style: text.titleMedium),
                      Text(l10n.storeDays(frame.durationDays), style: text.bodySmall),
                      const SizedBox(height: SoulSpacing.sm),
                      SizedBox(
                        width: double.infinity,
                        child: OutlinedButton(
                          style: OutlinedButton.styleFrom(minimumSize: const Size(0, 38)),
                          onPressed: () => showSoulNotice(context, l10n.walletPaymentsLater),
                          child: Row(
                            mainAxisSize: MainAxisSize.min,
                            children: [
                              const CoinIcon(size: 16),
                              const SizedBox(width: SoulSpacing.xs),
                              Text('${frame.priceCoins}'),
                            ],
                          ),
                        ),
                      ),
                    ],
                  ),
                );
              },
            ),
          ),
        ],
      ),
    );
  }
}
