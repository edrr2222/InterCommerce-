import 'package:injectable/injectable.dart';
import 'package:intercommerce/features/catalog/domain/entities/product.dart';
import 'package:intercommerce/features/product_detail/domain/repositories/product_detail_repository.dart';

@injectable
class WatchProduct {
  const WatchProduct(this._repository);

  final ProductDetailRepository _repository;

  Stream<Product?> call(int id) => _repository.watchProduct(id);
}
