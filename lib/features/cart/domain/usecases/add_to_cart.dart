import 'package:injectable/injectable.dart';
import 'package:intercommerce/core/error/failures.dart';
import 'package:intercommerce/core/utils/result.dart';
import 'package:intercommerce/features/cart/domain/entities/cart_item.dart';
import 'package:intercommerce/features/cart/domain/repositories/cart_repository.dart';
import 'package:intercommerce/features/catalog/domain/entities/product.dart';

@injectable
class AddToCart {
  const AddToCart(this._repository);

  final CartRepository _repository;

  /// Suma una unidad respetando el stock. El precio queda congelado al
  /// momento de agregarlo, como en un carrito real.
  Future<Result<void>> call(Product product) async {
    final current = await _repository.findItem(product.id);
    final quantity = (current?.quantity ?? 0) + 1;
    if (quantity > product.stock) return const Err(StockLimitFailure());

    await _repository.saveItem(
      CartItem(
        productId: product.id,
        title: product.title,
        thumbnail: product.thumbnail,
        unitPriceCents: current?.unitPriceCents ?? product.priceCents,
        discountPercentage:
            current?.discountPercentage ?? product.discountPercentage,
        quantity: quantity,
        stock: product.stock,
      ),
    );
    return const Ok(null);
  }
}
