import 'package:flutter_riverpod/flutter_riverpod.dart';
import 'package:material_ui/material_ui.dart';

import '../../../core/localization/l10n.dart';
import '../../../core/theme/soul_theme.dart';
import '../../../core/theme/soul_tokens.dart';
import '../../../core/widgets/soul_brand.dart';
import '../../../core/widgets/soul_feedback.dart';
import '../../../core/widgets/soul_states.dart';
import '../data/demo_gift_catalog.dart';
import '../domain/gift.dart';

final giftCatalogRepositoryProvider =
    Provider<GiftCatalogRepository>((ref) => const DemoGiftCatalogRepository());

final giftCatalogProvider = FutureProvider<List<Gift>>(
  (ref) => ref.watch(giftCatalogRepositoryProvider).fetchCatalog(),
);

String giftTierLabel(AppLocalizations l10n, GiftTier tier) => switch (tier) {
      GiftTier.common => l10n.giftsTierCommon,
      GiftTier.premium => l10n.giftsTierPremium,
      GiftTier.luxury => l10n.giftsTierLuxury,
      GiftTier.legendary => l10n.giftsTierLegendary,
    };

/// Opens the gift catalog. With [onSend] (inside a live room) tapping a gift sends it;
/// without it, a "payments later" notice is shown.
Future<void> showGiftSheet(BuildContext context, {ValueChanged<Gift>? onSend}) {
  return showSoulBottomSheet<void>(
    context,
    title: context.l10n.giftsTitle,
    builder: (sheetContext) => _GiftCatalog(onSend: onSend),
  );
}

class _GiftCatalog extends ConsumerWidget {
  const _GiftCatalog({this.onSend});

  final ValueChanged<Gift>? onSend;

  @override
  Widget build(BuildContext context, WidgetRef ref) {
    final l10n = context.l10n;
    final colors = context.soulColors;

    return Column(
      mainAxisSize: MainAxisSize.min,
      crossAxisAlignment: CrossAxisAlignment.start,
      children: [
        if (ref.watch(giftCatalogRepositoryProvider).isDemo) ...[
          const DemoBadge(),
          const SizedBox(height: SoulSpacing.md),
        ],
        Flexible(
          child: AsyncValueView<List<Gift>>(
            value: ref.watch(giftCatalogProvider),
            data: (gifts) => DefaultTabController(
              length: GiftTier.values.length,
              child: Column(
                mainAxisSize: MainAxisSize.min,
                children: [
                  TabBar(
                    isScrollable: true,
                    tabAlignment: TabAlignment.start,
                    labelColor: colors.gold,
                    unselectedLabelColor: colors.textSecondary,
                    indicatorColor: colors.gold,
                    dividerColor: colors.border,
                    tabs: [for (final tier in GiftTier.values) Tab(text: giftTierLabel(l10n, tier))],
                  ),
                  const SizedBox(height: SoulSpacing.md),
                  SizedBox(
                    height: 320,
                    child: TabBarView(
                      children: [
                        for (final tier in GiftTier.values)
                          _GiftGrid(gifts: gifts.where((g) => g.tier == tier).toList(), onSend: onSend),
                      ],
                    ),
                  ),
                ],
              ),
            ),
          ),
        ),
      ],
    );
  }
}

class _GiftGrid extends StatelessWidget {
  const _GiftGrid({required this.gifts, this.onSend});

  final List<Gift> gifts;
  final ValueChanged<Gift>? onSend;

  @override
  Widget build(BuildContext context) {
    final l10n = context.l10n;
    final colors = context.soulColors;
    final language = Localizations.localeOf(context).languageCode;

    return GridView.builder(
      itemCount: gifts.length,
      gridDelegate: const SliverGridDelegateWithFixedCrossAxisCount(
        crossAxisCount: 3,
        mainAxisSpacing: SoulSpacing.md,
        crossAxisSpacing: SoulSpacing.md,
        childAspectRatio: 0.82,
      ),
      itemBuilder: (context, index) {
        final gift = gifts[index];
        final legendary = gift.tier == GiftTier.legendary;
        final luxury = gift.tier == GiftTier.luxury;
        return InkWell(
          borderRadius: BorderRadius.circular(SoulRadius.lg),
          onTap: () {
            final send = onSend;
            if (send == null) {
              // Notice first: the app-level messenger keeps it visible after the sheet closes.
              showSoulNotice(context, l10n.walletPaymentsLater);
            }
            Navigator.of(context).pop();
            send?.call(gift);
          },
          child: Ink(
            decoration: BoxDecoration(
              color: legendary ? null : colors.card,
              gradient: legendary ? colors.brandGradient : null,
              borderRadius: BorderRadius.circular(SoulRadius.lg),
              border: Border.all(
                color: legendary || luxury ? colors.gold.withValues(alpha: 0.6) : colors.border,
                width: legendary ? 1.5 : 1,
              ),
            ),
            child: Column(
              mainAxisAlignment: MainAxisAlignment.center,
              children: [
                Text(gift.emoji, style: TextStyle(fontSize: legendary ? 40 : 32)),
                const SizedBox(height: SoulSpacing.xs),
                Text(
                  gift.localizedName(language),
                  style: Theme.of(context).textTheme.labelLarge,
                  maxLines: 1,
                  overflow: TextOverflow.ellipsis,
                ),
                Text(
                  l10n.giftsCoins(gift.priceCoins),
                  style: TextStyle(color: colors.gold, fontSize: 12, fontWeight: FontWeight.w600),
                ),
                if (gift.approxUsd >= 10)
                  Text(
                    l10n.giftsApproxUsd(gift.approxUsd.round().toString()),
                    style: TextStyle(color: colors.textSecondary, fontSize: 10),
                  ),
              ],
            ),
          ),
        );
      },
    );
  }
}
