import 'package:dio/dio.dart';

class HeadersInterceptor extends Interceptor {
  const HeadersInterceptor();

  @override
  void onRequest(RequestOptions options, RequestInterceptorHandler handler) {
    options.headers.addAll({
      Headers.acceptHeader: Headers.jsonContentType,
      'X-Client-Platform': 'android',
    });
    handler.next(options);
  }
}
