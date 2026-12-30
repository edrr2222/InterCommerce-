import 'package:intercommerce/features/cart/domain/entities/cart_item.dart';

abstract interface class CartRepository {
  Stream<List<CartItem>> watchItems();

  Future<CartItem?> findItem(int productId);

  Future<void> saveItem(CartItem item);

  Future<void> removeItem(int productId);

  Future<void> clear();
}
