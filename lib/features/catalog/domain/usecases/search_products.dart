import 'package:injectable/injectable.dart';
import 'package:intercommerce/core/utils/result.dart';
import 'package:intercommerce/features/catalog/domain/entities/product.dart';
import 'package:intercommerce/features/catalog/domain/repositories/catalog_repository.dart';

@injectable
class SearchProducts {
  const SearchProducts(this._repository);

  final CatalogRepository _repository;

  Future<Result<List<Product>>> call(String query) {
    final trimmed = query.trim();
    if (trimmed.isEmpty) return Future.value(const Ok([]));
    return _repository.search(trimmed);
  }
}
