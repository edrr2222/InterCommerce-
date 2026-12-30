import 'package:dio/dio.dart';
import 'package:flutter_test/flutter_test.dart';
import 'package:intercommerce/core/di/injection.dart';
import 'package:intercommerce/core/network/api_config.dart';
import 'package:intercommerce/core/network/network_info.dart';

void main() {
  setUp(configureDependencies);
  tearDown(getIt.reset);

  test('registra las dependencias principales', () {
    expect(getIt<Dio>().options.baseUrl, ApiConfig.baseUrl);
    expect(getIt.isRegistered<NetworkInfo>(), isTrue);
  });
}
