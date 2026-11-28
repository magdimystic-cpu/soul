import 'package:flutter_test/flutter_test.dart';
import 'package:soul/core/utils/display_format.dart';
import 'package:soul/features/voice_rooms/data/demo_rooms_repository.dart';
import 'package:soul/features/voice_rooms/domain/voice_room.dart';

void main() {
  const repo = DemoRoomsRepository(latency: Duration.zero);

  group('rooms tabs', () {
    test('every tab has demo rooms and filters match the tab', () async {
      final all = await repo.fetchLiveRooms();
      expect(all.length, greaterThanOrEqualTo(10));

      final pk = await repo.fetchLiveRooms(tab: RoomsTab.pk);
      expect(pk, isNotEmpty);
      expect(pk.every((r) => r.inPk), isTrue);

      final family = await repo.fetchLiveRooms(tab: RoomsTab.family);
      expect(family, isNotEmpty);
      expect(family.every((r) => r.familyName != null), isTrue);

      final game = await repo.fetchLiveRooms(tab: RoomsTab.game);
      expect(game, isNotEmpty);
      expect(game.every((r) => r.category == RoomCategory.gaming), isTrue);
    });

    test('hot is sorted by people in the room, most first', () async {
      final hot = await repo.fetchLiveRooms(tab: RoomsTab.hot);
      for (var i = 1; i < hot.length; i++) {
        expect(hot[i - 1].audienceCount, greaterThanOrEqualTo(hot[i].audienceCount));
      }
    });

    test('every demo room shows a valid country flag', () async {
      for (final room in await repo.fetchLiveRooms()) {
        expect(DisplayFormat.flag(room.countryCode), isNotEmpty, reason: room.id);
        expect(room.level, greaterThan(0));
      }
    });
  });

  test('wealth ranking returns the top 3 in rank order', () async {
    final top = await repo.fetchWealthRanking();
    expect(top.map((u) => u.rank), [1, 2, 3]);
    expect(top[0].score, greaterThan(top[1].score));
    expect(top[1].score, greaterThan(top[2].score));
  });

  group('DisplayFormat', () {
    test('compact counts', () {
      expect(DisplayFormat.compact(950), '950');
      expect(DisplayFormat.compact(1000), '1K');
      expect(DisplayFormat.compact(1234), '1.2K');
      expect(DisplayFormat.compact(56000), '56K');
      expect(DisplayFormat.compact(1250000), '1.3M');
      expect(DisplayFormat.compact(1840000), '1.8M');
    });

    test('flags', () {
      expect(DisplayFormat.flag('ye'), '🇾🇪');
      expect(DisplayFormat.flag('SA'), '🇸🇦');
      expect(DisplayFormat.flag(null), '');
      expect(DisplayFormat.flag('YEM'), '');
    });
  });
}
