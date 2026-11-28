enum RoomMessageKind { text, system, gift, entry }

/// One line in the room's live chat.
class RoomMessage {
  const RoomMessage({
    required this.id,
    required this.kind,
    required this.senderName,
    this.text = '',
    this.vipLevel = 0,
    this.level = 1,
    this.giftEmoji,
    this.giftName,
    this.receiverName,
  });

  final String id;
  final RoomMessageKind kind;
  final String senderName;
  final String text;
  final int vipLevel;
  final int level;
  final String? giftEmoji;
  final String? giftName;
  final String? receiverName;
}

/// Source of live room events (chat lines, VIP entrances). The realtime gateway
/// implements it in the voice-rooms phase; Phase 01 uses a scripted demo feed.
abstract interface class RoomActivitySource {
  bool get isDemo;
  RoomMessage nextChatMessage();
  RoomMessage nextEntrance();
}
