import 'package:injectable/injectable.dart';
import 'package:intercommerce/features/cart/domain/cart_pricing_calculator.dart';
import 'package:intercommerce/features/cart/domain/entities/cart.dart';
import 'package:intercommerce/features/cart/domain/repositories/cart_repository.dart';

@injectable
class WatchCart {
  const WatchCart(this._repository, this._calculator);

  final CartRepository _repository;
  final CartPricingCalculator _calculator;

  Stream<Cart> call() => _repository.watchItems().map(
    (items) => Cart(items: items, summary: _calculator.calculate(items)),
  );
}
