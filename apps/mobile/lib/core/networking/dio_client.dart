import 'dart:math';

import 'package:dio/dio.dart';
import 'package:flutter/foundation.dart';
import 'package:flutter_riverpod/flutter_riverpod.dart';

import '../config/app_config.dart';
import '../localization/locale_controller.dart';
import 'token_storage.dart';

/// Shared HTTP client for the SOUL API (`/api/v1`).
final dioProvider = Provider<Dio>((ref) {
  final dio = Dio(
    BaseOptions(
      baseUrl: '${AppConfig.apiBaseUrl}${AppConfig.apiPrefix}',
      connectTimeout: AppConfig.connectTimeout,
      receiveTimeout: AppConfig.receiveTimeout,
      responseType: ResponseType.json,
      headers: const {'Accept': 'application/json'},
    ),
  );

  dio.interceptors.add(
    SoulRequestInterceptor(
      tokenStorage: ref.watch(tokenStorageProvider),
      languageCode: () => ref.read(localeControllerProvider).languageCode,
    ),
  );

  if (kDebugMode) {
    dio.interceptors.add(
      LogInterceptor(
        requestHeader: false, // never log Authorization headers
        responseHeader: false,
        requestBody: false, // never log credentials
        responseBody: false,
        logPrint: (line) => debugPrint('[api] $line'),
      ),
    );
  }

  ref.onDispose(dio.close);
  return dio;
});

/// Adds auth, language and a correlation id (echoed by the API as `X-Request-Id`).
class SoulRequestInterceptor extends Interceptor {
  SoulRequestInterceptor({required this.tokenStorage, required this.languageCode});

  final TokenStorage tokenStorage;
  final String Function() languageCode;
  final Random _random = Random.secure();

  @override
  Future<void> onRequest(RequestOptions options, RequestInterceptorHandler handler) async {
    options.headers['Accept-Language'] = languageCode();
    options.headers['X-Request-Id'] = _requestId();
    try {
      final token = await tokenStorage.readAccessToken();
      if (token != null && token.isNotEmpty) {
        options.headers['Authorization'] = 'Bearer $token';
      }
    } catch (_) {
      // Storage unavailable → send the request unauthenticated; the API decides.
    }
    handler.next(options);
  }

  String _requestId() {
    const chars = 'abcdefghijklmnopqrstuvwxyz0123456789';
    final suffix = List.generate(16, (_) => chars[_random.nextInt(chars.length)]).join();
    return 'mob-$suffix';
  }
}
