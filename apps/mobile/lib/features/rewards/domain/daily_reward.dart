/// One day of the 7-day check-in cycle.
class DailyReward {
  const DailyReward({required this.day, required this.emoji, required this.coins});

  final int day;
  final String emoji;
  final int coins;
}

abstract interface class RewardsRepository {
  bool get isDemo;
  List<DailyReward> weeklyCycle();
}
