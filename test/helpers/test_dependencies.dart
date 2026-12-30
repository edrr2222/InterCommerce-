import 'package:intercommerce/core/di/injection.dart';
import 'package:intercommerce/core/error/failures.dart';
import 'package:intercommerce/core/network/network_info.dart';
import 'package:intercommerce/core/utils/result.dart';
import 'package:intercommerce/features/catalog/domain/entities/pagination.dart';
import 'package:intercommerce/features/catalog/domain/entities/product.dart';
import 'package:intercommerce/features/catalog/domain/repositories/catalog_repository.dart';

class FakeCatalogRepository implements CatalogRepository {
  FakeCatalogRepository({this.products = const [], this.failure});

  final List<Product> products;
  final Failure? failure;

  @override
  Stream<List<Product>> watchCatalog() => Stream.value(products);

  @override
  Future<Result<Pagination>> fetchPage({required int skip}) async =>
      failure != null
      ? Err(failure!)
      : Ok(Pagination(loaded: products.length, total: products.length));

  @override
  Future<Result<List<Product>>> search(String query) async => Ok(
    products
        .where((p) => p.title.toLowerCase().contains(query.toLowerCase()))
        .toList(),
  );
}

class FakeNetworkInfo implements NetworkInfo {
  FakeNetworkInfo({this.connected = true});

  final bool connected;

  @override
  Future<bool> get isConnected async => connected;

  @override
  Stream<bool> get onStatusChange => const Stream.empty();
}

/// Usa el grafo real de dependencias, reemplazando red y datos por fakes.
Future<void> setUpTestDependencies({
  CatalogRepository? catalog,
  NetworkInfo? network,
}) async {
  await getIt.reset();
  configureDependencies();
  getIt
    ..allowReassignment = true
    ..registerSingleton<CatalogRepository>(catalog ?? FakeCatalogRepository())
    ..registerSingleton<NetworkInfo>(network ?? FakeNetworkInfo());
}
