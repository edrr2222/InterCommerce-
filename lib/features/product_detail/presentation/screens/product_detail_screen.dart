import 'dart:async';

import 'package:flutter/material.dart';
import 'package:flutter_bloc/flutter_bloc.dart';
import 'package:intercommerce/core/di/injection.dart';
import 'package:intercommerce/core/presentation/widgets/error_view.dart';
import 'package:intercommerce/core/presentation/widgets/offline_banner.dart';
import 'package:intercommerce/features/cart/presentation/cubit/cart_cubit.dart';
import 'package:intercommerce/features/cart/presentation/widgets/cart_badge_button.dart';
import 'package:intercommerce/features/catalog/domain/entities/product.dart';
import 'package:intercommerce/features/catalog/presentation/widgets/product_card.dart';
import 'package:intercommerce/features/product_detail/presentation/cubit/product_detail_cubit.dart';
import 'package:intercommerce/features/product_detail/presentation/cubit/product_detail_state.dart';
import 'package:intercommerce/features/product_detail/presentation/widgets/add_to_cart_button.dart';
import 'package:intercommerce/features/product_detail/presentation/widgets/product_gallery.dart';
import 'package:intercommerce/features/product_detail/presentation/widgets/product_info.dart';

class ProductDetailScreen extends StatelessWidget {
  const ProductDetailScreen({required this.productId, super.key});

  final int productId;

  @override
  Widget build(BuildContext context) {
    return BlocProvider(
      create: (_) {
        final cubit = getIt<ProductDetailCubit>();
        unawaited(cubit.load(productId));
        return cubit;
      },
      child: const _ProductDetailView(),
    );
  }
}

class _ProductDetailView extends StatelessWidget {
  const _ProductDetailView();

  @override
  Widget build(BuildContext context) {
    return BlocBuilder<ProductDetailCubit, ProductDetailState>(
      builder: (context, state) {
        final product = state.product;
        if (product != null) return _ProductContent(product: product);

        return Scaffold(
          appBar: AppBar(),
          body: state.showError
              ? ErrorView(
                  failure: state.failure!,
                  onRetry: context.read<ProductDetailCubit>().refresh,
                )
              : const Center(child: CircularProgressIndicator()),
        );
      },
    );
  }
}

class _ProductContent extends StatelessWidget {
  const _ProductContent({required this.product});

  final Product product;

  Future<bool> _addToCart(BuildContext context) async {
    final messenger = ScaffoldMessenger.of(context);
    final failure = await context.read<CartCubit>().add(product);
    if (failure != null) {
      messenger
        ..hideCurrentSnackBar()
        ..showSnackBar(SnackBar(content: Text(failure.message)));
    }
    return failure == null;
  }

  @override
  Widget build(BuildContext context) {
    final images = product.images.isEmpty
        ? [product.thumbnail]
        : product.images;

    return Scaffold(
      body: CustomScrollView(
        slivers: [
          SliverAppBar(
            pinned: true,
            actions: const [CartBadgeButton()],
            expandedHeight: 360,
            flexibleSpace: FlexibleSpaceBar(
              background: ProductGallery(
                images: images,
                heroTag: productHeroTag(product.id),
              ),
            ),
          ),
          const SliverToBoxAdapter(child: OfflineBanner()),
          SliverToBoxAdapter(child: ProductInfo(product: product)),
        ],
      ),
      bottomNavigationBar: SafeArea(
        child: Padding(
          padding: const EdgeInsets.fromLTRB(16, 8, 16, 12),
          child: AddToCartButton(
            onPressed: product.stock > 0 ? () => _addToCart(context) : null,
          ),
        ),
      ),
    );
  }
}
