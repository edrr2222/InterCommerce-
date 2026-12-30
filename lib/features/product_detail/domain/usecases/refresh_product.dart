import 'package:injectable/injectable.dart';
import 'package:intercommerce/core/utils/result.dart';
import 'package:intercommerce/features/catalog/domain/entities/product.dart';
import 'package:intercommerce/features/product_detail/domain/repositories/product_detail_repository.dart';

@injectable
class RefreshProduct {
  const RefreshProduct(this._repository);

  final ProductDetailRepository _repository;

  Future<Result<Product>> call(int id) => _repository.refreshProduct(id);
}
