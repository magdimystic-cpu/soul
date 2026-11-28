import 'package:dio/dio.dart';
import 'package:flutter_riverpod/flutter_riverpod.dart';

import '../../../core/errors/error_mapper.dart';
import '../../../core/errors/failure.dart';
import '../../../core/networking/api_envelope.dart';
import '../../../core/networking/dio_client.dart';
import '../../../core/networking/token_storage.dart';
import '../domain/auth_repository.dart';

/// Real network implementation. In Phase 01 the API has no `/auth` routes yet, so
/// calls end in `NotAvailableFailure` (404) and the UI offers preview mode instead.
/// No fake success is ever returned.
class ApiAuthRepository implements AuthRepository {
  ApiAuthRepository({required this.dio, required this.tokens});

  final Dio dio;
  final TokenStorage tokens;

  @override
  Future<void> login(LoginRequest request) =>
      _authenticate('/auth/login', request.toJson());

  @override
  Future<void> register(RegisterRequest request) =>
      _authenticate('/auth/register', request.toJson());

  @override
  Future<void> requestPhoneCode(PhoneCodeRequest request) async {
    try {
      await dio.post<Object?>('/auth/phone/request-code', data: request.toJson());
    } catch (error, stack) {
      throw mapError(error, stack);
    }
  }

  /// Needs an OAuth client per platform plus the API exchange endpoint; both are set
  /// up when the live server goes online. Until then this says so instead of faking it.
  @override
  Future<void> signInWithGoogle() async =>
      throw const NotAvailableFailure('Google sign-in is enabled with the live server');

  @override
  Future<void> logout() async {
    try {
      await dio.post<Object?>('/auth/logout');
    } catch (_) {
      // Best effort: local tokens are cleared regardless.
    } finally {
      await tokens.clear();
    }
  }

  Future<void> _authenticate(String path, Map<String, dynamic> body) async {
    try {
      final response = await dio.post<Object?>(path, data: body);
      final issued = unwrapData<({String access, String refresh})>(response.data, (data) {
        final map = data! as Map<String, dynamic>;
        return (access: map['accessToken'] as String, refresh: map['refreshToken'] as String);
      });
      await tokens.saveTokens(accessToken: issued.access, refreshToken: issued.refresh);
    } catch (error, stack) {
      throw mapError(error, stack);
    }
  }
}

final authRepositoryProvider = Provider<AuthRepository>(
  (ref) => ApiAuthRepository(dio: ref.watch(dioProvider), tokens: ref.watch(tokenStorageProvider)),
);
