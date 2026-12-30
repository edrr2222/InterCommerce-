import 'package:injectable/injectable.dart';
import 'package:intercommerce/core/database/app_database.dart';
import 'package:intercommerce/features/catalog/data/mappers/product_mapper.dart';
import 'package:intercommerce/features/catalog/domain/entities/product.dart';

abstract interface class ProductDetailLocalDataSource {
  Stream<Product?> watchProduct(int id);

  Future<void> saveProduct(Product product);
}

@LazySingleton(as: ProductDetailLocalDataSource)
class ProductDetailLocalDataSourceImpl implements ProductDetailLocalDataSource {
  const ProductDetailLocalDataSourceImpl(this._db);

  final AppDatabase _db;

  @override
  Stream<Product?> watchProduct(int id) =>
      _db.productsDao.watchById(id).map((row) => row?.toEntity());

  // Sin posición: actualiza los datos del producto sin moverlo del catálogo.
  @override
  Future<void> saveProduct(Product product) =>
      _db.productsDao.upsertAll([product.toCompanion()]);
}
