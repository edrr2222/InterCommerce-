import 'dart:async';

import 'package:flutter_bloc/flutter_bloc.dart';
import 'package:injectable/injectable.dart';
import 'package:intercommerce/core/error/failures.dart';
import 'package:intercommerce/core/utils/result.dart';
import 'package:intercommerce/features/cart/domain/entities/cart.dart';
import 'package:intercommerce/features/cart/domain/entities/cart_item.dart';
import 'package:intercommerce/features/cart/domain/usecases/add_to_cart.dart';
import 'package:intercommerce/features/cart/domain/usecases/clear_cart.dart';
import 'package:intercommerce/features/cart/domain/usecases/remove_from_cart.dart';
import 'package:intercommerce/features/cart/domain/usecases/update_cart_quantity.dart';
import 'package:intercommerce/features/cart/domain/usecases/watch_cart.dart';
import 'package:intercommerce/features/catalog/domain/entities/product.dart';

@injectable
class CartCubit extends Cubit<Cart> {
  CartCubit(
    this._watchCart,
    this._addToCart,
    this._updateQuantity,
    this._removeFromCart,
    this._clearCart,
  ) : super(const Cart());

  final WatchCart _watchCart;
  final AddToCart _addToCart;
  final UpdateCartQuantity _updateQuantity;
  final RemoveFromCart _removeFromCart;
  final ClearCart _clearCart;
  StreamSubscription<Cart>? _subscription;

  void start() => _subscription ??= _watchCart().listen(emit);

  Future<Failure?> add(Product product) async =>
      _failureOf(await _addToCart(product));

  Future<Failure?> increment(CartItem item) async =>
      _failureOf(await _updateQuantity(item, item.quantity + 1));

  Future<Failure?> decrement(CartItem item) async =>
      _failureOf(await _updateQuantity(item, item.quantity - 1));

  Future<void> remove(int productId) => _removeFromCart(productId);

  Future<void> clear() => _clearCart();

  static Failure? _failureOf(Result<void> result) => switch (result) {
    Ok() => null,
    Err(:final failure) => failure,
  };

  @override
  Future<void> close() async {
    await _subscription?.cancel();
    return super.close();
  }
}
