import 'package:intercommerce/core/utils/result.dart';
import 'package:intercommerce/features/catalog/domain/entities/product.dart';

abstract interface class ProductDetailRepository {
  /// Producto guardado localmente; emite `null` si aún no está en caché.
  Stream<Product?> watchProduct(int id);

  /// Trae el detalle actualizado de la API y lo guarda en la base local.
  Future<Result<Product>> refreshProduct(int id);
}
