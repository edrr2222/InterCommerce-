import 'package:flutter/material.dart';
import 'package:flutter_test/flutter_test.dart';
import 'package:intercommerce/core/di/injection.dart';
import 'package:intercommerce/features/cart/presentation/screens/cart_screen.dart';

import '../../../helpers/fixtures.dart';
import '../../../helpers/test_dependencies.dart';

void main() {
  tearDown(getIt.reset);

  testWidgets('carrito vacío muestra el mensaje', (tester) async {
    await setUpTestDependencies();

    await pumpScreen(tester, const CartScreen());

    expect(find.text('Tu carrito está vacío'), findsOneWidget);
  });

  testWidgets('muestra los productos y el resumen calculado', (tester) async {
    await setUpTestDependencies(
      cart: FakeCartRepository([buildCartItem(quantity: 2, discount: 10)]),
    );

    await pumpScreen(tester, const CartScreen());

    expect(find.text('Producto 1'), findsOneWidget);
    expect(find.text('Subtotal (2)'), findsOneWidget);
    expect(find.text(r'$20.00'), findsOneWidget);
    expect(find.text(r'-$2.00'), findsOneWidget);
    expect(find.text(r'$2.88'), findsOneWidget);
    expect(find.text(r'$20.88'), findsOneWidget);
  });

  testWidgets('los botones cambian la cantidad y quitan el producto', (
    tester,
  ) async {
    final cart = FakeCartRepository([buildCartItem()]);
    await setUpTestDependencies(cart: cart);
    await pumpScreen(tester, const CartScreen());

    await tester.tap(find.byTooltip('Agregar uno'));
    await tester.pumpAndSettle();
    expect(cart.items.single.quantity, 2);

    await tester.tap(find.byTooltip('Quitar uno'));
    await tester.pumpAndSettle();
    await tester.tap(find.byIcon(Icons.delete_outline));
    await tester.pumpAndSettle();

    expect(cart.items, isEmpty);
    expect(find.text('Tu carrito está vacío'), findsOneWidget);
  });
}
