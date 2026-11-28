import 'package:dio/dio.dart';
import 'package:flutter/foundation.dart';

import '../localization/generated/app_localizations.dart';
import '../networking/api_envelope.dart';
import 'failure.dart';

/// Converts any thrown object into a [Failure]. Single place for error policy.
Failure mapError(Object error, [StackTrace? stackTrace]) {
  if (error is Failure) return error;

  if (error is DioException) {
    switch (error.type) {
      case DioExceptionType.connectionTimeout:
      case DioExceptionType.sendTimeout:
      case DioExceptionType.receiveTimeout:
      case DioExceptionType.transformTimeout:
      case DioExceptionType.connectionError:
        return const NetworkFailure();
      case DioExceptionType.badResponse:
        final status = error.response?.statusCode;
        final apiError = ApiErrorEnvelope.tryParse(error.response?.data);
        if (status == 401) return const UnauthorizedFailure();
        if (status == 404) return const NotAvailableFailure();
        return ServerFailure(
          apiError?.message ?? 'Server error',
          code: apiError?.code,
          statusCode: status,
          fieldErrors: apiError?.fieldErrors ?? const {},
        );
      case DioExceptionType.cancel:
        return const UnexpectedFailure('Request cancelled');
      case DioExceptionType.badCertificate:
      case DioExceptionType.unknown:
        return const NetworkFailure();
    }
  }

  if (kDebugMode) {
    debugPrint('Unexpected error: $error\n$stackTrace');
  }
  return UnexpectedFailure(error.toString());
}

/// User-facing, localized message for a failure.
String failureMessage(Failure failure, AppLocalizations l10n) => switch (failure) {
      NetworkFailure() => l10n.errorNetwork,
      UnauthorizedFailure() => l10n.errorUnauthorized,
      NotAvailableFailure() => l10n.errorNotAvailable,
      ServerFailure() => l10n.errorServer,
      StorageFailure() || UnexpectedFailure() => l10n.errorGeneric,
    };
