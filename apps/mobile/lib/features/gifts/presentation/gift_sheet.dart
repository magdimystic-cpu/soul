import 'package:flutter/services.dart';
import 'package:flutter_riverpod/flutter_riverpod.dart';
import 'package:go_router/go_router.dart';
import 'package:material_ui/material_ui.dart';

import '../../../core/localization/l10n.dart';
import '../../../core/routing/routes.dart';
import '../../../core/theme/soul_theme.dart';
import '../../../core/theme/soul_tokens.dart';
import '../../../core/utils/display_format.dart';
import '../../../core/widgets/soul_avatar.dart';
import '../../../core/widgets/soul_brand.dart';
import '../../../core/widgets/soul_feedback.dart';
import '../../../core/widgets/soul_states.dart';
import '../../wallet/presentation/wallet_screen.dart';
import '../data/demo_gift_catalog.dart';
import '../domain/gift.dart';
import '../domain/gift_send.dart';
import '../domain/wealth_levels.dart';
import 'gift_session.dart';

final giftCatalogRepositoryProvider =
    Provider<GiftCatalogRepository>((ref) => const DemoGiftCatalogRepository());

final giftCatalogProvider = FutureProvider<List<Gift>>(
  (ref) => ref.watch(giftCatalogRepositoryProvider).fetchCatalog(),
);

String giftCategoryLabel(AppLocalizations l10n, GiftCategory category) => switch (category) {
      GiftCategory.gift => l10n.giftsTabGift,
      GiftCategory.privilege => l10n.giftsTabPrivilege,
      GiftCategory.custom => l10n.giftsTabCustom,
      GiftCategory.relationship => l10n.giftsTabRelationship,
      GiftCategory.props => l10n.giftsTabProps,
      GiftCategory.country => l10n.giftsTabCountry,
    };

/// Opens the room gift panel: pick who, which gift and how many, then send.
Future<void> showGiftSheet(
  BuildContext context, {
  required List<GiftRecipient> recipients,
  required int roomAudienceCount,
  required ValueChanged<GiftSendRequest> onSend,
}) {
  return showModalBottomSheet<void>(
    context: context,
    isScrollControlled: true,
    useSafeArea: true,
    backgroundColor: const Color(0xFF14111F),
    builder: (sheetContext) => SizedBox(
      height: MediaQuery.sizeOf(sheetContext).height * 0.72,
      child: GiftPanel(recipients: recipients, roomAudienceCount: roomAudienceCount, onSend: onSend),
    ),
  );
}

class GiftPanel extends ConsumerStatefulWidget {
  const GiftPanel({
    super.key,
    required this.recipients,
    required this.roomAudienceCount,
    required this.onSend,
  });

  final List<GiftRecipient> recipients;
  final int roomAudienceCount;
  final ValueChanged<GiftSendRequest> onSend;

  @override
  ConsumerState<GiftPanel> createState() => _GiftPanelState();
}

class _GiftPanelState extends ConsumerState<GiftPanel> {
  static const _quickQuantities = [1, 7, 77];

  late final Set<String> _selectedIds = {
    if (widget.recipients.isNotEmpty) widget.recipients.first.id,
  };
  GiftTarget _target = GiftTarget.selected;
  Gift? _gift;
  int _quantity = 1;

  int get _recipientCount => switch (_target) {
        GiftTarget.selected => _selectedIds.length,
        GiftTarget.allOnMic => widget.recipients.length,
        GiftTarget.allInRoom => widget.roomAudienceCount,
      };

  int get _total => _gift == null ? 0 : GiftSendRequest.totalCost(_gift!.priceCoins, _quantity, _recipientCount);

  void _toggleRecipient(GiftRecipient recipient) => setState(() {
        if (_target != GiftTarget.selected) {
          _target = GiftTarget.selected;
          _selectedIds.clear();
        }
        if (!_selectedIds.remove(recipient.id)) _selectedIds.add(recipient.id);
      });

  Future<void> _pickOtherQuantity() async {
    final l10n = context.l10n;
    final controller = TextEditingController();
    final value = await showDialog<int>(
      context: context,
      builder: (dialogContext) => AlertDialog(
        title: Text(l10n.giftsQuantityTitle),
        content: TextField(
          controller: controller,
          autofocus: true,
          keyboardType: TextInputType.number,
          inputFormatters: [FilteringTextInputFormatter.digitsOnly, LengthLimitingTextInputFormatter(4)],
          decoration: const InputDecoration(hintText: '1 – 9999'),
        ),
        actions: [
          TextButton(onPressed: () => Navigator.of(dialogContext).pop(), child: Text(l10n.commonCancel)),
          FilledButton(
            onPressed: () => Navigator.of(dialogContext).pop(int.tryParse(controller.text)),
            child: Text(l10n.commonContinue),
          ),
        ],
      ),
    );
    controller.dispose();
    if (value != null && value >= 1 && mounted) setState(() => _quantity = value);
  }

