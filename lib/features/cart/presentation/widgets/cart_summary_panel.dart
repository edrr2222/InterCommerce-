import 'package:flutter/material.dart';
import 'package:intercommerce/core/utils/money.dart';
import 'package:intercommerce/features/cart/domain/cart_pricing_calculator.dart';
import 'package:intercommerce/features/cart/domain/entities/cart_summary.dart';

class CartSummaryPanel extends StatelessWidget {
  const CartSummaryPanel({required this.summary, super.key});

  final CartSummary summary;

  @override
  Widget build(BuildContext context) {
    final theme = Theme.of(context);
    final taxLabel =
        'IVA (${(CartPricingCalculator.defaultTaxRate * 100).round()}%)';

    return Material(
      elevation: 8,
      color: theme.colorScheme.surfaceContainer,
      child: SafeArea(
        top: false,
        child: Padding(
          padding: const EdgeInsets.fromLTRB(20, 16, 20, 16),
          child: Column(
            mainAxisSize: MainAxisSize.min,
            children: [
              _Row('Subtotal (${summary.itemCount})', summary.subtotalCents),
              if (summary.discountCents > 0)
                _Row('Descuentos', -summary.discountCents),
              _Row(taxLabel, summary.taxCents),
              const Divider(height: 20),
              _Row('Total', summary.totalCents, emphasized: true),
            ],
          ),
        ),
      ),
    );
  }
}

class _Row extends StatelessWidget {
  const _Row(this.label, this.cents, {this.emphasized = false});

  final String label;
  final int cents;
  final bool emphasized;

  @override
  Widget build(BuildContext context) {
    final textTheme = Theme.of(context).textTheme;
    final style = emphasized ? textTheme.titleLarge : textTheme.bodyLarge;
    final amount = cents < 0 ? '-${formatCents(-cents)}' : formatCents(cents);

    return Padding(
      padding: const EdgeInsets.symmetric(vertical: 3),
      child: Row(
        mainAxisAlignment: MainAxisAlignment.spaceBetween,
        children: [
          Text(label, style: style),
          Text(amount, style: style),
        ],
      ),
    );
  }
}
