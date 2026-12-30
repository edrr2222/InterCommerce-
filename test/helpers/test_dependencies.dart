import 'dart:async';

import 'package:flutter/material.dart';
import 'package:flutter_bloc/flutter_bloc.dart';
import 'package:flutter_test/flutter_test.dart';
import 'package:intercommerce/core/di/injection.dart';
import 'package:intercommerce/core/error/failures.dart';
import 'package:intercommerce/core/network/connectivity_cubit.dart';
import 'package:intercommerce/core/network/network_info.dart';
import 'package:intercommerce/core/utils/result.dart';
import 'package:intercommerce/features/cart/domain/entities/cart_item.dart';
import 'package:intercommerce/features/cart/domain/repositories/cart_repository.dart';
import 'package:intercommerce/features/cart/presentation/cubit/cart_cubit.dart';
import 'package:intercommerce/features/catalog/domain/entities/pagination.dart';
import 'package:intercommerce/features/catalog/domain/entities/product.dart';
import 'package:intercommerce/features/catalog/domain/repositories/catalog_repository.dart';
import 'package:intercommerce/features/product_detail/domain/repositories/product_detail_repository.dart';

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

class FakeProductDetailRepository implements ProductDetailRepository {
  FakeProductDetailRepository({this.product, this.failure});

  final Product? product;
  final Failure? failure;

  @override
  Stream<Product?> watchProduct(int id) => Stream.value(product);

  @override
  Future<Result<Product>> refreshProduct(int id) async =>
      failure != null ? Err(failure!) : Ok(product!);
}

class FakeCartRepository implements CartRepository {
  FakeCartRepository([List<CartItem> items = const []])
    : _items = {for (final i in items) i.productId: i};

  final Map<int, CartItem> _items;
  final _changes = StreamController<List<CartItem>>.broadcast();

  List<CartItem> get items => _items.values.toList();

  @override
  Stream<List<CartItem>> watchItems() async* {
    yield items;
    yield* _changes.stream;
  }

  @override
  Future<CartItem?> findItem(int productId) async => _items[productId];

  @override
  Future<void> saveItem(CartItem item) async {
    _items[item.productId] = item;
    _changes.add(items);
  }

  @override
  Future<void> removeItem(int productId) async {
    _items.remove(productId);
    _changes.add(items);
  }

  @override
  Future<void> clear() async {
    _items.clear();
    _changes.add(items);
  }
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
  ProductDetailRepository? productDetail,
  CartRepository? cart,
  NetworkInfo? network,
}) async {
  await getIt.reset();
  configureDependencies();
  getIt
    ..allowReassignment = true
    ..registerSingleton<CatalogRepository>(catalog ?? FakeCatalogRepository())
    ..registerSingleton<ProductDetailRepository>(
      productDetail ?? FakeProductDetailRepository(),
    )
    ..registerSingleton<CartRepository>(cart ?? FakeCartRepository())
    ..registerSingleton<NetworkInfo>(network ?? FakeNetworkInfo());
}

/// Monta una pantalla con los providers globales de la app.
Future<void> pumpScreen(WidgetTester tester, Widget screen) async {
  await tester.pumpWidget(
    MultiBlocProvider(
      providers: [
        BlocProvider(
          create: (_) {
            final cubit = getIt<ConnectivityCubit>();
            unawaited(cubit.start());
            return cubit;
          },
        ),
        BlocProvider(create: (_) => getIt<CartCubit>()..start()),
      ],
      child: MaterialApp(home: screen),
    ),
  );
  await tester.pumpAndSettle();
}
