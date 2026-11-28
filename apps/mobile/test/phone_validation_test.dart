import 'package:flutter_test/flutter_test.dart';
import 'package:soul/features/authentication/domain/auth_validators.dart';
import 'package:soul/features/authentication/domain/dial_codes.dart';

void main() {
  group('AuthValidators.phone', () {
    test('accepts typical national numbers', () {
      expect(AuthValidators.phone('771 234 567'), isNull);
      expect(AuthValidators.phone('0771-234-567'), isNull);
      expect(AuthValidators.phone('٧٧١٢٣٤٥٦٧'), isNull);
    });

    test('rejects empty, short, long and non-numeric input', () {
      expect(AuthValidators.phone(''), AuthFieldError.required);
      expect(AuthValidators.phone('12345'), AuthFieldError.invalidPhone);
      expect(AuthValidators.phone('123456789012345'), AuthFieldError.invalidPhone);
      expect(AuthValidators.phone('77abc4567'), AuthFieldError.invalidPhone);
    });
  });

  test('E.164 drops the trunk zero and converts Arabic-Indic digits', () {
    expect(PhoneNumbers.e164('+967', '0771 234 567'), '+967771234567');
    expect(PhoneNumbers.e164('+966', '٥٥١٢٣٤٥٦٧'), '+966551234567');
  });

  test('dial code flags are regional-indicator emoji', () {
    expect(DialCodes.yemen.flag, '🇾🇪');
    expect(DialCodes.all.map((c) => c.isoCode).toSet().length, DialCodes.all.length);
    expect(DialCodes.all.length, greaterThanOrEqualTo(50));
  });
}
