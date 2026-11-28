import '../utils/display_format.dart';

/// A country SOUL users can pick (phone sign-in, profile flag, country gifts).
class Country {
  const Country(this.isoCode, this.dialCode, this.nameAr, this.nameEn);

  /// ISO 3166-1 alpha-2, e.g. `YE`.
  final String isoCode;

  /// International calling code, e.g. `+967`.
  final String dialCode;
  final String nameAr;
  final String nameEn;

  String get flag => DisplayFormat.flag(isoCode);

  String localizedName(String languageCode) => languageCode == 'ar' ? nameAr : nameEn;
}

/// Arab countries first (SOUL's home region), then the rest of the world.
abstract final class Countries {
  static const all = <Country>[
    Country('YE', '+967', 'اليمن', 'Yemen'),
    Country('SA', '+966', 'السعودية', 'Saudi Arabia'),
    Country('AE', '+971', 'الإمارات', 'UAE'),
    Country('OM', '+968', 'عُمان', 'Oman'),
    Country('KW', '+965', 'الكويت', 'Kuwait'),
    Country('QA', '+974', 'قطر', 'Qatar'),
    Country('BH', '+973', 'البحرين', 'Bahrain'),
    Country('EG', '+20', 'مصر', 'Egypt'),
    Country('IQ', '+964', 'العراق', 'Iraq'),
    Country('JO', '+962', 'الأردن', 'Jordan'),
    Country('SY', '+963', 'سوريا', 'Syria'),
    Country('LB', '+961', 'لبنان', 'Lebanon'),
    Country('PS', '+970', 'فلسطين', 'Palestine'),
    Country('SD', '+249', 'السودان', 'Sudan'),
    Country('LY', '+218', 'ليبيا', 'Libya'),
    Country('TN', '+216', 'تونس', 'Tunisia'),
    Country('DZ', '+213', 'الجزائر', 'Algeria'),
    Country('MA', '+212', 'المغرب', 'Morocco'),
    Country('MR', '+222', 'موريتانيا', 'Mauritania'),
    Country('SO', '+252', 'الصومال', 'Somalia'),
    Country('DJ', '+253', 'جيبوتي', 'Djibouti'),
    Country('KM', '+269', 'جزر القمر', 'Comoros'),
    Country('TR', '+90', 'تركيا', 'Turkey'),
    Country('IR', '+98', 'إيران', 'Iran'),
    Country('PK', '+92', 'باكستان', 'Pakistan'),
    Country('IN', '+91', 'الهند', 'India'),
    Country('BD', '+880', 'بنغلاديش', 'Bangladesh'),
    Country('ID', '+62', 'إندونيسيا', 'Indonesia'),
    Country('MY', '+60', 'ماليزيا', 'Malaysia'),
    Country('PH', '+63', 'الفلبين', 'Philippines'),
    Country('CN', '+86', 'الصين', 'China'),
    Country('JP', '+81', 'اليابان', 'Japan'),
    Country('KR', '+82', 'كوريا الجنوبية', 'South Korea'),
    Country('RU', '+7', 'روسيا', 'Russia'),
    Country('GB', '+44', 'بريطانيا', 'United Kingdom'),
    Country('DE', '+49', 'ألمانيا', 'Germany'),
    Country('FR', '+33', 'فرنسا', 'France'),
    Country('IT', '+39', 'إيطاليا', 'Italy'),
    Country('ES', '+34', 'إسبانيا', 'Spain'),
    Country('NL', '+31', 'هولندا', 'Netherlands'),
    Country('BE', '+32', 'بلجيكا', 'Belgium'),
    Country('SE', '+46', 'السويد', 'Sweden'),
    Country('NO', '+47', 'النرويج', 'Norway'),
    Country('US', '+1', 'أمريكا', 'United States'),
    Country('CA', '+1', 'كندا', 'Canada'),
    Country('MX', '+52', 'المكسيك', 'Mexico'),
    Country('BR', '+55', 'البرازيل', 'Brazil'),
    Country('AU', '+61', 'أستراليا', 'Australia'),
    Country('NG', '+234', 'نيجيريا', 'Nigeria'),
    Country('ET', '+251', 'إثيوبيا', 'Ethiopia'),
    Country('KE', '+254', 'كينيا', 'Kenya'),
    Country('ZA', '+27', 'جنوب أفريقيا', 'South Africa'),
  ];

  static const Country yemen = Country('YE', '+967', 'اليمن', 'Yemen');

  static Country? byIso(String? isoCode) {
    for (final country in all) {
      if (country.isoCode == isoCode?.toUpperCase()) return country;
    }
    return null;
  }
}
