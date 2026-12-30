import 'package:drift/native.dart';
import 'package:flutter_test/flutter_test.dart';
import 'package:intercommerce/core/database/app_database.dart';
import 'package:intercommerce/features/catalog/data/datasources/catalog_local_data_source.dart';
import 'package:intercommerce/features/product_detail/data/datasources/product_detail_local_data_source.dart';

import '../../../helpers/fixtures.dart';

void main() {
  late AppDatabase db;
  late ProductDetailLocalDataSourceImpl detail;
  late CatalogLocalDataSourceImpl catalog;

  setUp(() {
    db = AppDatabase(NativeDatabase.memory());
    detail = ProductDetailLocalDataSourceImpl(db);
    catalog = CatalogLocalDataSourceImpl(db);
  });

  tearDown(() => db.close());

  test('emite null si el producto no está guardado', () async {
    expect(await detail.watchProduct(1).first, isNull);
  });

  test('guardar el detalle no saca al producto del catálogo', () async {
    await catalog.saveCatalogPage(
      [buildProduct(), buildProduct(id: 2)],
      startPosition: 0,
    );

    await detail.saveProduct(buildProduct(title: 'Actualizado'));

    final products = await catalog.watchCatalog().first;
    expect(products.map((p) => p.id), [1, 2]);
    expect(products.first.title, 'Actualizado');
  });

  test(
    'un producto abierto desde la búsqueda queda disponible offline',
    () async {
      await detail.saveProduct(buildProduct(id: 50));

      expect((await detail.watchProduct(50).first)?.id, 50);
      expect(await catalog.watchCatalog().first, isEmpty);
    },
  );
}
