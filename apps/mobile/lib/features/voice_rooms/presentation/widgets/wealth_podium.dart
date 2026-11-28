import 'package:material_ui/material_ui.dart';

import '../../../../core/localization/l10n.dart';
import '../../../../core/theme/soul_theme.dart';
import '../../../../core/theme/soul_tokens.dart';
import '../../../../core/utils/display_format.dart';
import '../../../../core/widgets/soul_badges.dart';
import '../../../store/data/demo_store_repository.dart';
import '../../../store/presentation/framed_avatar.dart';
import '../../domain/ranked_user.dart';

/// Weekly wealth ranking, top 3 on a podium (2nd · 1st · 3rd).
class WealthPodium extends StatelessWidget {
  const WealthPodium({super.key, required this.top, this.onTap});

  final List<RankedUser> top;
  final VoidCallback? onTap;

  static const medal = [Color(0xFFFFD45C), Color(0xFFD9DDE6), Color(0xFFE0995E)];

  @override
  Widget build(BuildContext context) {
    final l10n = context.l10n;
    final colors = context.soulColors;
    final text = Theme.of(context).textTheme;
    if (top.isEmpty) return const SizedBox.shrink();

    RankedUser? at(int rank) => top.where((u) => u.rank == rank).firstOrNull;
    final order = [at(2), at(1), at(3)];
    final radius = BorderRadius.circular(SoulRadius.lg);

    return Material(
      color: Colors.transparent,
      child: InkWell(
        borderRadius: radius,
        onTap: onTap,
        child: Ink(
          padding: const EdgeInsets.fromLTRB(SoulSpacing.md, SoulSpacing.md, SoulSpacing.md, SoulSpacing.sm),
          decoration: BoxDecoration(
            borderRadius: radius,
            gradient: const LinearGradient(
              begin: Alignment.topCenter,
              end: Alignment.bottomCenter,
              colors: [Color(0xFF3A2A12), Color(0xFF211A32)],
            ),
            border: Border.all(color: colors.gold.withValues(alpha: 0.35)),
          ),
          child: Column(
            children: [
              Row(
                children: [
                  Icon(Icons.emoji_events_rounded, color: colors.gold, size: 20),
                  const SizedBox(width: SoulSpacing.xs),
                  Text(l10n.roomsWealthTitle, style: text.titleMedium?.copyWith(color: colors.gold)),
                  const Spacer(),
                  Text(l10n.roomsWealthWeekly, style: text.labelMedium),
                  Icon(
                    context.isRtl ? Icons.chevron_left_rounded : Icons.chevron_right_rounded,
                    color: colors.textSecondary,
                  ),
                ],
              ),
              const SizedBox(height: SoulSpacing.sm),
              Row(
                crossAxisAlignment: CrossAxisAlignment.end,
                children: [
                  for (final user in order)
                    Expanded(child: user == null ? const SizedBox.shrink() : _PodiumSpot(user: user)),
                ],
              ),
            ],
          ),
        ),
      ),
    );
  }
}

class _PodiumSpot extends StatelessWidget {
  const _PodiumSpot({required this.user});

  final RankedUser user;

  @override
  Widget build(BuildContext context) {
    final text = Theme.of(context).textTheme;
    final first = user.rank == 1;
    final medal = WealthPodium.medal[(user.rank - 1).clamp(0, 2)];

    return Column(
      mainAxisSize: MainAxisSize.min,
      children: [
        Icon(Icons.workspace_premium_rounded, color: medal, size: first ? 26 : 20),
        FramedAvatar(
          name: user.displayName,
          frame: DemoStoreRepository.byId(user.frameId),
          size: first ? 58 : 46,
        ),
        const SizedBox(height: SoulSpacing.xs),
        Text(
          user.displayName,
          style: text.labelLarge,
          maxLines: 1,
          overflow: TextOverflow.ellipsis,
        ),
        VipBadge(level: user.vipLevel),
        const SizedBox(height: 2),
        Directionality(
          textDirection: TextDirection.ltr,
          child: Row(
            mainAxisSize: MainAxisSize.min,
            children: [
              Icon(Icons.diamond_rounded, size: 12, color: medal),
              const SizedBox(width: 2),
              Text(
                DisplayFormat.compact(user.score),
                style: text.labelSmall?.copyWith(color: medal, fontWeight: FontWeight.w700),
              ),
            ],
          ),
        ),
        Container(
          margin: const EdgeInsets.only(top: SoulSpacing.xs),
          height: first ? 10 : 6,
          decoration: BoxDecoration(
            color: medal.withValues(alpha: 0.35),
            borderRadius: const BorderRadius.vertical(top: Radius.circular(4)),
          ),
        ),
      ],
    );
  }
}
