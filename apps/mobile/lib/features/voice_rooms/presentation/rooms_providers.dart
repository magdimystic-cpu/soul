import 'package:flutter_riverpod/flutter_riverpod.dart';

import '../data/demo_rooms_repository.dart';
import '../domain/ranked_user.dart';
import '../domain/rooms_repository.dart';
import '../domain/voice_room.dart';

final roomsRepositoryProvider = Provider<RoomsRepository>((ref) => const DemoRoomsRepository());

/// Live rooms for one tab of the Rooms page.
final liveRoomsProvider = FutureProvider.family<List<VoiceRoom>, RoomsTab>(
  (ref, tab) => ref.watch(roomsRepositoryProvider).fetchLiveRooms(tab: tab),
);

/// Top 3 of this week's wealth ranking (shown above the Explore grid).
final wealthTopProvider = FutureProvider<List<RankedUser>>(
  (ref) => ref.watch(roomsRepositoryProvider).fetchWealthRanking(),
);

final roomDetailsProvider = FutureProvider.family<VoiceRoom?, String>(
  (ref, roomId) => ref.watch(roomsRepositoryProvider).fetchRoom(roomId),
);
