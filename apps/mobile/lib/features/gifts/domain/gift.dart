import '../../../core/constants/app_constants.dart';

/// Price tiers, derived from the price (used for styling and catalog rules).
enum GiftTier { common, premium, luxury, legendary }

/// Tabs of the gift panel.
///
/// There is deliberately no "lucky" tab: gifts that pay coins back at random are a
/// form of gambling and are not allowed in SOUL (store rules, users aged 16+).
enum GiftCategory { gift, privilege, custom, relationship, props, country }

/// Catalog gift. Mirrors the `gifts` table (`price_coins`, localized names).
class Gift {
  const Gift({
    required this.code,
    required this.nameAr,
    required this.nameEn,
    required this.emoji,
    required this.priceCoins,
    this.category = GiftCategory.gift,
    this.animated = false,
    this.requiredVip = 0,
    this.durationDays,
    this.countryCode,
  });

  final String code;
  final String nameAr;
  final String nameEn;

  /// Placeholder visual until illustrated / animated gift assets are produced.
  final String emoji;
  final int priceCoins;
  final GiftCategory category;

  /// Plays a full-screen animation when sent (▶ preview badge in the panel).
  final bool animated;

  /// Minimum VIP level needed to send it (0 = everyone). Privilege tab.
  final int requiredVip;

  /// Timed items (frames, mic waves, room cards) last this many days. Props tab.
  final int? durationDays;

  /// Country gifts belong to one country (ISO 3166-1 alpha-2).
  final String? countryCode;

  String localizedName(String languageCode) => languageCode == 'ar' ? nameAr : nameEn;

  GiftTier get tier => switch (priceCoins) {
        < 199 => GiftTier.common,
        < 1999 => GiftTier.premium,
        < 10000 => GiftTier.luxury,
        _ => GiftTier.legendary,
      };

  /// Approximate price in US dollars (store price per coin, see [AppConstants.coinsPerUsd]).
  double get approxUsd => priceCoins / AppConstants.coinsPerUsd;
}

abstract interface class GiftCatalogRepository {
  bool get isDemo;
  Future<List<Gift>> fetchCatalog();
}
