/// Wealth level grows with coins spent on gifts.
/// Reaching level `n` needs `1000 · n²` coins in total (Lv.1 = 1,000 · Lv.10 = 100,000).
abstract final class WealthLevels {
  static const int maxLevel = 99;

  static int pointsFor(int level) => level <= 0 ? 0 : 1000 * level * level;

  static int levelFor(int points) {
    var level = 0;
    while (level < maxLevel && pointsFor(level + 1) <= points) {
      level++;
    }
    return level;
  }

  /// Progress from the current level to the next one, 0.0–1.0.
  static double progress(int points) {
    final level = levelFor(points);
    if (level >= maxLevel) return 1;
    final start = pointsFor(level);
    return (points - start) / (pointsFor(level + 1) - start);
  }

  /// Coins still needed to reach the next level.
  static int remaining(int points) {
    final level = levelFor(points);
    return level >= maxLevel ? 0 : pointsFor(level + 1) - points;
  }
}
