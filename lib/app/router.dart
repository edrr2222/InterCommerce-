import 'package:flutter/material.dart';
import 'package:go_router/go_router.dart';
import 'package:intercommerce/features/catalog/presentation/screens/catalog_screen.dart';
import 'package:intercommerce/features/catalog/presentation/screens/search_screen.dart';

part 'router.g.dart';

final appRouter = GoRouter(routes: $appRoutes);

@TypedGoRoute<CatalogRoute>(
  path: '/',
  routes: [TypedGoRoute<SearchRoute>(path: 'search')],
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
