import 'dart:async';

import 'package:flutter/material.dart';
import 'package:flutter_bloc/flutter_bloc.dart';
import 'package:intercommerce/core/presentation/widgets/app_network_image.dart';
import 'package:intercommerce/core/utils/money.dart';
import 'package:intercommerce/features/cart/domain/entities/cart_item.dart';
import 'package:intercommerce/features/cart/presentation/cubit/cart_cubit.dart';
import 'package:intercommerce/features/cart/presentation/widgets/quantity_stepper.dart';

class CartItemTile extends StatelessWidget {
  const CartItemTile({required this.item, super.key});

  final CartItem item;

  @override
  Widget build(BuildContext context) {
    final cubit = context.read<CartCubit>();
    final theme = Theme.of(context);
    final unitPrice =
        (item.unitPriceCents * (1 - item.discountPercentage / 100)).round();

    return Dismissible(
      key: ValueKey(item.productId),
      direction: DismissDirection.endToStart,
      onDismissed: (_) => unawaited(cubit.remove(item.productId)),
      background: ColoredBox(
        color: theme.colorScheme.errorContainer,
        child: Align(
          alignment: Alignment.centerRight,
          child: Padding(
            padding: const EdgeInsets.only(right: 24),
            child: Icon(
              Icons.delete,
              color: theme.colorScheme.onErrorContainer,
            ),
          ),
        ),
      ),
      child: Padding(
        padding: const EdgeInsets.symmetric(horizontal: 16, vertical: 10),
        child: Row(
          children: [
            ClipRRect(
              borderRadius: BorderRadius.circular(8),
              child: SizedBox.square(
                dimension: 64,
                child: AppNetworkImage(url: item.thumbnail),
              ),
            ),
            const SizedBox(width: 12),
            Expanded(
              child: Column(
                crossAxisAlignment: CrossAxisAlignment.start,
                children: [
                  Text(
                    item.title,
                    maxLines: 2,
                    overflow: TextOverflow.ellipsis,
                    style: theme.textTheme.titleSmall,
                  ),
                  const SizedBox(height: 4),
                  Text(
                    formatCents(unitPrice),
                    style: theme.textTheme.bodyMedium?.copyWith(
                      color: theme.colorScheme.primary,
                    ),
                  ),
                ],
              ),
            ),
            QuantityStepper(
              quantity: item.quantity,
              onDecrement: () => unawaited(cubit.decrement(item)),
              onIncrement: item.quantity < item.stock
                  ? () => unawaited(cubit.increment(item))
                  : null,
            ),
          ],
        ),
      ),
    );
  }
}
