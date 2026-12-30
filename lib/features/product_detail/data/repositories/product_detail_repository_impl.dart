import 'package:injectable/injectable.dart';
import 'package:intercommerce/core/error/error_mapper.dart';
import 'package:intercommerce/core/utils/result.dart';
import 'package:intercommerce/features/catalog/data/mappers/product_mapper.dart';
import 'package:intercommerce/features/catalog/domain/entities/product.dart';
import 'package:intercommerce/features/product_detail/data/datasources/product_detail_local_data_source.dart';
import 'package:intercommerce/features/product_detail/data/datasources/product_detail_remote_data_source.dart';
import 'package:intercommerce/features/product_detail/domain/repositories/product_detail_repository.dart';

@LazySingleton(as: ProductDetailRepository)
class ProductDetailRepositoryImpl implements ProductDetailRepository {
  const ProductDetailRepositoryImpl(this._remote, this._local);

  final ProductDetailRemoteDataSource _remote;
  final ProductDetailLocalDataSource _local;

  @override
  Stream<Product?> watchProduct(int id) => _local.watchProduct(id);

  @override
  Future<Result<Product>> refreshProduct(int id) async {
    try {
      final product = (await _remote.getProduct(id)).toEntity();
      await _local.saveProduct(product);
      return Ok(product);
    } on Object catch (e) {
      return Err(ErrorMapper.map(e));
    }
  }
}
