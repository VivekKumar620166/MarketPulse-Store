import 'dart:async';
import 'package:dio/dio.dart';
import '../config/env_config.dart';

typedef TokenReader = Future<String?> Function();
typedef TokenRefresher = Future<String?> Function();

class ApiClient {
  final Dio dio;
  final TokenReader _readToken;
  final TokenRefresher _refreshToken;
  Completer<String?>? _refreshCompleter;

  ApiClient({
    Dio? dio,
    required TokenReader readToken,
    required TokenRefresher refreshToken,
  })  : _readToken = readToken,
        _refreshToken = refreshToken,
        dio = dio ??
            Dio(
              BaseOptions(
                baseUrl: EnvConfig.baseUrl,
                connectTimeout: EnvConfig.connectTimeout,
                receiveTimeout: EnvConfig.receiveTimeout,
              ),
            ) {
    this.dio.interceptors.add(
      InterceptorsWrapper(
        onRequest: (options, handler) async {
          final token = await _readToken();
          if (token != null && token.isNotEmpty) {
            options.headers['Authorization'] = 'Bearer $token';
          }
          handler.next(options);
        },
        onError: (error, handler) async {
          final status = error.response?.statusCode;
          final alreadyRetried = error.requestOptions.extra['retried'] == true;
          if (status == 401 && !alreadyRetried) {
            final newToken = await _singleFlightRefresh();
            if (newToken != null && newToken.isNotEmpty) {
              error.requestOptions.headers['Authorization'] = 'Bearer $newToken';
              error.requestOptions.extra['retried'] = true;
              try {
                final cloned = await this.dio.fetch<dynamic>(error.requestOptions);
                handler.resolve(cloned);
                return;
              } on DioException catch (retryErr) {
                handler.next(retryErr);
                return;
              }
            }
          }
          handler.next(error);
        },
      ),
    );
  }

  // Ensures parallel 401 responses await one refresh call instead of triggering N redundant requests
  Future<String?> _singleFlightRefresh() async {
    final existing = _refreshCompleter;
    if (existing != null) {
      return existing.future;
    }
    final completer = Completer<String?>();
    _refreshCompleter = completer;
    try {
      final token = await _refreshToken();
      completer.complete(token);
      return token;
    } catch (e) {
      completer.complete(null);
      return null;
    } finally {
      _refreshCompleter = null;
    }
  }
}
