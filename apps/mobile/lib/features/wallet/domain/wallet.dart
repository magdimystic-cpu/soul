/// The user's coin balance. Coins are bought with real money (payments phase)
/// and spent on gifts and store items.
class WalletSummary {
  const WalletSummary({required this.balanceCoins});

  final int balanceCoins;
}

/// A top-up package sold through Google Play / App Store billing.
class CoinPackage {
  const CoinPackage({required this.id, required this.coins, required this.priceUsd, this.bonusCoins = 0});

  final String id;
  final int coins;
  final double priceUsd;
  final int bonusCoins;
}

abstract interface class WalletRepository {
  bool get isDemo;
  Future<WalletSummary> fetchSummary();
  Future<List<CoinPackage>> fetchPackages();
}
