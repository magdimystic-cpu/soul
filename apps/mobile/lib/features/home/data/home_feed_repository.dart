import '../../events/domain/community_event.dart';
import '../../voice_rooms/domain/rooms_repository.dart';
import '../domain/home_feed.dart';

/// Aggregates the Home tab from feature repositories (loaded in parallel).
class HomeFeedRepository {
  const HomeFeedRepository({required this.rooms, required this.events, this.maxRooms = 3});

  final RoomsRepository rooms;
  final EventsRepository events;
  final int maxRooms;

  Future<HomeFeed> load() async {
    final (liveRooms, upcoming) = await (rooms.fetchLiveRooms(), events.fetchUpcoming()).wait;
    final sorted = [...liveRooms]..sort((a, b) => b.listenerCount.compareTo(a.listenerCount));
    return HomeFeed(
      liveRooms: sorted.take(maxRooms).toList(growable: false),
      upcomingEvents: upcoming,
      isDemo: rooms.isDemo || events.isDemo,
    );
  }
}
