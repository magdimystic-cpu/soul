/// Catalog gift. Mirrors the `gifts` table (`price_coins`, localized names).
class Gift {
  const Gift({
    required this.code,
    required this.nameAr,
    required this.nameEn,
    required this.emoji,
    required this.priceCoins,
  });

  final String code;
  final String nameAr;
  final String nameEn;

  /// Placeholder visual until illustrated gift assets are produced.
  final String emoji;
  final int priceCoins;

  String localizedName(String languageCode) => languageCode == 'ar' ? nameAr : nameEn;
}

abstract interface class GiftCatalogRepository {
  bool get isDemo;
  Future<List<Gift>> fetchCatalog();
}
