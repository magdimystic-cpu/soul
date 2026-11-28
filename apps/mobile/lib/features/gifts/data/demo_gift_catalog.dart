import '../../../core/constants/countries.dart';
import '../domain/gift.dart';

/// DEMO DATA — UI preview only. Prices are placeholders (100 coins ≈ 1 USD);
/// sending only spends the labelled demo balance, no real purchase happens.
class DemoGiftCatalogRepository implements GiftCatalogRepository {
  const DemoGiftCatalogRepository();

  static const List<Gift> _curated = [
    Gift(code: 'rose', nameAr: 'وردة', nameEn: 'Rose', emoji: '🌹', priceCoins: 1),
    Gift(code: 'chocolate', nameAr: 'شوكولاتة', nameEn: 'Chocolate', emoji: '🍫', priceCoins: 10),
    Gift(code: 'lollipop', nameAr: 'مصاصة', nameEn: 'Lollipop', emoji: '🍭', priceCoins: 9),
    Gift(code: 'ice_cream', nameAr: 'آيس كريم', nameEn: 'Ice cream', emoji: '🍦', priceCoins: 15),
    Gift(code: 'milk_tea', nameAr: 'شاي بالحليب', nameEn: 'Milk tea', emoji: '🧋', priceCoins: 19),
    Gift(code: 'coffee', nameAr: 'قهوة عربية', nameEn: 'Arabic coffee', emoji: '☕', priceCoins: 25),
    Gift(code: 'moon', nameAr: 'قمر', nameEn: 'Moon', emoji: '🌙', priceCoins: 29),
    Gift(code: 'pudding', nameAr: 'كريم كراميل', nameEn: 'Caramel pudding', emoji: '🍮', priceCoins: 29),
    Gift(code: 'balloon', nameAr: 'بالون', nameEn: 'Balloon', emoji: '🎈', priceCoins: 39),
    Gift(code: 'star', nameAr: 'نجمة', nameEn: 'Star', emoji: '⭐', priceCoins: 50),
    Gift(code: 'teddy', nameAr: 'دبدوب', nameEn: 'Teddy bear', emoji: '🧸', priceCoins: 59),
    Gift(code: 'perfume', nameAr: 'عطر', nameEn: 'Perfume', emoji: '🧴', priceCoins: 99),
    Gift(code: 'shooting_star', nameAr: 'نجمة الأمنيات', nameEn: 'Wishing star', emoji: '🌠', priceCoins: 99),
    Gift(code: 'sunflower', nameAr: 'دوار الشمس', nameEn: 'Sunflower', emoji: '🌻', priceCoins: 129),
    Gift(code: 'falcon', nameAr: 'صقر', nameEn: 'Falcon', emoji: '🦅', priceCoins: 199),
    Gift(code: 'guitar', nameAr: 'جيتار', nameEn: 'Guitar', emoji: '🎸', priceCoins: 249),
    Gift(code: 'diamond_ring', nameAr: 'خاتم ألماس', nameEn: 'Diamond ring', emoji: '💍', priceCoins: 299),
    Gift(code: 'golden_mic', nameAr: 'مايك ذهبي', nameEn: 'Golden mic', emoji: '🎤', priceCoins: 399),
    Gift(code: 'crown', nameAr: 'تاج', nameEn: 'Crown', emoji: '👑', priceCoins: 500),
    Gift(code: 'crystal_ball', nameAr: 'كرة الكريستال', nameEn: 'Crystal ball', emoji: '🔮', priceCoins: 599),
    Gift(code: 'oud', nameAr: 'عود', nameEn: 'Oud', emoji: '🪕', priceCoins: 699),
    Gift(code: 'fireworks', nameAr: 'ألعاب نارية', nameEn: 'Fireworks', emoji: '🎆', priceCoins: 799),
    Gift(code: 'cake', nameAr: 'كيكة الاحتفال', nameEn: 'Celebration cake', emoji: '🎂', priceCoins: 999, animated: true),
    Gift(code: 'unicorn', nameAr: 'حصان وحيد القرن', nameEn: 'Unicorn', emoji: '🦄', priceCoins: 1299, animated: true),
    Gift(code: 'rocket', nameAr: 'صاروخ الفضاء', nameEn: 'Space rocket', emoji: '🚀', priceCoins: 1599, animated: true),
    Gift(code: 'sports_car', nameAr: 'سيارة رياضية', nameEn: 'Sports car', emoji: '🏎️', priceCoins: 1999, animated: true),
    Gift(code: 'wings', nameAr: 'أجنحة الملاك', nameEn: 'Angel wings', emoji: '🪽', priceCoins: 2500, animated: true),
    Gift(code: 'yacht', nameAr: 'يخت', nameEn: 'Yacht', emoji: '🛥️', priceCoins: 2999, animated: true),
    Gift(code: 'carousel', nameAr: 'دوامة الخيل', nameEn: 'Carousel', emoji: '🎠', priceCoins: 3999, animated: true),
    Gift(code: 'jet', nameAr: 'طائرة خاصة', nameEn: 'Private jet', emoji: '🛩️', priceCoins: 4999, animated: true),
    Gift(code: 'diamond', nameAr: 'ماسة زرقاء', nameEn: 'Blue diamond', emoji: '💎', priceCoins: 5999, animated: true),
    Gift(code: 'pagoda', nameAr: 'قصر الشرق', nameEn: 'Palace of the East', emoji: '🏯', priceCoins: 6999, animated: true),
    Gift(code: 'castle', nameAr: 'قصر', nameEn: 'Palace', emoji: '🏰', priceCoins: 7999, animated: true),
    Gift(code: 'lion_king', nameAr: 'ملك الأسود', nameEn: 'Lion king', emoji: '🦁', priceCoins: 10000, animated: true),
    Gift(code: 'dragon', nameAr: 'تنين أسطوري', nameEn: 'Legendary dragon', emoji: '🐉', priceCoins: 19999, animated: true),
    Gift(code: 'galaxy', nameAr: 'مجرّة', nameEn: 'Galaxy', emoji: '🌌', priceCoins: 29999, animated: true),
    Gift(code: 'phoenix', nameAr: 'عنقاء النار', nameEn: 'Fire phoenix', emoji: '🔥', priceCoins: 35000, animated: true),
    Gift(code: 'golden_dragon', nameAr: 'تنين ذهبي', nameEn: 'Golden dragon', emoji: '🐲', priceCoins: 40000, animated: true),
    Gift(code: 'soul_planet', nameAr: 'كوكب SOUL', nameEn: 'Planet SOUL', emoji: '🪐', priceCoins: 50000, animated: true),
    Gift(code: 'trophy', nameAr: 'كأس الأساطير', nameEn: 'Legends\' cup', emoji: '🏆', priceCoins: 99999, animated: true),
    Gift(code: 'ufo', nameAr: 'سفينة النجوم', nameEn: 'Star ship', emoji: '🛸', priceCoins: 120000, animated: true),
    Gift(code: 'dream_city', nameAr: 'مدينة الأحلام', nameEn: 'City of dreams', emoji: '🌆', priceCoins: 199999, animated: true),
    Gift(code: 'vip_horse', nameAr: 'حصان النبلاء', nameEn: 'Noble horse', emoji: '🐎', priceCoins: 3000, category: GiftCategory.privilege, animated: true, requiredVip: 1),
    Gift(code: 'vip_sword', nameAr: 'سيف الشرف', nameEn: 'Sword of honour', emoji: '⚔️', priceCoins: 5000, category: GiftCategory.privilege, animated: true, requiredVip: 2),
    Gift(code: 'vip_shield', nameAr: 'درع الفرسان', nameEn: 'Knights\' shield', emoji: '🛡️', priceCoins: 9999, category: GiftCategory.privilege, animated: true, requiredVip: 3),
    Gift(code: 'vip_fortress', nameAr: 'قلعة النبلاء', nameEn: 'Nobles\' fortress', emoji: '🏰', priceCoins: 49999, category: GiftCategory.privilege, animated: true, requiredVip: 4),
    Gift(code: 'vip_storm', nameAr: 'عاصفة البرق', nameEn: 'Thunder storm', emoji: '⚡', priceCoins: 79999, category: GiftCategory.privilege, animated: true, requiredVip: 6),
    Gift(code: 'vip_tiger', nameAr: 'نمر الذهب', nameEn: 'Golden tiger', emoji: '🐅', priceCoins: 99999, category: GiftCategory.privilege, animated: true, requiredVip: 7),
    Gift(code: 'vip_eagle', nameAr: 'نسر الإمبراطور', nameEn: 'Emperor eagle', emoji: '🦅', priceCoins: 199999, category: GiftCategory.privilege, animated: true, requiredVip: 8),
    Gift(code: 'vip_crown', nameAr: 'تاج الإمبراطور', nameEn: 'Emperor\'s crown', emoji: '👑', priceCoins: 300000, category: GiftCategory.privilege, animated: true, requiredVip: 10),
    Gift(code: 'love_you', nameAr: 'أحبك', nameEn: 'Love you', emoji: '💗', priceCoins: 1, category: GiftCategory.relationship),
    Gift(code: 'love_letter', nameAr: 'رسالة حب', nameEn: 'Love letter', emoji: '💌', priceCoins: 20, category: GiftCategory.relationship),
    Gift(code: 'heart_balloon', nameAr: 'بالون القلب', nameEn: 'Heart balloon', emoji: '🎈', priceCoins: 59, category: GiftCategory.relationship),
    Gift(code: 'bouquet', nameAr: 'باقة ورد', nameEn: 'Bouquet', emoji: '💐', priceCoins: 99, category: GiftCategory.relationship),
    Gift(code: 'glowing_heart', nameAr: 'قلب مضيء', nameEn: 'Glowing heart', emoji: '💖', priceCoins: 199, category: GiftCategory.relationship),
    Gift(code: 'love_bear', nameAr: 'دبدوب الحب', nameEn: 'Love bear', emoji: '🧸', priceCoins: 299, category: GiftCategory.relationship),
    Gift(code: 'cupid', nameAr: 'سهم الحب', nameEn: 'Cupid\'s arrow', emoji: '💘', priceCoins: 399, category: GiftCategory.relationship),
    Gift(code: 'candle_dinner', nameAr: 'عشاء على الشموع', nameEn: 'Candlelight dinner', emoji: '🕯️', priceCoins: 599, category: GiftCategory.relationship, animated: true),
    Gift(code: 'love_box', nameAr: 'صندوق الهدايا', nameEn: 'Love gift box', emoji: '🎁', priceCoins: 999, category: GiftCategory.relationship, animated: true),
    Gift(code: 'friendship', nameAr: 'عهد الصداقة', nameEn: 'Friendship pact', emoji: '🤝', priceCoins: 1500, category: GiftCategory.relationship, animated: true),
    Gift(code: 'dream_dress', nameAr: 'فستان الحلم', nameEn: 'Dream dress', emoji: '👗', priceCoins: 2000, category: GiftCategory.relationship, animated: true),
    Gift(code: 'engagement', nameAr: 'خاتم الخطوبة', nameEn: 'Engagement ring', emoji: '💍', priceCoins: 2999, category: GiftCategory.relationship, animated: true),
    Gift(code: 'love_cottage', nameAr: 'كوخ العشاق', nameEn: 'Lovers\' cottage', emoji: '🏡', priceCoins: 5200, category: GiftCategory.relationship, animated: true),
    Gift(code: 'wedding', nameAr: 'ليلة العمر', nameEn: 'Wedding night', emoji: '💒', priceCoins: 30000, category: GiftCategory.relationship, animated: true),
    Gift(code: 'wedding_car', nameAr: 'موكب الزفاف', nameEn: 'Wedding procession', emoji: '🚘', priceCoins: 80000, category: GiftCategory.relationship, animated: true),
    Gift(code: 'chat_bubble_gold', nameAr: 'فقاعة شات ذهبية', nameEn: 'Golden chat bubble', emoji: '💬', priceCoins: 1999, category: GiftCategory.props, durationDays: 7),
    Gift(code: 'frame_moon', nameAr: 'إطار القمر', nameEn: 'Moon frame', emoji: '🌙', priceCoins: 2999, category: GiftCategory.props, durationDays: 7),
    Gift(code: 'room_heat', nameAr: 'شعبية الغرفة', nameEn: 'Room heat', emoji: '🔥', priceCoins: 2999, category: GiftCategory.props, durationDays: 1),
    Gift(code: 'mic_wave_gold', nameAr: 'موجة المايك الذهبية', nameEn: 'Golden mic wave', emoji: '🎙️', priceCoins: 3500, category: GiftCategory.props, durationDays: 7),
    Gift(code: 'frame_rose', nameAr: 'إطار الورد', nameEn: 'Rose frame', emoji: '🌹', priceCoins: 3999, category: GiftCategory.props, durationDays: 7),
    Gift(code: 'mic_wave_pink', nameAr: 'موجة المايك الوردية', nameEn: 'Pink mic wave', emoji: '🌸', priceCoins: 5000, category: GiftCategory.props, durationDays: 7),
    Gift(code: 'entry_royal', nameAr: 'دخول ملكي', nameEn: 'Royal entrance', emoji: '🚘', priceCoins: 8000, category: GiftCategory.props, durationDays: 7),
    Gift(code: 'frame_wings', nameAr: 'إطار الأجنحة', nameEn: 'Wings frame', emoji: '🪽', priceCoins: 10000, category: GiftCategory.props, durationDays: 7),
    Gift(code: 'mic_card_20', nameAr: 'بطاقة 20 مايك', nameEn: '20-mic card', emoji: '🎟️', priceCoins: 29999, category: GiftCategory.props, durationDays: 1),
    Gift(code: 'sanaani_house', nameAr: 'بيت صنعاني', nameEn: 'Sana\'ani house', emoji: '🏘️', priceCoins: 1999, category: GiftCategory.country, animated: true, countryCode: 'YE'),
    Gift(code: 'oasis_palm', nameAr: 'نخلة الواحة', nameEn: 'Oasis palm', emoji: '🌴', priceCoins: 2000, category: GiftCategory.country, animated: true, countryCode: 'SA'),
    Gift(code: 'gulf_dhow', nameAr: 'سفينة الخليج', nameEn: 'Gulf dhow', emoji: '⛵', priceCoins: 2000, category: GiftCategory.country, animated: true, countryCode: 'KW'),
    Gift(code: 'cedar', nameAr: 'أرزة لبنان', nameEn: 'Lebanese cedar', emoji: '🌲', priceCoins: 2000, category: GiftCategory.country, animated: true, countryCode: 'LB'),
    Gift(code: 'olive', nameAr: 'زيتونة فلسطين', nameEn: 'Palestinian olive tree', emoji: '🫒', priceCoins: 2000, category: GiftCategory.country, animated: true, countryCode: 'PS'),
    Gift(code: 'nile', nameAr: 'نهر النيل', nameEn: 'The Nile', emoji: '🏞️', priceCoins: 5000, category: GiftCategory.country, animated: true, countryCode: 'EG'),
  ];

  /// One flag gift per supported country.
  static final List<Gift> _flags = [
    for (final country in Countries.all)
      Gift(
        code: 'flag_${country.isoCode.toLowerCase()}',
        nameAr: 'علم ${country.nameAr}',
        nameEn: '${country.nameEn} flag',
        emoji: country.flag,
        priceCoins: 99,
        category: GiftCategory.country,
        countryCode: country.isoCode,
      ),
  ];

  static final List<Gift> _all = [..._curated, ..._flags];

  @override
  bool get isDemo => true;

  @override
  Future<List<Gift>> fetchCatalog() async => _all;
}
