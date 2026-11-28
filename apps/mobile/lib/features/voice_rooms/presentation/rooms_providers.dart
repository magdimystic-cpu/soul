import 'package:flutter_riverpod/flutter_riverpod.dart';

import '../data/demo_rooms_repository.dart';
import '../domain/rooms_repository.dart';
import '../domain/voice_room.dart';

final roomsRepositoryProvider = Provider<RoomsRepository>((ref) => const DemoRoomsRepository());

/// Selected discovery filter (`null` = all categories).
class RoomCategoryFilter extends Notifier<RoomCategory?> {
  @override
  RoomCategory? build() => null;

  void select(RoomCategory? category) => state = category;
}

final roomCategoryFilterProvider =
    NotifierProvider<RoomCategoryFilter, RoomCategory?>(RoomCategoryFilter.new);

final liveRoomsProvider = FutureProvider<List<VoiceRoom>>((ref) {
  final category = ref.watch(roomCategoryFilterProvider);
  return ref.watch(roomsRepositoryProvider).fetchLiveRooms(category: category);
});

final roomDetailsProvider = FutureProvider.family<VoiceRoom?, String>(
  (ref, roomId) => ref.watch(roomsRepositoryProvider).fetchRoom(roomId),
);
