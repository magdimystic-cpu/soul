/// Typed failures surfaced to the UI. Every layer converts low-level errors
/// (Dio, platform, parsing) into one of these, so screens never see raw exceptions.
sealed class Failure implements Exception {
  const Failure(this.message, {this.code});

  /// Developer-facing description. User-facing text comes from localization by type.
  final String message;

  /// Stable API error code (see `ApiErrorCode` in packages/shared-types), when known.
  final String? code;

  @override
  String toString() => '$runtimeType(code: $code, message: $message)';
}

/// No connectivity, DNS failure, or timeout.
final class NetworkFailure extends Failure {
  const NetworkFailure([super.message = 'Network unavailable']);
}

/// The server answered with an error envelope.
final class ServerFailure extends Failure {
  const ServerFailure(super.message, {super.code, this.statusCode, this.fieldErrors = const {}});

  final int? statusCode;
  final Map<String, List<String>> fieldErrors;
}

/// 401 — session missing or expired.
final class UnauthorizedFailure extends Failure {
  const UnauthorizedFailure([super.message = 'Unauthorized']) : super(code: 'UNAUTHORIZED');
}

/// The endpoint is not available yet (e.g. a later project phase) or returned 404.
final class NotAvailableFailure extends Failure {
  const NotAvailableFailure([super.message = 'Not available yet']) : super(code: 'NOT_FOUND');
}

/// Local storage / platform channel errors.
final class StorageFailure extends Failure {
  const StorageFailure(super.message);
}

/// Anything unexpected. Logged, then shown as a generic error.
final class UnexpectedFailure extends Failure {
  const UnexpectedFailure(super.message);
}
