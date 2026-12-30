import 'package:dio/dio.dart';
import 'package:flutter/foundation.dart';
import 'package:intercommerce/core/network/api_config.dart';
import 'package:intercommerce/core/network/headers_interceptor.dart';

abstract final class DioClient {
  static Dio create() {
    final dio = Dio(
      BaseOptions(
        baseUrl: ApiConfig.baseUrl,
        connectTimeout: ApiConfig.connectTimeout,
        receiveTimeout: ApiConfig.receiveTimeout,
      ),
    );

    dio.interceptors.addAll([
      const HeadersInterceptor(),
      // Los logs solo se activan en debug para no exponer tráfico en release.
      if (kDebugMode)
        LogInterceptor(
          requestHeader: false,
          responseHeader: false,
          logPrint: (line) => debugPrint(line.toString()),
        ),
    ]);

    return dio;
  }
}
