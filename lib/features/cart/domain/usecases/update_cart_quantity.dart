import 'package:injectable/injectable.dart';
import 'package:intercommerce/core/error/failures.dart';
import 'package:intercommerce/core/utils/result.dart';
import 'package:intercommerce/features/cart/domain/entities/cart_item.dart';
import 'package:intercommerce/features/cart/domain/repositories/cart_repository.dart';

@injectable
class UpdateCartQuantity {
  const UpdateCartQuantity(this._repository);

  final CartRepository _repository;

  Future<Result<void>> call(CartItem item, int quantity) async {
    if (quantity > item.stock) return const Err(StockLimitFailure());
    if (quantity <= 0) {
      await _repository.removeItem(item.productId);
    } else {
      await _repository.saveItem(item.copyWith(quantity: quantity));
    }
    return const Ok(null);
  }
}