  void _send(int balance, int vipLevel) {
    final l10n = context.l10n;
    final gift = _gift;
    final String? problem = switch (gift) {
      null => l10n.giftsPickGift,
      _ when _recipientCount == 0 => l10n.giftsPickRecipient,
      Gift(:final requiredVip) when requiredVip > vipLevel => l10n.giftsVipOnly(requiredVip),
      _ when _total > balance => l10n.giftsNotEnough,
      _ => null,
    };
    if (problem != null || gift == null) {
      showSoulNotice(context, problem ?? l10n.giftsPickGift, type: SoulNoticeType.error);
      return;
    }
    final total = _total;

    final request = GiftSendRequest(
      gift: gift,
      quantity: _quantity,
      target: _target,
      recipients: switch (_target) {
        GiftTarget.selected => widget.recipients.where((r) => _selectedIds.contains(r.id)).toList(),
        _ => widget.recipients,
      },
      recipientCount: _recipientCount,
    );
    ref.read(giftSessionProvider.notifier).spend(total);
    Navigator.of(context).pop();
    widget.onSend(request);
  }

  @override
  Widget build(BuildContext context) {
    final l10n = context.l10n;
    final colors = context.soulColors;
    final session = ref.watch(giftSessionProvider);
    final wallet = ref.watch(walletSummaryProvider).value;
    final remaining = (wallet?.balanceCoins ?? 0) - session.spentCoins;
    final balance = remaining < 0 ? 0 : remaining;

    return Column(
      children: [
        if (ref.watch(giftCatalogRepositoryProvider).isDemo)
          const Padding(
            padding: EdgeInsetsDirectional.fromSTEB(SoulSpacing.lg, SoulSpacing.sm, SoulSpacing.lg, 0),
            child: Align(alignment: AlignmentDirectional.centerStart, child: DemoBadge()),
          ),
        const SizedBox(height: SoulSpacing.sm),
        GiftRecipientsRow(
          recipients: widget.recipients,
          selectedIds: _target == GiftTarget.selected ? _selectedIds : const {},
          target: _target,
          onToggle: _toggleRecipient,
          onTarget: (target) => setState(() => _target = target),
        ),
        Divider(height: SoulSpacing.lg, color: colors.border),
        GiftLevelBar(points: session.wealthPoints, pendingCoins: _total),
        Expanded(
          child: AsyncValueView<List<Gift>>(
            value: ref.watch(giftCatalogProvider),
            data: (gifts) => DefaultTabController(
              length: GiftCategory.values.length,
              child: Column(
                children: [
                  TabBar(
                    isScrollable: true,
                    tabAlignment: TabAlignment.start,
                    labelColor: colors.textPrimary,
                    unselectedLabelColor: colors.textSecondary,
                    labelStyle: Theme.of(context).textTheme.titleMedium?.copyWith(fontWeight: FontWeight.w800),
                    indicatorColor: colors.gold,
                    dividerColor: Colors.transparent,
                    tabs: [
                      for (final category in GiftCategory.values) Tab(text: giftCategoryLabel(l10n, category)),
                    ],
                  ),
                  Expanded(
                    child: TabBarView(
                      children: [
                        for (final category in GiftCategory.values)
                          category == GiftCategory.custom
                              ? const CustomGiftsIntro()
                              : _GiftGrid(
                                  gifts: gifts.where((g) => g.category == category).toList(),
                                  selected: _gift,
                                  vipLevel: session.vipLevel,
                                  onSelect: (gift) => setState(() => _gift = gift),
                                ),
                      ],
                    ),
                  ),
                ],
              ),
            ),
          ),
        ),
        GiftBottomBar(
          balance: balance,
          quantity: _quantity,
          quickQuantities: _quickQuantities,
          onQuantity: (q) => setState(() => _quantity = q),
          onOtherQuantity: _pickOtherQuantity,
          onTopUp: () {
            Navigator.of(context).pop();
            context.push(Routes.wallet);
          },
          onSend: () => _send(balance, session.vipLevel),
        ),
      ],
    );
  }
}

