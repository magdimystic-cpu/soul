/// A confirmed friend as shown in lists and presence strips.
class Friend {
  const Friend({
    required this.id,
    required this.displayName,
    required this.username,
    this.avatarUrl,
    this.isOnline = false,
    this.currentRoomTitle,
  });

  final String id;
  final String displayName;
  final String username;
  final String? avatarUrl;
  final bool isOnline;

  /// Title of the room the friend is in right now (respecting their privacy settings).
  final String? currentRoomTitle;
}

abstract interface class FriendsRepository {
  bool get isDemo;
  Future<List<Friend>> fetchFriends();
}
