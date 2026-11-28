import 'ranked_user.dart';
import 'voice_room.dart';

/// Contract for room data. Phase 01 binds [DemoRoomsRepository]; the API-backed
/// implementation replaces it in the voice-rooms phase without touching the UI.
abstract interface class RoomsRepository {
  /// `true` while the implementation serves demo data (UI must show a demo badge).
  bool get isDemo;

  /// Live rooms for a Rooms-page tab. Explore = everything, Hot = most people first.
  Future<List<VoiceRoom>> fetchLiveRooms({RoomsTab tab = RoomsTab.explore});

  /// This week's top gift senders (wealth ranking), best first.
  Future<List<RankedUser>> fetchWealthRanking({int limit = 3});

  Future<VoiceRoom?> fetchRoom(String roomId);
}
