import 'package:intercommerce/core/utils/result.dart';
import 'package:intercommerce/features/catalog/domain/entities/pagination.dart';
import 'package:intercommerce/features/catalog/domain/entities/product.dart';

/// Contrato del catálogo. La UI solo conoce esta interfaz: el motor de
/// persistencia (Drift hoy, ObjectBox mañana) puede cambiar sin tocarla.
abstract interface class CatalogRepository {
  /// Productos guardados localmente; es la única fuente de verdad de la UI.
  Stream<List<Product>> watchCatalog();

  /// Descarga una página de la API y la guarda en la base local.
  Future<Result<Pagination>> fetchPage({required int skip});

  Future<Result<List<Product>>> search(String query);
}
