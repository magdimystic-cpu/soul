import '../domain/daily_reward.dart';

/// DEMO DATA — the reward table is a placeholder; claims are local to this preview.
class DemoRewardsRepository implements RewardsRepository {
  const DemoRewardsRepository();

  @override
  bool get isDemo => true;

  @override
  List<DailyReward> weeklyCycle() => const [
        DailyReward(day: 1, emoji: '🌹', coins: 5),
        DailyReward(day: 2, emoji: '☕', coins: 10),
        DailyReward(day: 3, emoji: '💜', coins: 15),
        DailyReward(day: 4, emoji: '🌙', coins: 20),
        DailyReward(day: 5, emoji: '⭐', coins: 30),
        DailyReward(day: 6, emoji: '👑', coins: 50),
        DailyReward(day: 7, emoji: '🦁', coins: 100),
      ];
}
