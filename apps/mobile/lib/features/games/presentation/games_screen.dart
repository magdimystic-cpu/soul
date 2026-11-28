import 'package:material_ui/material_ui.dart';

import '../../../core/localization/l10n.dart';
import '../../../core/theme/soul_theme.dart';
import '../../../core/theme/soul_tokens.dart';
import '../../../core/widgets/soul_card.dart';
import '../../../core/widgets/soul_feedback.dart';
import '../domain/party_game.dart';

class GamesScreen extends StatelessWidget {
  const GamesScreen({super.key});

  @override
  Widget build(BuildContext context) {
    final l10n = context.l10n;
    final colors = context.soulColors;
    final text = Theme.of(context).textTheme;

    return Scaffold(
      appBar: AppBar(title: Text(l10n.gamesTitle)),
      body: ListView(
        padding: const EdgeInsets.all(SoulSpacing.lg),
        children: [
          Text(l10n.gamesSubtitle, style: text.bodyMedium),
          const SizedBox(height: SoulSpacing.lg),
          GridView.count(
            crossAxisCount: 3,
            shrinkWrap: true,
            physics: const NeverScrollableScrollPhysics(),
            mainAxisSpacing: SoulSpacing.md,
            crossAxisSpacing: SoulSpacing.md,
            childAspectRatio: 0.85,
            children: [
              for (final game in PartyGame.values)
                SoulCard(
                  gradient: true,
                  padding: const EdgeInsets.all(SoulSpacing.sm),
                  onTap: () => showSoulNotice(context, l10n.commonComingSoon),
                  child: Column(
                    mainAxisAlignment: MainAxisAlignment.center,
                    children: [
                      Text(game.emoji, style: const TextStyle(fontSize: 40)),
                      const SizedBox(height: SoulSpacing.sm),
                      Text(game.label(l10n), style: text.titleMedium),
                      Text(l10n.commonComingSoon, style: TextStyle(color: colors.gold, fontSize: 11)),
                    ],
                  ),
                ),
            ],
          ),
        ],
      ),
    );
  }
}
