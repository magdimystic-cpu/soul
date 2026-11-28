import 'voice_room.dart';

/// Contract for room data. Phase 01 binds [DemoRoomsRepository]; the API-backed
/// implementation replaces it in the voice-rooms phase without touching the UI.
abstract interface class RoomsRepository {
  /// `true` while the implementation serves demo data (UI must show a demo badge).
  bool get isDemo;

  Future<List<VoiceRoom>> fetchLiveRooms({RoomCategory? category});

  Future<VoiceRoom?> fetchRoom(String roomId);
}