class GiftRecipientsRow extends StatelessWidget {
  const GiftRecipientsRow({
    super.key,
    required this.recipients,
    required this.selectedIds,
    required this.target,
    required this.onToggle,
    required this.onTarget,
  });

  final List<GiftRecipient> recipients;
  final Set<String> selectedIds;
  final GiftTarget target;
  final ValueChanged<GiftRecipient> onToggle;
  final ValueChanged<GiftTarget> onTarget;

  @override
  Widget build(BuildContext context) {
    final l10n = context.l10n;
    final colors = context.soulColors;
    return SizedBox(
      height: 52,
      child: Row(
        children: [
          Expanded(
            child: ListView.separated(
              scrollDirection: Axis.horizontal,
              padding: const EdgeInsetsDirectional.only(start: SoulSpacing.lg),
              itemCount: recipients.length,
              separatorBuilder: (context, index) => const SizedBox(width: SoulSpacing.sm),
              itemBuilder: (context, index) {
                final r = recipients[index];
                final selected = target == GiftTarget.allOnMic || selectedIds.contains(r.id);
                return Semantics(
                  selected: selected,
                  button: true,
                  label: r.displayName,
                  child: GestureDetector(
                    onTap: () => onToggle(r),
                    child: Stack(
                      clipBehavior: Clip.none,
                      children: [
                        Container(
                          padding: const EdgeInsets.all(2),
                          decoration: BoxDecoration(
                            shape: BoxShape.circle,
                            border: Border.all(color: selected ? colors.gold : Colors.transparent, width: 2),
                          ),
                          child: SoulAvatar(name: r.displayName, size: 40),
                        ),
                        PositionedDirectional(
                          end: -2,
                          bottom: 0,
                          child: Container(
                            constraints: const BoxConstraints(minWidth: 18),
                            padding: const EdgeInsets.symmetric(horizontal: 4),
                            decoration: BoxDecoration(
                              color: selected ? colors.gold : Colors.white,
                              borderRadius: BorderRadius.circular(SoulRadius.pill),
                              border: Border.all(color: const Color(0xFF14111F), width: 1.5),
                            ),
                            child: Text(
                              '${r.seat}',
                              textAlign: TextAlign.center,
                              style: const TextStyle(
                                color: Color(0xFF14111F),
                                fontSize: 10,
                                fontWeight: FontWeight.w800,
                              ),
                            ),
                          ),
                        ),
                      ],
                    ),
                  ),
                );
              },
            ),
          ),
          _TargetChip(
            icon: Icons.home_rounded,
            label: l10n.giftsAllRoom,
            selected: target == GiftTarget.allInRoom,
            onTap: () => onTarget(GiftTarget.allInRoom),
          ),
          const SizedBox(width: SoulSpacing.xs),
          _TargetChip(
            icon: Icons.mic_rounded,
            label: l10n.giftsAllMic,
            selected: target == GiftTarget.allOnMic,
            onTap: () => onTarget(GiftTarget.allOnMic),
          ),
          const SizedBox(width: SoulSpacing.md),
        ],
      ),
    );
  }
}

class _TargetChip extends StatelessWidget {
  const _TargetChip({required this.icon, required this.label, required this.selected, required this.onTap});

  final IconData icon;
  final String label;
  final bool selected;
  final VoidCallback onTap;

  @override
  Widget build(BuildContext context) {
    final colors = context.soulColors;
    return Material(
        color: selected ? colors.gold : colors.card,
        borderRadius: BorderRadius.circular(SoulRadius.md),
        child: InkWell(
          borderRadius: BorderRadius.circular(SoulRadius.md),
          onTap: onTap,
          child: Padding(
            padding: const EdgeInsets.symmetric(horizontal: SoulSpacing.sm, vertical: SoulSpacing.sm),
            child: Row(
              mainAxisSize: MainAxisSize.min,
              children: [
                Icon(icon, size: 16, color: selected ? colors.background : colors.textPrimary),
                const SizedBox(width: 2),
                Text(
                  label,
                  style: TextStyle(
                    fontSize: 12,
                    fontWeight: FontWeight.w700,
                    color: selected ? colors.background : colors.textPrimary,
                  ),
                ),
              ],
            ),
          ),
        ),
    );
  }
}

class GiftLevelBar extends StatelessWidget {
  const GiftLevelBar({super.key, required this.points, required this.pendingCoins});

  final int points;
  final int pendingCoins;

