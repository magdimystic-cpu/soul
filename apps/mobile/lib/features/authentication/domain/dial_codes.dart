import '../../../core/utils/display_format.dart';

/// Country calling codes offered on the phone sign-in screen.
/// Flags are Unicode regional-indicator emoji, so no image assets are needed.
class DialCode {
  const DialCode(this.isoCode, this.dialCode);

  final String isoCode;
  final String dialCode;

  /// `YE` → 🇾🇪
  String get flag => DisplayFormat.flag(isoCode);
}

abstract final class DialCodes {
  static const yemen = DialCode('YE', '+967');

  static const all = <DialCode>[
    yemen,
    DialCode('SA', '+966'),
    DialCode('AE', '+971'),
    DialCode('OM', '+968'),
    DialCode('KW', '+965'),
    DialCode('QA', '+974'),
    DialCode('BH', '+973'),
    DialCode('EG', '+20'),
    DialCode('IQ', '+964'),
    DialCode('JO', '+962'),
    DialCode('SY', '+963'),
    DialCode('LB', '+961'),
    DialCode('PS', '+970'),
    DialCode('SD', '+249'),
    DialCode('LY', '+218'),
    DialCode('TN', '+216'),
    DialCode('DZ', '+213'),
    DialCode('MA', '+212'),
    DialCode('TR', '+90'),
    DialCode('GB', '+44'),
    DialCode('DE', '+49'),
    DialCode('US', '+1'),
  ];
}
