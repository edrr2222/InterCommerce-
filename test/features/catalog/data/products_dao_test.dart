import 'package:drift/native.dart';
import 'package:flutter_test/flutter_test.dart';
import 'package:intercommerce/core/database/app_database.dart';
import 'package:intercommerce/features/catalog/data/datasources/catalog_local_data_source.dart';

import '../../../helpers/fixtures.dart';

void main() {
  late AppDatabase db;
  late CatalogLocalDataSourceImpl local;

  setUp(() {
    db = AppDatabase(NativeDatabase.memory());
    local = CatalogLocalDataSourceImpl(db);
  });

  tearDown(() => db.close());

  test('el catálogo persiste y se emite en orden de posición', () async {
    await local.saveCatalogPage(
      [buildProduct(id: 3), buildProduct(id: 4)],
      startPosition: 10,
    );
    await local.saveCatalogPage(
      [buildProduct(), buildProduct(id: 2)],
      startPosition: 0,
    );

    final products = await local.watchCatalog().first;

    expect(products.map((p) => p.id), [1, 2, 3, 4]);
  });

  test('guardar de nuevo un producto lo actualiza sin duplicarlo', () async {
    await local.saveCatalogPage([buildProduct(price: 100)], startPosition: 0);
    await local.saveCatalogPage([buildProduct(price: 200)], startPosition: 0);

    final products = await local.watchCatalog().first;

    expect(products, hasLength(1));
    expect(products.single.priceCents, 200);
  });

  test(
    'la búsqueda local encuentra por título sin importar mayúsculas',
    () async {
      await local.saveCatalogPage(
        [
          buildProduct(title: 'iPhone 15'),
          buildProduct(id: 2, title: 'Mascara'),
        ],
        startPosition: 0,
      );

      final results = await local.search('iphone');

      expect(results.map((p) => p.title), ['iPhone 15']);
    },
  );
}
