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

Future<void> showGiftSheet(BuildContext context) {
  return showSoulBottomSheet<void>(
    context,
    title: context.l10n.giftsTitle,
    builder: (sheetContext) => const _GiftGrid(),
  );
}

class _GiftGrid extends ConsumerWidget {
  const _GiftGrid();

  @override
  Widget build(BuildContext context, WidgetRef ref) {
    final l10n = context.l10n;
    final colors = context.soulColors;
    final language = Localizations.localeOf(context).languageCode;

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
            data: (gifts) => GridView.builder(
              shrinkWrap: true,
              itemCount: gifts.length,
              gridDelegate: const SliverGridDelegateWithFixedCrossAxisCount(
                crossAxisCount: 3,
                mainAxisSpacing: SoulSpacing.md,
                crossAxisSpacing: SoulSpacing.md,
                childAspectRatio: 0.95,
              ),
              itemBuilder: (context, index) {
                final gift = gifts[index];
                return InkWell(
                  borderRadius: BorderRadius.circular(SoulRadius.lg),
                  onTap: () {
                    // Notice first: the app-level messenger keeps it visible after the sheet closes.
                    showSoulNotice(context, l10n.roomsJoinPhaseNotice);
                    Navigator.of(context).pop();
                  },
                  child: Ink(
                    decoration: BoxDecoration(
                      color: colors.card,
                      borderRadius: BorderRadius.circular(SoulRadius.lg),
                      border: Border.all(color: colors.border),
                    ),
                    child: Column(
                      mainAxisAlignment: MainAxisAlignment.center,
                      children: [
                        Text(gift.emoji, style: const TextStyle(fontSize: 34)),
                        const SizedBox(height: SoulSpacing.xs),
                        Text(gift.localizedName(language), style: Theme.of(context).textTheme.labelLarge),
                        Text(
                          l10n.giftsCoins(gift.priceCoins),
                          style: TextStyle(color: colors.gold, fontSize: 12, fontWeight: FontWeight.w600),
                        ),
                      ],
                    ),
                  ),
                );
              },
            ),
          ),
        ),
      ],
    );
  }
}
