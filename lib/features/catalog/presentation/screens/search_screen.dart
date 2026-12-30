import 'dart:async';

import 'package:flutter/material.dart';
import 'package:flutter_bloc/flutter_bloc.dart';
import 'package:intercommerce/app/router.dart';
import 'package:intercommerce/core/di/injection.dart';
import 'package:intercommerce/core/presentation/widgets/error_view.dart';
import 'package:intercommerce/core/presentation/widgets/offline_banner.dart';
import 'package:intercommerce/features/catalog/presentation/cubit/search_cubit.dart';
import 'package:intercommerce/features/catalog/presentation/cubit/search_state.dart';
import 'package:intercommerce/features/catalog/presentation/widgets/product_grid.dart';

class SearchScreen extends StatelessWidget {
  const SearchScreen({super.key});

  @override
  Widget build(BuildContext context) {
    return BlocProvider(
      create: (_) => getIt<SearchCubit>(),
      child: const _SearchView(),
    );
  }
}

class _SearchView extends StatelessWidget {
  const _SearchView();

  @override
  Widget build(BuildContext context) {
    final cubit = context.read<SearchCubit>();

    return Scaffold(
      appBar: AppBar(
        title: TextField(
          autofocus: true,
          textInputAction: TextInputAction.search,
          onChanged: cubit.queryChanged,
          decoration: const InputDecoration(
            hintText: 'Buscar productos',
            border: InputBorder.none,
          ),
        ),
      ),
      body: Column(
        children: [
          const OfflineBanner(),
          Expanded(
            child: BlocBuilder<SearchCubit, SearchState>(
              builder: (context, state) => switch (state.status) {
                SearchStatus.idle => const _Message(
                  icon: Icons.search,
                  text: 'Escribe para buscar productos',
                ),
                SearchStatus.loading => const ProductGridSkeleton(),
                SearchStatus.failure => ErrorView(
                  failure: state.failure!,
                  onRetry: cubit.retry,
                ),
                SearchStatus.success when state.results.isEmpty => _Message(
                  icon: Icons.search_off,
                  text: 'Sin resultados para "${state.query}"',
                ),
                SearchStatus.success => CustomScrollView(
                  slivers: [
                    ProductSliverGrid(
                      products: state.results,
                      onTap: (product) => unawaited(
                        ProductDetailRoute(id: product.id).push(context),
                      ),
                    ),
                  ],
                ),
              },
            ),
          ),
        ],
      ),
    );
  }
}

class _Message extends StatelessWidget {
  const _Message({required this.icon, required this.text});

  final IconData icon;
  final String text;

  @override
  Widget build(BuildContext context) {
    final color = Theme.of(context).colorScheme.outline;
    return Center(
      child: Column(
        mainAxisSize: MainAxisSize.min,
        children: [
          Icon(icon, size: 56, color: color),
          const SizedBox(height: 12),
          Text(text, style: TextStyle(color: color)),
        ],
      ),
    );
  }
}
