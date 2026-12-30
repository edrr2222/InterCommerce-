import 'dart:async';

import 'package:flutter_test/flutter_test.dart';
import 'package:intercommerce/core/error/failures.dart';
import 'package:intercommerce/core/utils/result.dart';
import 'package:intercommerce/features/catalog/domain/entities/product.dart';
import 'package:intercommerce/features/product_detail/domain/usecases/refresh_product.dart';
import 'package:intercommerce/features/product_detail/domain/usecases/watch_product.dart';
import 'package:intercommerce/features/product_detail/presentation/cubit/product_detail_cubit.dart';
import 'package:mocktail/mocktail.dart';

import '../../../helpers/fixtures.dart';

class _MockWatchProduct extends Mock implements WatchProduct {}

class _MockRefreshProduct extends Mock implements RefreshProduct {}

void main() {
  late _MockWatchProduct watchProduct;
  late _MockRefreshProduct refreshProduct;
  late StreamController<Product?> local;
  late ProductDetailCubit cubit;

  setUp(() {
    watchProduct = _MockWatchProduct();
    refreshProduct = _MockRefreshProduct();
    local = StreamController<Product?>();
    when(() => watchProduct(1)).thenAnswer((_) => local.stream);
    cubit = ProductDetailCubit(watchProduct, refreshProduct);
  });

  tearDown(() async {
    await cubit.close();
    await local.close();
  });

  test('muestra la copia local aunque la API falle', () async {
    when(() => refreshProduct(1)).thenAnswer(
      (_) async => const Err(ConnectionFailure()),
    );

    final load = cubit.load(1);
    local.add(buildProduct());
    await load;
    await pumpEventQueue();

    expect(cubit.state.product, buildProduct());
    expect(cubit.state.showError, isFalse);
  });

  test('sin copia local y sin red muestra el error', () async {
    when(() => refreshProduct(1)).thenAnswer(
      (_) async => const Err(ConnectionFailure()),
    );

    final load = cubit.load(1);
    local.add(null);
    await load;
    await pumpEventQueue();

    expect(cubit.state.showError, isTrue);
  });

  test('mientras no hay copia local muestra el indicador de carga', () async {
    final pending = Completer<Result<Product>>();
    when(() => refreshProduct(1)).thenAnswer((_) => pending.future);

    unawaited(cubit.load(1));
    await pumpEventQueue();

    expect(cubit.state.showLoader, isTrue);
    pending.complete(Ok(buildProduct()));
  });
}
