import 'package:freezed_annotation/freezed_annotation.dart';
import 'package:intercommerce/features/cart/domain/entities/cart_item.dart';
import 'package:intercommerce/features/cart/domain/entities/cart_summary.dart';

part 'cart.freezed.dart';

@freezed
abstract class Cart with _$Cart {
  const factory Cart({
    @Default([]) List<CartItem> items,
    @Default(CartSummary.empty) CartSummary summary,
  }) = _Cart;

  const Cart._();

  bool get isEmpty => items.isEmpty;

  int quantityOf(int productId) => items
      .where((i) => i.productId == productId)
      .fold(0, (sum, i) => sum + i.quantity);
}
