import '../domain/rooms_repository.dart';
import '../domain/voice_room.dart';

/// DEMO DATA — UI preview only. Not connected to the SOUL API.
class DemoRoomsRepository implements RoomsRepository {
  const DemoRoomsRepository({this.latency = const Duration(milliseconds: 350)});

  final Duration latency;

  static const List<String> _names = [
    'نور', 'سامي', 'ليلى', 'ياسر', 'ريم', 'Omar', 'Huda', 'خالد', 'سارة', 'Adam',
    'منى', 'فهد', 'Lina', 'علي', 'جود', 'Yousef', 'رهف', 'Karim', 'هيا', 'Zaid',
  ];

  /// Fills the first [count] seats; seat 1 is the host. Every 3rd speaker is talking.
  static List<RoomSpeaker> _stage(String roomId, int count, {int offset = 0}) => [
        for (var i = 0; i < count; i++)
          RoomSpeaker(
            id: '$roomId-seat-${i + 1}',
            displayName: _names[(i + offset) % _names.length],
            isHost: i == 0,
            isSpeaking: i % 3 == 0,
          ),
      ];

  static final List<VoiceRoom> _rooms = [
    VoiceRoom(
      id: 'demo-room-1',
      title: 'سهرة شعر وقصص',
      topic: 'نتبادل القصائد والحكايات القصيرة',
      category: RoomCategory.chat,
      listenerCount: 214,
      micSeats: 20,
      speakers: _stage('demo-room-1', 14),
    ),
    VoiceRoom(
      id: 'demo-room-2',
      title: 'Tech Talk Night',
      topic: 'Building apps in 2026',
      category: RoomCategory.learning,
      language: 'en',
      listenerCount: 96,
      speakers: _stage('demo-room-2', 9, offset: 5),
    ),
    VoiceRoom(
      id: 'demo-room-3',
      title: 'جلسة عود هادئة',
      topic: 'موسيقى حية وطلبات المستمعين',
      category: RoomCategory.music,
      listenerCount: 158,
      speakers: _stage('demo-room-3', 6, offset: 3),
    ),
    VoiceRoom(
      id: 'demo-room-4',
      title: 'تعلّم الإنجليزية معاً',
      topic: 'محادثة للمبتدئين',
      category: RoomCategory.learning,
      listenerCount: 73,
      micSeats: 20,
      speakers: _stage('demo-room-4', 18, offset: 4),
    ),
    VoiceRoom(
      id: 'demo-room-5',
      title: 'Gaming Lounge',
      topic: 'Weekend squads',
      category: RoomCategory.gaming,
      language: 'en',
      listenerCount: 41,
      speakers: _stage('demo-room-5', 4, offset: 15),
    ),
  ];

  @override
  bool get isDemo => true;

  @override
  Future<List<VoiceRoom>> fetchLiveRooms({RoomCategory? category}) async {
    await Future<void>.delayed(latency);
    return category == null ? _rooms : _rooms.where((r) => r.category == category).toList();
  }

  @override
  Future<VoiceRoom?> fetchRoom(String roomId) async {
    await Future<void>.delayed(latency);
    for (final room in _rooms) {
      if (room.id == roomId) return room;
    }
    return null;
  }
}
