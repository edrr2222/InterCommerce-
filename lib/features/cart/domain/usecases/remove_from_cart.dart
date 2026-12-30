import 'package:injectable/injectable.dart';
import 'package:intercommerce/features/cart/domain/repositories/cart_repository.dart';

@injectable
class RemoveFromCart {
  const RemoveFromCart(this._repository);

  final CartRepository _repository;

  Future<void> call(int productId) => _repository.removeItem(productId);
}
