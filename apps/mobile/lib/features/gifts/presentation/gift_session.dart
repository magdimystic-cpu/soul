import 'package:flutter_riverpod/flutter_riverpod.dart';

/// DEMO — what the user has spent on gifts in this app session.
/// The real balance and levels come from the server in the live phase.
class GiftSession {
  const GiftSession({this.spentCoins = 0, this.wealthPoints = 800, this.vipLevel = 3});

  final int spentCoins;

  /// Lifetime coins spent on gifts (drives the wealth level).
  final int wealthPoints;
  final int vipLevel;
}

class GiftSessionController extends Notifier<GiftSession> {
  @override
  GiftSession build() => const GiftSession();

  void spend(int coins) => state = GiftSession(
        spentCoins: state.spentCoins + coins,
        wealthPoints: state.wealthPoints + coins,
        vipLevel: state.vipLevel,
      );
}

final giftSessionProvider = NotifierProvider<GiftSessionController, GiftSession>(GiftSessionController.new);
