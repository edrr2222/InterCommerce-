import 'package:drift/drift.dart';
import 'package:intercommerce/core/database/app_database.dart';
import 'package:intercommerce/features/catalog/data/datasources/products_table.dart';

part 'products_dao.g.dart';

@DriftAccessor(tables: [ProductsTable])
class ProductsDao extends DatabaseAccessor<AppDatabase>
    with _$ProductsDaoMixin {
  ProductsDao(super.attachedDatabase);

  Stream<List<ProductRow>> watchCatalog() {
    final query = select(productsTable)
      ..where((t) => t.catalogPosition.isNotNull())
      ..orderBy([(t) => OrderingTerm.asc(t.catalogPosition)]);
    return query.watch();
  }

  Stream<ProductRow?> watchById(int id) => (select(
    productsTable,
  )..where((t) => t.id.equals(id))).watchSingleOrNull();

  Future<void> upsertAll(List<ProductsTableCompanion> rows) =>
      batch((b) => b.insertAllOnConflictUpdate(productsTable, rows));

  Future<List<ProductRow>> search(String query) {
    final pattern = '%$query%';
    return (select(productsTable)
          ..where(
            (t) =>
                t.title.like(pattern) |
                t.category.like(pattern) |
                t.brand.like(pattern),
          )
          ..orderBy([(t) => OrderingTerm.asc(t.title)]))
        .get();
  }
}
