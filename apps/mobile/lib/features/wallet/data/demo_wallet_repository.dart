import '../domain/wallet.dart';

/// DEMO DATA — UI preview only. No balance is real and nothing can be purchased.
class DemoWalletRepository implements WalletRepository {
  const DemoWalletRepository();

  @override
  bool get isDemo => true;

  @override
  Future<WalletSummary> fetchSummary() async {
    await Future<void>.delayed(const Duration(milliseconds: 200));
    return const WalletSummary(balanceCoins: 2450);
  }

  @override
  Future<List<CoinPackage>> fetchPackages() async => const [
        CoinPackage(id: 'coins_100', coins: 100, priceUsd: 0.99),
        CoinPackage(id: 'coins_500', coins: 500, priceUsd: 4.99, bonusCoins: 25),
        CoinPackage(id: 'coins_1000', coins: 1000, priceUsd: 9.99, bonusCoins: 80),
        CoinPackage(id: 'coins_5000', coins: 5000, priceUsd: 49.99, bonusCoins: 500),
        CoinPackage(id: 'coins_10000', coins: 10000, priceUsd: 99.99, bonusCoins: 1200),
        CoinPackage(id: 'coins_50000', coins: 50000, priceUsd: 499.99, bonusCoins: 7500),
      ];
}
