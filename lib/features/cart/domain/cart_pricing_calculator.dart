import 'package:injectable/injectable.dart';
import 'package:intercommerce/features/cart/domain/entities/cart_item.dart';
import 'package:intercommerce/features/cart/domain/entities/cart_summary.dart';

/// Lógica de negocio pura: sin Flutter, sin base de datos y en centavos.
/// El descuento se redondea por unidad (igual que el precio que ve el
/// usuario) y el impuesto se aplica sobre el subtotal ya descontado.
@injectable
class CartPricingCalculator {
  const CartPricingCalculator({@ignoreParam this.taxRate = defaultTaxRate});

  static const defaultTaxRate = 0.16;

  final double taxRate;

  CartSummary calculate(List<CartItem> items) {
    var itemCount = 0;
    var subtotal = 0;
    var discount = 0;

    for (final item in items) {
      final lineTotal = item.unitPriceCents * item.quantity;
      itemCount += item.quantity;
      subtotal += lineTotal;
      discount += item.unitDiscountCents * item.quantity;
    }

    final taxable = subtotal - discount;
    final tax = (taxable * taxRate).round();

    return CartSummary(
      itemCount: itemCount,
      subtotalCents: subtotal,
      discountCents: discount,
      taxCents: tax,
      totalCents: taxable + tax,
    );
  }
}
