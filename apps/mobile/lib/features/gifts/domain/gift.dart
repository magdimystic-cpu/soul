import '../../../core/constants/app_constants.dart';

/// Gift price tiers shown as tabs in the gift sheet.
enum GiftTier { common, premium, luxury, legendary }

/// Catalog gift. Mirrors the `gifts` table (`price_coins`, localized names).
class Gift {
  const Gift({
    required this.code,
    required this.nameAr,
    required this.nameEn,
    required this.emoji,
    required this.priceCoins,
    required this.tier,
  });

  final String code;
  final String nameAr;
  final String nameEn;

  /// Placeholder visual until illustrated / animated gift assets are produced.
  final String emoji;
  final int priceCoins;
  final GiftTier tier;

  String localizedName(String languageCode) => languageCode == 'ar' ? nameAr : nameEn;

  /// Approximate price in US dollars (store price per coin, see [AppConstants.coinsPerUsd]).
  double get approxUsd => priceCoins / AppConstants.coinsPerUsd;
}

abstract interface class GiftCatalogRepository {
  bool get isDemo;
  Future<List<Gift>> fetchCatalog();
}
