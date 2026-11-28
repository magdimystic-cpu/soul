import '../domain/rooms_repository.dart';
import '../domain/voice_room.dart';

/// DEMO DATA — UI preview only. Not connected to the SOUL API.
class DemoRoomsRepository implements RoomsRepository {
  const DemoRoomsRepository({this.latency = const Duration(milliseconds: 350)});

  final Duration latency;

  static const List<VoiceRoom> _rooms = [
    VoiceRoom(
      id: 'demo-room-1',
      title: 'سهرة شعر وقصص',
      topic: 'نتبادل القصائد والحكايات القصيرة',
      category: RoomCategory.chat,
      listenerCount: 214,
      speakers: [
        RoomSpeaker(id: 'demo-u1', displayName: 'نور', isHost: true, isSpeaking: true),
        RoomSpeaker(id: 'demo-u2', displayName: 'سامي'),
        RoomSpeaker(id: 'demo-u3', displayName: 'ليلى', isSpeaking: true),
      ],
    ),
    VoiceRoom(
      id: 'demo-room-2',
      title: 'Tech Talk Night',
      topic: 'Building apps in 2026',
      category: RoomCategory.learning,
      language: 'en',
      listenerCount: 96,
      speakers: [
        RoomSpeaker(id: 'demo-u4', displayName: 'Omar', isHost: true),
        RoomSpeaker(id: 'demo-u5', displayName: 'Huda', isSpeaking: true),
      ],
    ),
    VoiceRoom(
      id: 'demo-room-3',
      title: 'جلسة عود هادئة',
      topic: 'موسيقى حية وطلبات المستمعين',
      category: RoomCategory.music,
      listenerCount: 158,
      speakers: [
        RoomSpeaker(id: 'demo-u6', displayName: 'ياسر', isHost: true, isSpeaking: true),
      ],
    ),
    VoiceRoom(
      id: 'demo-room-4',
      title: 'تعلّم الإنجليزية معاً',
      topic: 'محادثة للمبتدئين',
      category: RoomCategory.learning,
      listenerCount: 73,
      speakers: [
        RoomSpeaker(id: 'demo-u7', displayName: 'ريم', isHost: true),
        RoomSpeaker(id: 'demo-u8', displayName: 'Adam'),
      ],
    ),
    VoiceRoom(
      id: 'demo-room-5',
      title: 'Gaming Lounge',
      topic: 'Weekend squads',
      category: RoomCategory.gaming,
      language: 'en',
      listenerCount: 41,
      speakers: [
        RoomSpeaker(id: 'demo-u9', displayName: 'Khaled', isHost: true, isSpeaking: true),
      ],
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
