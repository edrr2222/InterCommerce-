import 'package:injectable/injectable.dart';
import 'package:intercommerce/features/catalog/domain/entities/product.dart';
import 'package:intercommerce/features/catalog/domain/repositories/catalog_repository.dart';

@injectable
class WatchCatalog {
  const WatchCatalog(this._repository);

  final CatalogRepository _repository;

  Stream<List<Product>> call() => _repository.watchCatalog();
}
