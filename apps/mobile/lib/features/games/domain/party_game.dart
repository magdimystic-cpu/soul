import '../../../core/localization/l10n.dart';

/// Party games played inside rooms. Availability and the currency they use are decided
/// in the games phase (store rules on chance-based games with purchased coins apply).
enum PartyGame {
  fruit('🍉'),
  burger('🍔'),
  luckyWheel('🎡'),
  race('🏇'),
  dice('🎲'),
  quiz('🧠');

  const PartyGame(this.emoji);

  final String emoji;

  String label(AppLocalizations l10n) => switch (this) {
        PartyGame.fruit => l10n.gameFruit,
        PartyGame.burger => l10n.gameBurger,
        PartyGame.luckyWheel => l10n.gameLuckyWheel,
        PartyGame.race => l10n.gameRace,
        PartyGame.dice => l10n.gameDice,
        PartyGame.quiz => l10n.gameQuiz,
      };
}
