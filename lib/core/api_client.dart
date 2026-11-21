import 'package:dio/dio.dart';
import 'package:flutter/foundation.dart';
import 'package:pretty_dio_logger/pretty_dio_logger.dart';

import 'api_config.dart';
export 'api_config.dart' show apiKey;

class AuthInterceptor extends Interceptor {
  AuthInterceptor(this.token);
  final String token;

  /// Добавляет ключ API Ninjas в заголовок каждого запроса.
  @override
  void onRequest(RequestOptions options, RequestInterceptorHandler handler) {
    options.headers['X-Api-Key'] = token;
    handler.next(options);
  }
}

/// Создаёт сетевой клиент с авторизацией, тайм-аутами и журналом запросов.
Dio createDio() =>
    Dio(
        BaseOptions(
          baseUrl: 'https://api.api-ninjas.com/v1/',
          connectTimeout: const Duration(seconds: 15),
          receiveTimeout: const Duration(seconds: 15),
        ),
      )
      ..interceptors.addAll([
        AuthInterceptor(apiKey),
        PrettyDioLogger(
          enabled: kDebugMode,
          requestHeader: false,
          responseHeader: false,
        ),
      ]);


