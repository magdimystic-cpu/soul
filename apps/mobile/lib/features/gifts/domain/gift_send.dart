import 'gift.dart';

/// Someone on a mic seat who can receive a gift.
class GiftRecipient {
  const GiftRecipient({required this.id, required this.displayName, required this.seat, this.frameId});

  final String id;
  final String displayName;

  /// 1-based mic seat number shown on the avatar.
  final int seat;
  final String? frameId;
}

/// Who the gift goes to.
enum GiftTarget { selected, allOnMic, allInRoom }

/// What the gift panel asks the room to send.
class GiftSendRequest {
  const GiftSendRequest({
    required this.gift,
    required this.quantity,
    required this.target,
    required this.recipients,
    required this.recipientCount,
  });

  final Gift gift;
  final int quantity;
  final GiftTarget target;

  /// Chosen people (for [GiftTarget.selected] and [GiftTarget.allOnMic]).
  final List<GiftRecipient> recipients;

  /// How many people receive it (everyone in the room for [GiftTarget.allInRoom]).
  final int recipientCount;

  int get totalCoins => totalCost(gift.priceCoins, quantity, recipientCount);

  /// Every recipient gets [quantity] gifts.
  static int totalCost(int priceCoins, int quantity, int recipientCount) =>
      priceCoins * quantity * recipientCount;
}