  @override
  Widget build(BuildContext context) {
    final l10n = context.l10n;
    final colors = context.soulColors;
    final level = WealthLevels.levelFor(points);
    final after = WealthLevels.levelFor(points + pendingCoins);
    final hint = after > level
        ? l10n.giftsLevelUpAfter(after)
        : l10n.giftsToNextLevel(DisplayFormat.compact(WealthLevels.remaining(points)), level + 1);

    return Padding(
      padding: const EdgeInsets.fromLTRB(SoulSpacing.lg, 0, SoulSpacing.lg, SoulSpacing.xs),
      child: Row(
        children: [
          Directionality(
            textDirection: TextDirection.ltr,
            child: Container(
              padding: const EdgeInsets.symmetric(horizontal: 8, vertical: 2),
              decoration: BoxDecoration(
                gradient: const LinearGradient(colors: SoulGradients.gold),
                borderRadius: BorderRadius.circular(SoulRadius.pill),
              ),
              child: Text(
                'Lv.$level',
                style: TextStyle(color: colors.background, fontSize: 11, fontWeight: FontWeight.w800),
              ),
            ),
          ),
          const SizedBox(width: SoulSpacing.sm),
          Expanded(
            child: Column(
              crossAxisAlignment: CrossAxisAlignment.start,
              children: [
                ClipRRect(
                  borderRadius: BorderRadius.circular(SoulRadius.pill),
                  child: LinearProgressIndicator(
                    value: WealthLevels.progress(points),
                    minHeight: 5,
                    color: colors.gold,
                    backgroundColor: colors.border,
                  ),
                ),
                const SizedBox(height: 2),
                Text(
                  hint,
                  style: TextStyle(fontSize: 11, color: after > level ? colors.gold : colors.textSecondary),
                  maxLines: 1,
                  overflow: TextOverflow.ellipsis,
                ),
              ],
            ),
          ),
          const SizedBox(width: SoulSpacing.sm),
          SizedBox(
            width: 112,
            child: OutlinedButton(
              style: OutlinedButton.styleFrom(
                foregroundColor: colors.gold,
                side: BorderSide(color: colors.gold.withValues(alpha: 0.5)),
                visualDensity: VisualDensity.compact,
                minimumSize: const Size(112, 36),
              ),
              onPressed: () => showSoulNotice(context, l10n.commonComingSoon),
              child: Text(l10n.giftsMyPrivileges, maxLines: 1, overflow: TextOverflow.ellipsis),
            ),
          ),
        ],
      ),
    );
  }
}

class _GiftGrid extends StatelessWidget {
  const _GiftGrid({required this.gifts, required this.selected, required this.vipLevel, required this.onSelect});

  final List<Gift> gifts;
  final Gift? selected;
  final int vipLevel;
  final ValueChanged<Gift> onSelect;

  @override
  Widget build(BuildContext context) {
    return GridView.builder(
      padding: const EdgeInsets.fromLTRB(SoulSpacing.md, SoulSpacing.sm, SoulSpacing.md, SoulSpacing.md),
      itemCount: gifts.length,
      gridDelegate: const SliverGridDelegateWithFixedCrossAxisCount(
        crossAxisCount: 4,
        mainAxisSpacing: SoulSpacing.sm,
        crossAxisSpacing: SoulSpacing.sm,
        childAspectRatio: 0.74,
      ),
      itemBuilder: (context, index) {
        final gift = gifts[index];
        return GiftTile(
          gift: gift,
          selected: identical(gift, selected) || gift.code == selected?.code,
          locked: gift.requiredVip > vipLevel,
          onTap: () => onSelect(gift),
        );
      },
    );
  }
}

/// One gift in the grid: picture, name, price and its badges (▶ animated, VIP lock, duration).
class GiftTile extends StatelessWidget {
  const GiftTile({super.key, required this.gift, required this.selected, required this.locked, this.onTap});

  final Gift gift;
  final bool selected;
  final bool locked;
  final VoidCallback? onTap;

