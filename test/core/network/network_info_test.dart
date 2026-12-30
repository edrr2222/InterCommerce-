import 'package:connectivity_plus/connectivity_plus.dart';
import 'package:flutter_test/flutter_test.dart';
import 'package:intercommerce/core/network/network_info.dart';
import 'package:mocktail/mocktail.dart';

class _MockConnectivity extends Mock implements Connectivity {}

void main() {
  late _MockConnectivity connectivity;
  late ConnectivityNetworkInfo networkInfo;

  setUp(() {
    connectivity = _MockConnectivity();
    networkInfo = ConnectivityNetworkInfo(connectivity);
  });

  test('hay conexión si existe alguna interfaz activa', () async {
    when(() => connectivity.checkConnectivity()).thenAnswer(
      (_) async => [ConnectivityResult.wifi],
    );

    expect(await networkInfo.isConnected, isTrue);
  });

  test('no hay conexión si el resultado es none', () async {
    when(() => connectivity.checkConnectivity()).thenAnswer(
      (_) async => [ConnectivityResult.none],
    );

    expect(await networkInfo.isConnected, isFalse);
  });

  test('onStatusChange emite solo cambios reales', () {
    when(() => connectivity.onConnectivityChanged).thenAnswer(
      (_) => Stream.fromIterable([
        [ConnectivityResult.wifi],
        [ConnectivityResult.mobile],
        [ConnectivityResult.none],
      ]),
    );

    expect(networkInfo.onStatusChange, emitsInOrder([true, false]));
  });
}
