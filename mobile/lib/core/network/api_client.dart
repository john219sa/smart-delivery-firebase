import 'package:dio/dio.dart';
import 'package:flutter_riverpod/flutter_riverpod.dart';
import 'package:smart_delivery/core/config/api_config.dart';
import 'package:smart_delivery/core/storage/token_storage.dart';

class ApiClient {
  ApiClient(this._storage)
      : dio = Dio(
          BaseOptions(
            baseUrl: ApiConfig.baseUrl,
            connectTimeout: const Duration(seconds: 15),
            receiveTimeout: const Duration(seconds: 15),
            headers: {'Content-Type': 'application/json'},
          ),
        ) {
    dio.interceptors.add(
      InterceptorsWrapper(onRequest: _onRequest, onError: _onError),
    );
  }

  final TokenStorage _storage;
  final Dio dio;

  // Attach the access token to every request
  Future<void> _onRequest(
    RequestOptions options,
    RequestInterceptorHandler handler,
  ) async {
    final token = await _storage.readAccessToken();
    if (token != null) {
      options.headers['Authorization'] = 'Bearer $token';
    }
    handler.next(options);
  }

  // If the access token expired, refresh it once and retry the request
  Future<void> _onError(DioException e, ErrorInterceptorHandler handler) async {
    final request = e.requestOptions;
    final isAuthCall = request.path.startsWith('/auth/');

    if (e.response?.statusCode == 401 && !isAuthCall && request.extra['retried'] != true) {
      if (await _refreshTokens()) {
        request.extra['retried'] = true;
        final access = await _storage.readAccessToken();
        request.headers['Authorization'] = 'Bearer $access';
        try {
          final response = await dio.fetch<dynamic>(request);
          return handler.resolve(response);
        } on DioException catch (retryError) {
          return handler.next(retryError);
        }
      }
    }
    handler.next(e);
  }

  Future<bool> _refreshTokens() async {
    final refresh = await _storage.readRefreshToken();
    if (refresh == null) return false;

    try {
      final response = await Dio(BaseOptions(baseUrl: ApiConfig.baseUrl)).post<Map<String, dynamic>>(
        '/auth/refresh',
        data: {'refreshToken': refresh},
      );
      final data = response.data!['data'] as Map<String, dynamic>;
      await _storage.saveTokens(
        access: data['accessToken'] as String,
        refresh: data['refreshToken'] as String,
      );
      return true;
    } catch (_) {
      await _storage.clear();
      return false;
    }
  }
}

final apiClientProvider = Provider<ApiClient>(
  (ref) => ApiClient(ref.watch(tokenStorageProvider)),
);