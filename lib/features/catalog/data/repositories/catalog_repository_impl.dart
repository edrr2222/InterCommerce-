import 'package:injectable/injectable.dart';
import 'package:intercommerce/core/error/error_mapper.dart';
import 'package:intercommerce/core/error/failures.dart';
import 'package:intercommerce/core/utils/result.dart';
import 'package:intercommerce/features/catalog/data/datasources/catalog_local_data_source.dart';
import 'package:intercommerce/features/catalog/data/datasources/catalog_remote_data_source.dart';
import 'package:intercommerce/features/catalog/data/mappers/product_mapper.dart';
import 'package:intercommerce/features/catalog/domain/entities/pagination.dart';
import 'package:intercommerce/features/catalog/domain/entities/product.dart';
import 'package:intercommerce/features/catalog/domain/repositories/catalog_repository.dart';

/// Offline-first: la UI siempre lee de SQLite y la red solo actualiza esa
/// base. Si la API falla, los datos guardados siguen visibles sin que la UI
/// tenga que decidir de dónde vienen.
@LazySingleton(as: CatalogRepository)
class CatalogRepositoryImpl implements CatalogRepository {
  const CatalogRepositoryImpl(this._remote, this._local);

  final CatalogRemoteDataSource _remote;
  final CatalogLocalDataSource _local;

  @override
  Stream<List<Product>> watchCatalog() => _local.watchCatalog();

  @override
  Future<Result<Pagination>> fetchPage({required int skip}) async {
    try {
      final response = await _remote.getProducts(skip: skip);
      final products = response.products.map((d) => d.toEntity()).toList();
      await _local.saveCatalogPage(products, startPosition: skip);
      return Ok(
        Pagination(loaded: skip + products.length, total: response.total),
      );
    } on Object catch (e) {
      return Err(ErrorMapper.map(e));
    }
  }

  @override
  Future<Result<List<Product>>> search(String query) async {
    try {
      final response = await _remote.search(query);
      return Ok(response.products.map((d) => d.toEntity()).toList());
    } on Object catch (e) {
      final failure = ErrorMapper.map(e);
      if (failure is ConnectionFailure || failure is TimeoutFailure) {
        // Sin red, la búsqueda degrada a los productos guardados localmente.
        return Ok(await _local.search(query));
      }
      return Err(failure);
    }
  }
}
