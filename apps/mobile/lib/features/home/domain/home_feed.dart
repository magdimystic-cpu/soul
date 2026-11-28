import '../../events/domain/community_event.dart';
import '../../voice_rooms/domain/voice_room.dart';

/// Everything the Home tab shows, loaded in one go.
class HomeFeed {
  const HomeFeed({required this.liveRooms, required this.upcomingEvents, required this.isDemo});

  final List<VoiceRoom> liveRooms;
  final List<CommunityEvent> upcomingEvents;

  /// True when any underlying source serves demo data.
  final bool isDemo;
}
