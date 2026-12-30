import 'package:drift/drift.dart';
import 'package:injectable/injectable.dart';
import 'package:intercommerce/core/database/app_database.dart';
import 'package:intercommerce/features/cart/domain/entities/cart_item.dart';
import 'package:intercommerce/features/cart/domain/repositories/cart_repository.dart';

/// El carrito vive solo en SQLite: sobrevive al cierre de la app, reinicios
/// del sistema y purgas de memoria, y funciona igual con o sin conexión.
@LazySingleton(as: CartRepository)
class CartRepositoryImpl implements CartRepository {
  const CartRepositoryImpl(this._db);

  final AppDatabase _db;

  @override
  Stream<List<CartItem>> watchItems() => _db.cartDao.watchAll().map(
    (rows) => rows.map(_toEntity).toList(),
  );

  @override
  Future<CartItem?> findItem(int productId) async {
    final row = await _db.cartDao.findById(productId);
    return row == null ? null : _toEntity(row);
  }

  @override
  Future<void> saveItem(CartItem item) => _db.cartDao.upsert(
    CartItemsTableCompanion.insert(
      productId: Value(item.productId),
      title: item.title,
      thumbnail: item.thumbnail,
      unitPriceCents: item.unitPriceCents,
      discountPercentage: item.discountPercentage,
      quantity: item.quantity,
      stock: item.stock,
    ),
  );

  @override
  Future<void> removeItem(int productId) => _db.cartDao.deleteById(productId);

  @override
  Future<void> clear() => _db.cartDao.deleteAll();

  static CartItem _toEntity(CartItemRow row) => CartItem(
    productId: row.productId,
    title: row.title,
    thumbnail: row.thumbnail,
    unitPriceCents: row.unitPriceCents,
    discountPercentage: row.discountPercentage,
    quantity: row.quantity,
    stock: row.stock,
  );
}
