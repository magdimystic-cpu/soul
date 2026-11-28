import 'package:flutter_riverpod/flutter_riverpod.dart';
import 'package:material_ui/material_ui.dart';

import '../../../core/localization/l10n.dart';
import '../../../core/theme/soul_theme.dart';
import '../../../core/theme/soul_tokens.dart';
import '../../../core/widgets/soul_brand.dart';
import '../../../core/widgets/soul_button.dart';
import '../../../core/widgets/soul_feedback.dart';
import '../data/demo_rewards_repository.dart';
import '../domain/daily_reward.dart';

final rewardsRepositoryProvider = Provider<RewardsRepository>((ref) => const DemoRewardsRepository());

/// Number of days already claimed in the current cycle (preview only, not persisted).
class ClaimedDays extends Notifier<int> {
  @override
  int build() => 2;

  bool claimToday(int cycleLength) {
    if (state >= cycleLength) return false;
    state = state + 1;
    return true;
  }
}

final claimedDaysProvider = NotifierProvider<ClaimedDays, int>(ClaimedDays.new);

class DailyRewardsScreen extends ConsumerWidget {
  const DailyRewardsScreen({super.key});

  @override
  Widget build(BuildContext context, WidgetRef ref) {
    final l10n = context.l10n;
    final colors = context.soulColors;
    final text = Theme.of(context).textTheme;
    final repository = ref.watch(rewardsRepositoryProvider);
    final rewards = repository.weeklyCycle();
    final claimed = ref.watch(claimedDaysProvider);
    final allClaimed = claimed >= rewards.length;

    return Scaffold(
      appBar: AppBar(
        title: Text(l10n.dailyTitle),
        actions: [
          if (repository.isDemo) const Padding(padding: EdgeInsetsDirectional.only(end: 16), child: DemoBadge()),
        ],
      ),
      body: ListView(
        padding: const EdgeInsets.all(SoulSpacing.lg),
        children: [
          Text(l10n.dailySubtitle, style: text.bodyMedium, textAlign: TextAlign.center),
          const SizedBox(height: SoulSpacing.xl),
          GridView.builder(
            shrinkWrap: true,
            physics: const NeverScrollableScrollPhysics(),
            itemCount: rewards.length,
            gridDelegate: const SliverGridDelegateWithFixedCrossAxisCount(
              crossAxisCount: 4,
              mainAxisSpacing: SoulSpacing.md,
              crossAxisSpacing: SoulSpacing.md,
              childAspectRatio: 0.72,
            ),
            itemBuilder: (context, index) {
              final reward = rewards[index];
              final isClaimed = index < claimed;
              final isToday = index == claimed;
              final bigOne = reward.day == rewards.length;
              return AnimatedContainer(
                duration: SoulMotion.normal,
                decoration: BoxDecoration(
                  gradient: isToday || bigOne ? colors.brandGradient : null,
                  color: isToday || bigOne ? null : colors.card,
                  borderRadius: BorderRadius.circular(SoulRadius.lg),
                  border: Border.all(
                    color: isToday ? colors.gold : colors.border,
                    width: isToday ? 2 : 1,
                  ),
                ),
                child: Opacity(
                  opacity: isClaimed ? 0.45 : 1,
                  child: Column(
                    mainAxisAlignment: MainAxisAlignment.center,
                    children: [
                      Text(l10n.dailyDay(reward.day), style: text.labelMedium),
                      const SizedBox(height: SoulSpacing.xs),
                      Text(reward.emoji, style: const TextStyle(fontSize: 28)),
                      const SizedBox(height: SoulSpacing.xs),
                      isClaimed
                          ? Icon(Icons.check_circle_rounded, color: colors.success, size: 18)
                          : Text('+${reward.coins}', style: TextStyle(color: colors.gold, fontWeight: FontWeight.w700)),
                    ],
                  ),
                ),
              );
            },
          ),
          const SizedBox(height: SoulSpacing.xxl),
          SoulButton(
            label: allClaimed ? l10n.dailyClaimed : l10n.dailyClaim,
            icon: Icons.card_giftcard_rounded,
            onPressed: allClaimed
                ? null
                : () {
                    final ok = ref.read(claimedDaysProvider.notifier).claimToday(rewards.length);
                    if (ok) showSoulNotice(context, l10n.dailyClaimed, type: SoulNoticeType.success);
                  },
          ),
        ],
      ),
    );
  }
}
