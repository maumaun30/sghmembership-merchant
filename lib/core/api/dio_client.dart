import 'package:dio/dio.dart';

import '../config/app_config.dart';
import '../storage/secure_storage.dart';
import 'api_exception.dart';

/// Configured Dio instance with:
///  - base URL pointing at /api/v1
///  - bearer token injection from secure storage
///  - JSON Accept header
///  - centralized error normalization to [ApiException]
///  - a 401 hook so the app can route back to sign-in
class DioClient {
  DioClient._(this._dio);

  final Dio _dio;
  Dio get raw => _dio;

  /// Invoked when any request returns 401. Wired up in main() to reset auth.
  static void Function()? onUnauthorized;

  factory DioClient.create() {
    final dio = Dio(
      BaseOptions(
        baseUrl: AppConfig.apiV1,
        connectTimeout: const Duration(seconds: 15),
        receiveTimeout: const Duration(seconds: 20),
        headers: {'Accept': 'application/json'},
        // We handle non-2xx ourselves in the interceptor.
        validateStatus: (s) => s != null && s < 500,
      ),
    );

    dio.interceptors.add(
      InterceptorsWrapper(
        onRequest: (options, handler) async {
          final token = await SecureStorage.instance.readToken();
          if (token != null && token.isNotEmpty) {
            options.headers['Authorization'] = 'Bearer $token';
          }
          handler.next(options);
        },
        onResponse: (response, handler) {
          final code = response.statusCode ?? 0;
          if (code == 401) {
            onUnauthorized?.call();
            handler.reject(
              DioException(
                requestOptions: response.requestOptions,
                response: response,
                error: ApiException('Session expired. Please sign in again.', statusCode: 401),
              ),
            );
            return;
          }
          if (code >= 400) {
            handler.reject(
              DioException(
                requestOptions: response.requestOptions,
                response: response,
                error: _toApiException(response),
              ),
            );
            return;
          }
          handler.next(response);
        },
        onError: (e, handler) {
          // Network / timeout / 5xx
          if (e.error is ApiException) {
            handler.next(e);
          } else {
            final msg = switch (e.type) {
              DioExceptionType.connectionTimeout ||
              DioExceptionType.receiveTimeout ||
              DioExceptionType.sendTimeout =>
                'Connection timed out. Check your network.',
              DioExceptionType.connectionError => 'Cannot reach the server.',
              _ => 'Something went wrong. Please try again.',
            };
            handler.reject(
              DioException(
                requestOptions: e.requestOptions,
                error: ApiException(msg, statusCode: e.response?.statusCode),
              ),
            );
          }
        },
      ),
    );

    return DioClient._(dio);
  }

  static ApiException _toApiException(Response response) {
    final data = response.data;
    String message = 'Request failed.';
    Map<String, List<String>>? errors;

    if (data is Map) {
      if (data['message'] is String) message = data['message'] as String;
      if (data['errors'] is Map) {
        errors = (data['errors'] as Map).map(
          (k, v) => MapEntry(
            k.toString(),
            (v as List).map((e) => e.toString()).toList(),
          ),
        );
      }
    }
    return ApiException(message, statusCode: response.statusCode, errors: errors);
  }
}

/// Unwraps a DioException into our ApiException for repository call sites.
ApiException asApiException(Object e) {
  if (e is ApiException) return e;
  if (e is DioException && e.error is ApiException) return e.error as ApiException;
  return ApiException('Unexpected error. Please try again.');
}