  @override
  Widget build(BuildContext context) {
    final l10n = context.l10n;
    final colors = context.soulColors;
    final language = Localizations.localeOf(context).languageCode;
    final legendary = gift.tier == GiftTier.legendary;
    final radius = BorderRadius.circular(SoulRadius.md);
    final days = gift.durationDays;

    return Semantics(
      selected: selected,
      button: true,
      label: '${gift.localizedName(language)}, ${l10n.giftsCoins(gift.priceCoins)}',
      excludeSemantics: true,
      child: Material(
        color: selected
            ? colors.purple.withValues(alpha: 0.55)
            : legendary
                ? colors.gold.withValues(alpha: 0.075)
                : gift.tier == GiftTier.luxury
                    ? colors.purple.withValues(alpha: 0.10)
                    : Colors.transparent,
        borderRadius: radius,
        child: InkWell(
          borderRadius: radius,
          onTap: onTap,
          child: Container(
            decoration: BoxDecoration(
              borderRadius: radius,
              gradient: legendary && !selected
                  ? LinearGradient(
                      begin: Alignment.topLeft,
                      end: Alignment.bottomRight,
                      colors: [
                        colors.gold.withValues(alpha: 0.16),
                        colors.purple.withValues(alpha: 0.08),
                        Colors.transparent,
                      ],
                    )
                  : null,
              border: Border.all(
                color: selected
                    ? colors.gold
                    : legendary
                        ? colors.gold.withValues(alpha: 0.62)
                        : gift.tier == GiftTier.luxury
                            ? colors.purple.withValues(alpha: 0.42)
                            : Colors.transparent,
                width: selected ? 1.6 : legendary ? 1.25 : 1,
              ),
              boxShadow: legendary
                  ? [
                      BoxShadow(
                        color: colors.gold.withValues(alpha: selected ? 0.28 : 0.12),
                        blurRadius: selected ? 16 : 10,
                        spreadRadius: selected ? 1 : 0,
                      ),
                    ]
                  : null,
            ),
            child: Stack(
              children: [
                Padding(
                  padding: const EdgeInsets.fromLTRB(2, 14, 2, 4),
                  child: Column(
                    children: [
                      Expanded(
                        child: FittedBox(
                          child: Opacity(
                            opacity: locked ? 0.55 : 1,
                            child: Text(gift.emoji, style: const TextStyle(fontSize: 34)),
                          ),
                        ),
                      ),
                      const SizedBox(height: 2),
                      Text(
                        gift.localizedName(language),
                        style: TextStyle(fontSize: 11, color: colors.textSecondary),
                        maxLines: 1,
                        overflow: TextOverflow.ellipsis,
                      ),
                      Directionality(
                        textDirection: TextDirection.ltr,
                        child: Row(
                          mainAxisAlignment: MainAxisAlignment.center,
                          children: [
                            const CoinIcon(size: 11),
                            const SizedBox(width: 2),
                            Text(
                              DisplayFormat.compact(gift.priceCoins),
                              style: TextStyle(fontSize: 12, color: colors.textPrimary, fontWeight: FontWeight.w700),
                            ),
                          ],
                        ),
                      ),
                    ],
                  ),
                ),
                if (gift.animated)
                  PositionedDirectional(
                    top: 3,
                    end: 3,
                    child: Container(
                      decoration: BoxDecoration(color: colors.success, borderRadius: BorderRadius.circular(4)),
                      child: const Icon(Icons.play_arrow_rounded, size: 14, color: Colors.white),
                    ),
                  ),
                if (gift.requiredVip > 0)
                  PositionedDirectional(
                    top: 3,
                    start: 3,
                    child: _CornerChip(
                      icon: locked ? Icons.lock_rounded : null,
                      label: 'VIP${gift.requiredVip}',
                      color: const Color(0xFFB8641A),
                    ),
                  )
                else if (days != null)
                  PositionedDirectional(
                    top: 3,
                    start: 3,
                    child: _CornerChip(label: l10n.giftsDays(days), color: colors.purple),
                  ),
              ],
            ),
          ),
        ),
      ),
    );
  }
}

class _CornerChip extends StatelessWidget {
  const _CornerChip({required this.label, required this.color, this.icon});

  final String label;
  final Color color;
  final IconData? icon;

  @override
  Widget build(BuildContext context) {
    return Container(
      padding: const EdgeInsets.symmetric(horizontal: 4, vertical: 1),
      decoration: BoxDecoration(color: color, borderRadius: BorderRadius.circular(4)),
      child: Row(
        mainAxisSize: MainAxisSize.min,
        children: [
          if (icon != null) Icon(icon, size: 9, color: Colors.white),
          Text(label, style: const TextStyle(color: Colors.white, fontSize: 9, fontWeight: FontWeight.w800)),
        ],
      ),
    );
  }
}

class CustomGiftsIntro extends StatelessWidget {
  const CustomGiftsIntro({super.key});

