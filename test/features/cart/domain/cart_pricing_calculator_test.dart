import 'package:flutter_test/flutter_test.dart';
import 'package:intercommerce/features/cart/domain/cart_pricing_calculator.dart';
import 'package:intercommerce/features/cart/domain/entities/cart_summary.dart';

import '../../../helpers/fixtures.dart';

void main() {
  const calculator = CartPricingCalculator();

  test('un carrito vacío da todo en cero', () {
    expect(calculator.calculate([]), CartSummary.empty);
  });

  test('suma subtotal por cantidad y aplica 16% de impuesto', () {
    final summary = calculator.calculate([
      buildCartItem(quantity: 2),
      buildCartItem(productId: 2, price: 500),
    ]);

    expect(summary.itemCount, 3);
    expect(summary.subtotalCents, 2500);
    expect(summary.discountCents, 0);
    expect(summary.taxCents, 400);
    expect(summary.totalCents, 2900);
  });

  test('el impuesto se calcula sobre el subtotal con descuento', () {
    final summary = calculator.calculate([
      buildCartItem(quantity: 2, discount: 10),
    ]);

    expect(summary.subtotalCents, 2000);
    expect(summary.discountCents, 200);
    expect(summary.taxCents, 288);
    expect(summary.totalCents, 2088);
  });

  test('el total coincide con el precio unitario que ve el usuario', () {
    final summary = calculator.calculate([
      buildCartItem(price: 999, discount: 10.48),
      buildCartItem(productId: 2, price: 1999, discount: 5.5, quantity: 3),
    ]);

    expect(summary.discountCents, 105 + 110 * 3);
    expect(
      summary.subtotalCents - summary.discountCents,
      894 + 1889 * 3,
    );
    expect(
      summary.totalCents,
      summary.subtotalCents - summary.discountCents + summary.taxCents,
    );
  });

  test('la tasa de impuesto es configurable', () {
    const noTax = CartPricingCalculator(taxRate: 0);

    expect(noTax.calculate([buildCartItem()]).totalCents, 1000);
  });
}
