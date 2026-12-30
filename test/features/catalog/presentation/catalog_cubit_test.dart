import 'dart:async';

import 'package:flutter_test/flutter_test.dart';
import 'package:intercommerce/core/error/failures.dart';
import 'package:intercommerce/core/utils/result.dart';
import 'package:intercommerce/features/catalog/domain/entities/pagination.dart';
import 'package:intercommerce/features/catalog/domain/entities/product.dart';
import 'package:intercommerce/features/catalog/domain/usecases/fetch_catalog_page.dart';
import 'package:intercommerce/features/catalog/domain/usecases/watch_catalog.dart';
import 'package:intercommerce/features/catalog/presentation/cubit/catalog_cubit.dart';
import 'package:mocktail/mocktail.dart';

import '../../../helpers/fixtures.dart';

class _MockWatchCatalog extends Mock implements WatchCatalog {}

class _MockFetchCatalogPage extends Mock implements FetchCatalogPage {}

void main() {
  late _MockWatchCatalog watchCatalog;
  late _MockFetchCatalogPage fetchPage;
  late StreamController<List<Product>> catalog;
  late CatalogCubit cubit;

  setUp(() {
    watchCatalog = _MockWatchCatalog();
    fetchPage = _MockFetchCatalogPage();
    catalog = StreamController<List<Product>>.broadcast();
    when(() => watchCatalog()).thenAnswer((_) => catalog.stream);
    cubit = CatalogCubit(watchCatalog, fetchPage);
  });

  tearDown(() async {
    await cubit.close();
    await catalog.close();
  });

  void givenPage(int skip, Result<Pagination> result) {
    when(() => fetchPage(skip: skip)).thenAnswer((_) async => result);
  }

  test(
    'al iniciar muestra skeleton y luego los productos de la base local',
    () async {
      givenPage(0, const Ok(Pagination(loaded: 10, total: 30)));

      final future = cubit.start();
      expect(cubit.state.showSkeleton, isTrue);

      catalog.add([buildProduct()]);
      await future;
      await pumpEventQueue();

      expect(cubit.state.products, hasLength(1));
      expect(cubit.state.isLoading, isFalse);
      expect(cubit.state.hasMore, isTrue);
    },
  );

  test('sin conexión y sin caché muestra el error', () async {
    givenPage(0, const Err(ConnectionFailure()));

    await cubit.start();

    expect(cubit.state.showError, isTrue);
  });

  test(
    'sin conexión con caché sigue mostrando los productos guardados',
    () async {
      givenPage(0, const Err(ConnectionFailure()));

      final future = cubit.start();
      catalog.add([buildProduct(), buildProduct(id: 2)]);
      await future;
      await pumpEventQueue();

      expect(cubit.state.products, hasLength(2));
      expect(cubit.state.isShowingCachedData, isTrue);
      expect(cubit.state.showError, isFalse);
    },
  );

  test(
    'pide la siguiente página desde la cantidad de productos cargados',
    () async {
      givenPage(0, const Ok(Pagination(loaded: 10, total: 30)));
      givenPage(10, const Ok(Pagination(loaded: 20, total: 30)));
      final start = cubit.start();
      catalog.add(List.generate(10, (i) => buildProduct(id: i)));
      await start;
      await pumpEventQueue();

      await cubit.loadNextPage();

      verify(() => fetchPage(skip: 10)).called(1);
    },
  );

  test('no pide más páginas cuando ya se cargó todo', () async {
    givenPage(0, const Ok(Pagination(loaded: 5, total: 5)));
    await cubit.start();

    await cubit.loadNextPage();

    verifyNever(
      () => fetchPage(
        skip: any(named: 'skip', that: isNot(0)),
      ),
    );
  });

  test('ignora peticiones duplicadas mientras carga una página', () async {
    givenPage(0, const Ok(Pagination(loaded: 10, total: 30)));
    final pending = Completer<Result<Pagination>>();
    when(() => fetchPage(skip: 0)).thenAnswer((_) => pending.future);

    unawaited(cubit.start());
    await cubit.loadNextPage();
    await cubit.refresh();
    pending.complete(const Ok(Pagination(loaded: 10, total: 30)));
    await pumpEventQueue();

    verify(() => fetchPage(skip: 0)).called(1);
  });
}
