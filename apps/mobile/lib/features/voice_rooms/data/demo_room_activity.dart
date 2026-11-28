import 'dart:math';

import '../domain/room_message.dart';

/// DEMO DATA — scripted chat lines and VIP entrances so the room feels alive in preview.
class DemoRoomActivity implements RoomActivitySource {
  DemoRoomActivity({Random? random}) : _random = random ?? Random();

  final Random _random;
  int _counter = 0;

  static const _people = [
    ('نور', 7, 42), ('سامي', 0, 12), ('ليلى', 2, 25), ('Omar', 5, 33), ('ريم', 0, 8),
    ('خالد', 6, 51), ('سارة', 1, 17), ('Adam', 3, 21), ('منى', 0, 5), ('فهد', 4, 29),
  ];

  static const _lines = [
    'مساء الخير على الجميع 🌙',
    'الصوت واضح ما شاء الله',
    'نورتوا الغرفة ✨',
    'Hello from Cairo 👋',
    'ممكن أطلع مايك؟ 🎤',
    'هههههه 😂',
    'أحلى سهرة والله',
    'Who is singing next?',
    'تحية للمضيف 👑',
    'الله يسعدكم 💜',
  ];

  (String, int, int) _person() => _people[_random.nextInt(_people.length)];

  @override
  bool get isDemo => true;

  @override
  RoomMessage nextChatMessage() {
    final (name, vip, level) = _person();
    return RoomMessage(
      id: 'demo-msg-${_counter++}',
      kind: RoomMessageKind.text,
      senderName: name,
      vipLevel: vip,
      level: level,
      text: _lines[_random.nextInt(_lines.length)],
    );
  }

  @override
  RoomMessage nextEntrance() {
    // Entrances are shown for VIP visitors only.
    var person = _person();
    while (person.$2 == 0) {
      person = _person();
    }
    final (name, vip, level) = person;
    return RoomMessage(
      id: 'demo-entry-${_counter++}',
      kind: RoomMessageKind.entry,
      senderName: name,
      vipLevel: vip,
      level: level,
    );
  }
}
