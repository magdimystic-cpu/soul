/// Dart mirror of the API response envelope defined in packages/shared-types/src/api.ts:
///   success → `{ "success": true, "data": … }`
///   error   → `{ "success": false, "error": { code, message, details? }, requestId, … }`
class ApiErrorEnvelope {
  const ApiErrorEnvelope({
    required this.code,
    required this.message,
    this.requestId,
    this.fieldErrors = const {},
  });

  final String code;
  final String message;
  final String? requestId;
  final Map<String, List<String>> fieldErrors;

  static ApiErrorEnvelope? tryParse(Object? body) {
    if (body is! Map<String, dynamic> || body['success'] != false) return null;
    final error = body['error'];
    if (error is! Map<String, dynamic>) return null;

    final fields = <String, List<String>>{};
    final details = error['details'];
    if (details is List<dynamic>) {
      for (final item in details) {
        if (item is Map<String, dynamic> && item['field'] is String && item['messages'] is List<dynamic>) {
          fields[item['field'] as String] =
              (item['messages'] as List<dynamic>).whereType<String>().toList(growable: false);
        }
      }
    }

    return ApiErrorEnvelope(
      code: error['code'] as String? ?? 'INTERNAL_ERROR',
      message: error['message'] as String? ?? 'Unknown error',
      requestId: body['requestId'] as String?,
      fieldErrors: fields,
    );
  }
}

/// Extracts `data` from a success envelope, or throws [FormatException].
T unwrapData<T>(Object? body, T Function(Object? data) parse) {
  if (body is Map<String, dynamic> && body['success'] == true) {
    return parse(body['data']);
  }
  throw const FormatException('Response is not a SOUL success envelope');
}
