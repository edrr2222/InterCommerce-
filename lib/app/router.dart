import 'package:flutter/material.dart';
import 'package:go_router/go_router.dart';
import 'package:intercommerce/features/cart/presentation/screens/cart_screen.dart';
import 'package:intercommerce/features/catalog/presentation/screens/catalog_screen.dart';
import 'package:intercommerce/features/catalog/presentation/screens/search_screen.dart';
import 'package:intercommerce/features/product_detail/presentation/screens/product_detail_screen.dart';

part 'router.g.dart';

final appRouter = GoRouter(routes: $appRoutes);

@TypedGoRoute<CatalogRoute>(
  path: '/',
  routes: [
    TypedGoRoute<SearchRoute>(path: 'search'),
    TypedGoRoute<ProductDetailRoute>(path: 'product/:id'),
    TypedGoRoute<CartRoute>(path: 'cart'),
  ],
)
class CatalogRoute extends GoRouteData with $CatalogRoute {
  const CatalogRoute();

  @override
  Widget build(BuildContext context, GoRouterState state) =>
      const CatalogScreen();
}

class SearchRoute extends GoRouteData with $SearchRoute {
  const SearchRoute();

  @override
  Widget build(BuildContext context, GoRouterState state) =>
      const SearchScreen();
}

class ProductDetailRoute extends GoRouteData with $ProductDetailRoute {
  const ProductDetailRoute({required this.id});

  final int id;

  @override
  Widget build(BuildContext context, GoRouterState state) =>
      ProductDetailScreen(productId: id);
}

class CartRoute extends GoRouteData with $CartRoute {
  const CartRoute();

  @override
  Widget build(BuildContext context, GoRouterState state) => const CartScreen();
}
