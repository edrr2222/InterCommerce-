import 'package:flutter/material.dart';
import 'package:intercommerce/core/utils/money.dart';
import 'package:intercommerce/features/catalog/domain/entities/product.dart';

class ProductInfo extends StatelessWidget {
  const ProductInfo({required this.product, super.key});

  final Product product;

  @override
  Widget build(BuildContext context) {
    final theme = Theme.of(context);
    final colors = theme.colorScheme;
    final inStock = product.stock > 0;

    return Padding(
      padding: const EdgeInsets.fromLTRB(16, 20, 16, 24),
      child: Column(
        crossAxisAlignment: CrossAxisAlignment.start,
        children: [
          if (product.brand != null)
            Text(
              product.brand!.toUpperCase(),
              style: theme.textTheme.labelMedium?.copyWith(
                color: colors.primary,
                letterSpacing: 1.2,
              ),
            ),
          const SizedBox(height: 4),
          Text(product.title, style: theme.textTheme.headlineSmall),
          const SizedBox(height: 8),
          Row(
            children: [
              const Icon(Icons.star_rounded, color: Colors.amber, size: 20),
              const SizedBox(width: 4),
              Text(
                product.rating.toStringAsFixed(1),
                style: theme.textTheme.bodyMedium,
              ),
              const SizedBox(width: 12),
              Chip(
                label: Text(product.category),
                visualDensity: VisualDensity.compact,
              ),
            ],
          ),
          const SizedBox(height: 16),
          Row(
            crossAxisAlignment: CrossAxisAlignment.end,
            children: [
              Text(
                formatCents(product.finalPriceCents),
                style: theme.textTheme.headlineMedium?.copyWith(
                  color: colors.primary,
                  fontWeight: FontWeight.bold,
                ),
              ),
              if (product.hasDiscount) ...[
                const SizedBox(width: 8),
                Text(
                  formatCents(product.priceCents),
                  style: theme.textTheme.titleMedium?.copyWith(
                    decoration: TextDecoration.lineThrough,
                    color: colors.outline,
                  ),
                ),
                const SizedBox(width: 8),
                Text(
                  '-${product.discountPercentage.round()}%',
                  style: theme.textTheme.titleMedium?.copyWith(
                    color: colors.tertiary,
                    fontWeight: FontWeight.bold,
                  ),
                ),
              ],
            ],
          ),
          const SizedBox(height: 8),
          Text(
            inStock ? 'Disponible: ${product.stock} unidades' : 'Agotado',
            style: TextStyle(color: inStock ? colors.secondary : colors.error),
          ),
          const SizedBox(height: 20),
          Text('Descripción', style: theme.textTheme.titleMedium),
          const SizedBox(height: 6),
          Text(product.description, style: theme.textTheme.bodyLarge),
        ],
      ),
    );
  }
}
