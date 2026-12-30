import 'dart:async';

import 'package:flutter/material.dart';
import 'package:flutter_bloc/flutter_bloc.dart';
import 'package:intercommerce/app/router.dart';
import 'package:intercommerce/core/di/injection.dart';
import 'package:intercommerce/core/network/connectivity_cubit.dart';
import 'package:intercommerce/core/presentation/widgets/error_view.dart';
import 'package:intercommerce/core/presentation/widgets/offline_banner.dart';
import 'package:intercommerce/features/cart/presentation/widgets/cart_badge_button.dart';
import 'package:intercommerce/features/catalog/presentation/cubit/catalog_cubit.dart';
import 'package:intercommerce/features/catalog/presentation/cubit/catalog_state.dart';
import 'package:intercommerce/features/catalog/presentation/widgets/catalog_footer.dart';
import 'package:intercommerce/features/catalog/presentation/widgets/product_grid.dart';

class CatalogScreen extends StatelessWidget {
  const CatalogScreen({super.key});

  @override
  Widget build(BuildContext context) {
    return BlocProvider(
      create: (_) {
        final cubit = getIt<CatalogCubit>();
        unawaited(cubit.start());
        return cubit;
      },
      child: const _CatalogView(),
    );
  }
}

class _CatalogView extends StatelessWidget {
  const _CatalogView();

  @override
  Widget build(BuildContext context) {
    return Scaffold(
      appBar: AppBar(
        title: const Text('InterCommerce'),
        actions: [
          IconButton(
            tooltip: 'Buscar',
            icon: const Icon(Icons.search),
            onPressed: () => const SearchRoute().go(context),
          ),
          const CartBadgeButton(),
        ],
      ),
      body: BlocListener<ConnectivityCubit, bool>(
        listenWhen: (wasOnline, isOnline) => !wasOnline && isOnline,
        listener: (context, _) {
          final cubit = context.read<CatalogCubit>();
          if (cubit.state.failure != null) unawaited(cubit.retry());
        },
        child: Column(
          children: [
            const OfflineBanner(),
            Expanded(
              child: BlocBuilder<CatalogCubit, CatalogState>(
                builder: (context, state) {
                  if (state.showSkeleton) return const ProductGridSkeleton();
                  if (state.showError) {
                    return ErrorView(
                      failure: state.failure!,
                      onRetry: context.read<CatalogCubit>().retry,
                    );
                  }
                  return _CatalogGrid(state: state);
                },
              ),
            ),
          ],
        ),
      ),
    );
  }
}

class _CatalogGrid extends StatelessWidget {
  const _CatalogGrid({required this.state});

  static const _loadMoreThreshold = 600.0;

  final CatalogState state;

  @override
  Widget build(BuildContext context) {
    final cubit = context.read<CatalogCubit>();

    return RefreshIndicator(
      onRefresh: cubit.refresh,
      child: NotificationListener<ScrollNotification>(
        onNotification: (notification) {
          if (notification.metrics.extentAfter < _loadMoreThreshold) {
            unawaited(cubit.loadNextPage());
          }
          return false;
        },
        child: CustomScrollView(
          physics: const AlwaysScrollableScrollPhysics(),
          slivers: [
            ProductSliverGrid(
              products: state.products,
              onTap: (product) =>
                  unawaited(ProductDetailRoute(id: product.id).push(context)),
            ),
            SliverToBoxAdapter(
              child: CatalogFooter(state: state, onRetry: cubit.retry),
            ),
          ],
        ),
      ),
    );
  }
}
