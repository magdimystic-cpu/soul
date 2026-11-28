import '../domain/gift.dart';

/// DEMO DATA — UI preview only. Prices are placeholders (100 coins ≈ 1 USD),
/// no purchases are possible yet.
class DemoGiftCatalogRepository implements GiftCatalogRepository {
  const DemoGiftCatalogRepository();

  static const List<Gift> _gifts = [
    // Classic — small, everyday gifts.
    Gift(code: 'rose', nameAr: 'وردة', nameEn: 'Rose', emoji: '🌹', priceCoins: 1, tier: GiftTier.common),
    Gift(code: 'coffee', nameAr: 'قهوة', nameEn: 'Coffee', emoji: '☕', priceCoins: 5, tier: GiftTier.common),
    Gift(code: 'heart', nameAr: 'قلب', nameEn: 'Heart', emoji: '💜', priceCoins: 10, tier: GiftTier.common),
    Gift(code: 'moon', nameAr: 'قمر', nameEn: 'Moon', emoji: '🌙', priceCoins: 20, tier: GiftTier.common),
    Gift(code: 'star', nameAr: 'نجمة', nameEn: 'Star', emoji: '⭐', priceCoins: 50, tier: GiftTier.common),
    Gift(code: 'perfume', nameAr: 'عطر', nameEn: 'Perfume', emoji: '🧴', priceCoins: 99, tier: GiftTier.common),
    // Premium.
    Gift(code: 'falcon', nameAr: 'صقر', nameEn: 'Falcon', emoji: '🦅', priceCoins: 199, tier: GiftTier.premium),
    Gift(code: 'diamond_ring', nameAr: 'خاتم ألماس', nameEn: 'Diamond ring', emoji: '💍', priceCoins: 299, tier: GiftTier.premium),
    Gift(code: 'crown', nameAr: 'تاج', nameEn: 'Crown', emoji: '👑', priceCoins: 500, tier: GiftTier.premium),
    Gift(code: 'fireworks', nameAr: 'ألعاب نارية', nameEn: 'Fireworks', emoji: '🎆', priceCoins: 799, tier: GiftTier.premium),
    // Luxury.
    Gift(code: 'sports_car', nameAr: 'سيارة رياضية', nameEn: 'Sports car', emoji: '🏎️', priceCoins: 1999, tier: GiftTier.luxury),
    Gift(code: 'yacht', nameAr: 'يخت', nameEn: 'Yacht', emoji: '🛥️', priceCoins: 2999, tier: GiftTier.luxury),
    Gift(code: 'jet', nameAr: 'طائرة خاصة', nameEn: 'Private jet', emoji: '🛩️', priceCoins: 4999, tier: GiftTier.luxury),
    Gift(code: 'castle', nameAr: 'قصر', nameEn: 'Palace', emoji: '🏰', priceCoins: 7999, tier: GiftTier.luxury),
    // Legendary — full-screen animated gifts (≈ 100 USD and above).
    Gift(code: 'lion_king', nameAr: 'ملك الأسود', nameEn: 'Lion king', emoji: '🦁', priceCoins: 10000, tier: GiftTier.legendary),
    Gift(code: 'dragon', nameAr: 'تنين أسطوري', nameEn: 'Legendary dragon', emoji: '🐉', priceCoins: 19999, tier: GiftTier.legendary),
    Gift(code: 'galaxy', nameAr: 'مجرّة', nameEn: 'Galaxy', emoji: '🌌', priceCoins: 29999, tier: GiftTier.legendary),
    Gift(code: 'soul_planet', nameAr: 'كوكب SOUL', nameEn: 'Planet SOUL', emoji: '🪐', priceCoins: 50000, tier: GiftTier.legendary),
  ];

  @override
  bool get isDemo => true;

  @override
  Future<List<Gift>> fetchCatalog() async => _gifts;
}
