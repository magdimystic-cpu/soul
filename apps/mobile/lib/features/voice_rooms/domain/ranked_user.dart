/// One row of a leaderboard (wealth = coins spent on gifts in the period).
class RankedUser {
  const RankedUser({
    required this.rank,
    required this.userId,
    required this.displayName,
    required this.score,
    this.vipLevel = 0,
    this.frameId,
  });

  final int rank;
  final String userId;
  final String displayName;
  final int score;
  final int vipLevel;
  final String? frameId;
}
