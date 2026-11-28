import '../domain/friend.dart';

/// DEMO DATA — UI preview only. Not connected to the SOUL API.
class DemoFriendsRepository implements FriendsRepository {
  const DemoFriendsRepository();

  static const List<Friend> _friends = [
    Friend(id: 'demo-u1', displayName: 'نور', username: 'demo_noor', isOnline: true, currentRoomTitle: 'سهرة شعر وقصص'),
    Friend(id: 'demo-u3', displayName: 'ليلى', username: 'demo_layla', isOnline: true),
    Friend(id: 'demo-u4', displayName: 'Omar', username: 'demo_omar', isOnline: true, currentRoomTitle: 'Tech Talk Night'),
    Friend(id: 'demo-u6', displayName: 'ياسر', username: 'demo_yaser', isOnline: true),
    Friend(id: 'demo-u7', displayName: 'ريم', username: 'demo_reem'),
    Friend(id: 'demo-u8', displayName: 'Adam', username: 'demo_adam'),
  ];

  @override
  bool get isDemo => true;

  @override
  Future<List<Friend>> fetchFriends() async {
    await Future<void>.delayed(const Duration(milliseconds: 250));
    return _friends;
  }
}
