import 'package:flutter_test/flutter_test.dart';
import 'package:soul/core/networking/api_envelope.dart';

void main() {
  test('parses the SOUL API error envelope with field details', () {
    final parsed = ApiErrorEnvelope.tryParse(<String, dynamic>{
      'success': false,
      'error': {
        'code': 'VALIDATION_FAILED',
        'message': 'Request validation failed',
        'details': [
          {
            'field': 'email',
            'messages': ['email must be an email'],
          },
        ],
      },
      'requestId': 'mob-123',
      'timestamp': '2026-11-28T10:00:00.000Z',
      'path': '/api/v1/auth/register',
    });

    expect(parsed, isNotNull);
    expect(parsed!.code, 'VALIDATION_FAILED');
    expect(parsed.requestId, 'mob-123');
    expect(parsed.fieldErrors, {
      'email': ['email must be an email'],
    });
  });

  test('ignores success bodies and garbage', () {
    expect(ApiErrorEnvelope.tryParse({'success': true, 'data': 1}), isNull);
    expect(ApiErrorEnvelope.tryParse('oops'), isNull);
    expect(ApiErrorEnvelope.tryParse(null), isNull);
  });

  test('unwrapData extracts data from success envelopes only', () {
    expect(unwrapData<int>({'success': true, 'data': 7}, (d) => d! as int), 7);
    expect(() => unwrapData<int>({'success': false}, (d) => 0), throwsFormatException);
  });
}
