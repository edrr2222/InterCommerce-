import 'package:injectable/injectable.dart';
import 'package:intercommerce/core/utils/result.dart';
import 'package:intercommerce/features/catalog/domain/entities/pagination.dart';
import 'package:intercommerce/features/catalog/domain/repositories/catalog_repository.dart';

@injectable
class FetchCatalogPage {
  const FetchCatalogPage(this._repository);

  final CatalogRepository _repository;

  Future<Result<Pagination>> call({required int skip}) =>
      _repository.fetchPage(skip: skip);
}
