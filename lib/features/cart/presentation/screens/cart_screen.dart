import 'dart:async';

import 'package:flutter/material.dart';
import 'package:flutter_bloc/flutter_bloc.dart';
import 'package:intercommerce/features/cart/domain/entities/cart.dart';
import 'package:intercommerce/features/cart/presentation/cubit/cart_cubit.dart';
import 'package:intercommerce/features/cart/presentation/widgets/cart_item_tile.dart';
import 'package:intercommerce/features/cart/presentation/widgets/cart_summary_panel.dart';

class CartScreen extends StatelessWidget {
  const CartScreen({super.key});

  @override
  Widget build(BuildContext context) {
    return BlocBuilder<CartCubit, Cart>(
      builder: (context, cart) {
        return Scaffold(
          appBar: AppBar(
            title: const Text('Carrito'),
            actions: [
              if (!cart.isEmpty)
                IconButton(
                  tooltip: 'Vaciar carrito',
                  icon: const Icon(Icons.delete_sweep_outlined),
                  onPressed: () => unawaited(_confirmClear(context)),
                ),
            ],
          ),
          body: cart.isEmpty
              ? const _EmptyCart()
              : ListView.separated(
                  itemCount: cart.items.length,
                  separatorBuilder: (_, _) => const Divider(height: 1),
                  itemBuilder: (_, index) =>
                      CartItemTile(item: cart.items[index]),
                ),
          bottomNavigationBar: cart.isEmpty
              ? null
              : CartSummaryPanel(summary: cart.summary),
        );
      },
    );
  }

  Future<void> _confirmClear(BuildContext context) async {
    final cubit = context.read<CartCubit>();
    final confirmed = await showDialog<bool>(
      context: context,
      builder: (context) => AlertDialog(
        title: const Text('¿Vaciar el carrito?'),
        actions: [
          TextButton(
            onPressed: () => Navigator.pop(context, false),
            child: const Text('Cancelar'),
          ),
          FilledButton(
            onPressed: () => Navigator.pop(context, true),
            child: const Text('Vaciar'),
          ),
        ],
      ),
    );
    if (confirmed ?? false) await cubit.clear();
  }
}

class _EmptyCart extends StatelessWidget {
  const _EmptyCart();

  @override
  Widget build(BuildContext context) {
    final color = Theme.of(context).colorScheme.outline;
    return Center(
      child: Column(
        mainAxisSize: MainAxisSize.min,
        children: [
          Icon(Icons.shopping_cart_outlined, size: 64, color: color),
          const SizedBox(height: 12),
          Text('Tu carrito está vacío', style: TextStyle(color: color)),
        ],
      ),
    );
  }
}
