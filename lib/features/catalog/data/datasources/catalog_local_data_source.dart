import 'package:injectable/injectable.dart';
import 'package:intercommerce/core/database/app_database.dart';
import 'package:intercommerce/features/catalog/data/mappers/product_mapper.dart';
import 'package:intercommerce/features/catalog/domain/entities/product.dart';

abstract interface class CatalogLocalDataSource {
  Stream<List<Product>> watchCatalog();

  Future<void> saveCatalogPage(
    List<Product> products, {
    required int startPosition,
  });

  Future<List<Product>> search(String query);
}

@LazySingleton(as: CatalogLocalDataSource)
class CatalogLocalDataSourceImpl implements CatalogLocalDataSource {
  const CatalogLocalDataSourceImpl(this._db);

  final AppDatabase _db;

  @override
  Stream<List<Product>> watchCatalog() => _db.productsDao.watchCatalog().map(
    (rows) => rows.map((r) => r.toEntity()).toList(),
  );

  @override
  Future<void> saveCatalogPage(
    List<Product> products, {
    required int startPosition,
  }) => _db.productsDao.upsertAll([
    for (final (i, p) in products.indexed)
      p.toCompanion(catalogPosition: startPosition + i),
  ]);

  @override
  Future<List<Product>> search(String query) async {
    final rows = await _db.productsDao.search(query);
    return rows.map((r) => r.toEntity()).toList();
  }
}