  @override
  Widget build(BuildContext context) {
    final l10n = context.l10n;
    final colors = context.soulColors;
    final text = Theme.of(context).textTheme;
    return SingleChildScrollView(
      padding: const EdgeInsets.all(SoulSpacing.xl),
      child: Column(
        children: [
          Icon(Icons.auto_fix_high_rounded, size: 48, color: colors.gold),
          const SizedBox(height: SoulSpacing.md),
          Text(l10n.giftsCustomTitle, style: text.titleLarge, textAlign: TextAlign.center),
          const SizedBox(height: SoulSpacing.sm),
          Text(l10n.giftsCustomBody, style: text.bodyMedium, textAlign: TextAlign.center),
          const SizedBox(height: SoulSpacing.lg),
          OutlinedButton.icon(
            onPressed: () => showSoulNotice(context, l10n.commonComingSoon),
            icon: const Icon(Icons.add_photo_alternate_outlined),
            label: Text(l10n.giftsCustomAction),
          ),
        ],
      ),
    );
  }
}

class GiftBottomBar extends StatelessWidget {
  const GiftBottomBar({
    super.key,
    required this.balance,
    required this.quantity,
    required this.quickQuantities,
    required this.onQuantity,
    required this.onOtherQuantity,
    required this.onTopUp,
    required this.onSend,
  });

  final int balance;
  final int quantity;
  final List<int> quickQuantities;
  final ValueChanged<int> onQuantity;
  final VoidCallback onOtherQuantity;
  final VoidCallback onTopUp;
  final VoidCallback onSend;

  @override
  Widget build(BuildContext context) {
    final l10n = context.l10n;
    final colors = context.soulColors;
    final custom = !quickQuantities.contains(quantity);

    Widget qty(String label, bool selected, VoidCallback onTap) => InkWell(
          borderRadius: BorderRadius.circular(SoulRadius.sm),
          onTap: onTap,
          child: Container(
            padding: const EdgeInsets.symmetric(horizontal: 9, vertical: 6),
            decoration: BoxDecoration(
              color: selected ? colors.card : null,
              borderRadius: BorderRadius.circular(SoulRadius.sm),
            ),
            child: Text(
              label,
              style: TextStyle(
                fontWeight: FontWeight.w700,
                color: selected ? colors.textPrimary : colors.textSecondary,
              ),
            ),
          ),
        );

    return Container(
      padding: EdgeInsets.fromLTRB(
        SoulSpacing.md,
        SoulSpacing.sm,
        SoulSpacing.md,
        SoulSpacing.sm + MediaQuery.paddingOf(context).bottom,
      ),
      decoration: BoxDecoration(border: Border(top: BorderSide(color: colors.border))),
      child: Column(
        mainAxisSize: MainAxisSize.min,
        children: [
          Row(
            children: [
              Expanded(
                child: InkWell(
                  borderRadius: BorderRadius.circular(SoulRadius.pill),
                  onTap: onTopUp,
                  child: Padding(
                    padding: const EdgeInsets.all(SoulSpacing.xs),
                    child: Row(
                      mainAxisSize: MainAxisSize.min,
                      children: [
                        const CoinIcon(size: 20),
                        const SizedBox(width: SoulSpacing.xs),
                        Flexible(
                          child: Text(
                            DisplayFormat.compact(balance),
                            maxLines: 1,
                            overflow: TextOverflow.ellipsis,
                            style: const TextStyle(fontWeight: FontWeight.w800, fontSize: 16),
                          ),
                        ),
                        Icon(Icons.add_circle_outline_rounded, size: 16, color: colors.textSecondary),
                      ],
                    ),
                  ),
                ),
              ),
              const SizedBox(width: SoulSpacing.sm),
              SizedBox(
                width: 88,
                child: FilledButton(
                  style: FilledButton.styleFrom(
                    minimumSize: const Size(88, 40),
                    padding: const EdgeInsets.symmetric(horizontal: SoulSpacing.sm),
                    backgroundColor: const Color(0xFF8A2BE2),
                    foregroundColor: Colors.white,
                    shape: RoundedRectangleBorder(borderRadius: BorderRadius.circular(SoulRadius.md)),
                  ),
                  onPressed: onSend,
                  child: Text(l10n.giftsSend, maxLines: 1, overflow: TextOverflow.ellipsis),
                ),
              ),
            ],
          ),
          const SizedBox(height: SoulSpacing.xs),
          Row(
            mainAxisAlignment: MainAxisAlignment.spaceBetween,
            children: [
              for (final q in quickQuantities) qty('$q', quantity == q, () => onQuantity(q)),
              qty(custom ? '$quantity' : l10n.giftsOther, custom, onOtherQuantity),
            ],
          ),
        ],
      ),
    );
  }
}
