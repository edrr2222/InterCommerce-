import 'package:drift/drift.dart';
import 'package:intercommerce/core/database/app_database.dart';
import 'package:intercommerce/features/cart/data/datasources/cart_items_table.dart';

part 'cart_dao.g.dart';

@DriftAccessor(tables: [CartItemsTable])
class CartDao extends DatabaseAccessor<AppDatabase> with _$CartDaoMixin {
  CartDao(super.attachedDatabase);

  Stream<List<CartItemRow>> watchAll() => (select(
    cartItemsTable,
  )..orderBy([(t) => OrderingTerm.asc(t.addedAt)])).watch();

  Future<CartItemRow?> findById(int productId) => (select(
    cartItemsTable,
  )..where((t) => t.productId.equals(productId))).getSingleOrNull();

  Future<void> upsert(CartItemsTableCompanion row) =>
      into(cartItemsTable).insertOnConflictUpdate(row);

  Future<void> deleteById(int productId) => (delete(
    cartItemsTable,
  )..where((t) => t.productId.equals(productId))).go();

  Future<void> deleteAll() => delete(cartItemsTable).go();
}
