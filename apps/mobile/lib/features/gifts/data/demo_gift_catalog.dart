import '../domain/gift.dart';

/// DEMO DATA — UI preview only. Prices are placeholders, no purchases are possible.
class DemoGiftCatalogRepository implements GiftCatalogRepository {
  const DemoGiftCatalogRepository();

  static const List<Gift> _gifts = [
    Gift(code: 'rose', nameAr: 'وردة', nameEn: 'Rose', emoji: '🌹', priceCoins: 1),
    Gift(code: 'coffee', nameAr: 'قهوة', nameEn: 'Coffee', emoji: '☕', priceCoins: 5),
    Gift(code: 'moon', nameAr: 'قمر', nameEn: 'Moon', emoji: '🌙', priceCoins: 20),
    Gift(code: 'star', nameAr: 'نجمة', nameEn: 'Star', emoji: '⭐', priceCoins: 50),
    Gift(code: 'crown', nameAr: 'تاج', nameEn: 'Crown', emoji: '👑', priceCoins: 200),
    Gift(code: 'galaxy', nameAr: 'مجرّة', nameEn: 'Galaxy', emoji: '🌌', priceCoins: 1000),
  ];

  @override
  bool get isDemo => true;

  @override
  Future<List<Gift>> fetchCatalog() async => _gifts;
}
