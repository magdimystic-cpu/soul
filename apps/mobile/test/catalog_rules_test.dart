import 'dart:math';

import 'package:flutter_test/flutter_test.dart';
import 'package:soul/features/gifts/data/demo_gift_catalog.dart';
import 'package:soul/features/gifts/domain/gift.dart';
import 'package:soul/features/voice_rooms/data/demo_room_activity.dart';
import 'package:soul/features/voice_rooms/data/demo_rooms_repository.dart';
import 'package:soul/features/voice_rooms/domain/room_message.dart';
import 'package:soul/features/voice_rooms/domain/voice_room.dart';

void main() {
  group('mic seats', () {
    test('rooms default to 16 seats and are clamped to 16–20', () {
      const room = VoiceRoom(id: 'r', title: 't', category: RoomCategory.chat, listenerCount: 0);
      expect(room.seatCount, 16);
      expect(room.copyWith(micSeats: 20).seatCount, 20);
      expect(room.copyWith(micSeats: 3).seatCount, 16);
      expect(room.copyWith(micSeats: 40).seatCount, 20);
    });

    test('demo rooms never seat more speakers than mics', () async {
      final rooms = await const DemoRoomsRepository(latency: Duration.zero).fetchLiveRooms();
      for (final room in rooms) {
        expect(room.seatCount, inInclusiveRange(16, 20));
        expect(room.speakers.length, lessThanOrEqualTo(room.seatCount));
        expect(room.freeSeats, room.seatCount - room.speakers.length);
      }
    });
  });

  group('gift catalog', () {
    test('every tier has gifts and legendary gifts reach 100 USD or more', () async {
      final gifts = await const DemoGiftCatalogRepository().fetchCatalog();
      for (final tier in GiftTier.values) {
        expect(gifts.where((g) => g.tier == tier), isNotEmpty, reason: tier.name);
      }
      final legendary = gifts.where((g) => g.tier == GiftTier.legendary);
      expect(legendary.map((g) => g.approxUsd).reduce((a, b) => a > b ? a : b), greaterThanOrEqualTo(100));
    });

    test('tiers are ordered by price', () async {
      final gifts = await const DemoGiftCatalogRepository().fetchCatalog();
      int maxOf(GiftTier t) => gifts.where((g) => g.tier == t).map((g) => g.priceCoins).reduce((a, b) => a > b ? a : b);
      int minOf(GiftTier t) => gifts.where((g) => g.tier == t).map((g) => g.priceCoins).reduce((a, b) => a < b ? a : b);
      for (var i = 1; i < GiftTier.values.length; i++) {
        expect(minOf(GiftTier.values[i]), greaterThan(maxOf(GiftTier.values[i - 1])));
      }
    });
  });

  test('room entrances are announced for VIP visitors only', () {
    final activity = DemoRoomActivity(random: Random(7));
    for (var i = 0; i < 50; i++) {
      final entry = activity.nextEntrance();
      expect(entry.kind, RoomMessageKind.entry);
      expect(entry.vipLevel, greaterThan(0));
    }
  });
}
