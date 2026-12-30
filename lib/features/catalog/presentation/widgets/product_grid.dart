import 'package:flutter/material.dart';
import 'package:intercommerce/features/catalog/domain/entities/product.dart';
import 'package:intercommerce/features/catalog/presentation/widgets/product_card.dart';
import 'package:skeletonizer/skeletonizer.dart';

const _gridDelegate = SliverGridDelegateWithMaxCrossAxisExtent(
  maxCrossAxisExtent: 220,
  childAspectRatio: 0.62,
  mainAxisSpacing: 12,
  crossAxisSpacing: 12,
);

class ProductSliverGrid extends StatelessWidget {
  const ProductSliverGrid({required this.products, this.onTap, super.key});

  final List<Product> products;
  final ValueChanged<Product>? onTap;

  static const _padding = 12.0;

  @override
  Widget build(BuildContext context) {
    return SliverLayoutBuilder(
      builder: (context, constraints) {
        if (constraints.crossAxisExtent <= _padding * 2) {
          return const SliverToBoxAdapter();
        }
        return _buildGrid();
      },
    );
  }

  Widget _buildGrid() {
    return SliverPadding(
      padding: const EdgeInsets.all(_padding),
      sliver: SliverGrid.builder(
        gridDelegate: _gridDelegate,
        itemCount: products.length,
        itemBuilder: (context, index) {
          final product = products[index];
          return ProductCard(
            key: ValueKey(product.id),
            product: product,
            onTap: onTap == null ? null : () => onTap!(product),
          );
        },
      ),
    );
  }
}

/// Esqueleto animado que se muestra mientras llega la primera página.
class ProductGridSkeleton extends StatelessWidget {
  const ProductGridSkeleton({super.key});

  static const _fake = Product(
    id: 0,
    title: 'Nombre de producto de ejemplo',
    description: '',
    category: '',
    priceCents: 99999,
    discountPercentage: 0,
    rating: 5,
    stock: 0,
    thumbnail: '',
    images: [],
  );

  @override
  Widget build(BuildContext context) {
    return Skeletonizer(
      child: CustomScrollView(
        physics: const NeverScrollableScrollPhysics(),
        slivers: [
          ProductSliverGrid(
            products: List.generate(8, (i) => _fake.copyWith(id: i)),
          ),
        ],
      ),
    );
  }
}
