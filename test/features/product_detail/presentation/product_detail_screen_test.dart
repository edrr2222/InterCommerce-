import 'package:flutter/services.dart';
import 'package:flutter_test/flutter_test.dart';
import 'package:intercommerce/core/di/injection.dart';
import 'package:intercommerce/core/error/failures.dart';
import 'package:intercommerce/core/presentation/widgets/error_view.dart';
import 'package:intercommerce/features/product_detail/presentation/screens/product_detail_screen.dart';

import '../../../helpers/fixtures.dart';
import '../../../helpers/test_dependencies.dart';

void main() {
  tearDown(getIt.reset);

  Future<void> pumpDetail(WidgetTester tester) =>
      pumpScreen(tester, const ProductDetailScreen(productId: 1));

  testWidgets('muestra el detalle del producto', (tester) async {
    await setUpTestDependencies(
      productDetail: FakeProductDetailRepository(
        product: buildProduct(title: 'Mascara'),
      ),
    );

    await pumpDetail(tester);

    expect(find.text('Mascara'), findsOneWidget);
    expect(find.text('Disponible: 5 unidades'), findsOneWidget);
  });

  testWidgets('agregar al carrito vibra y confirma visualmente', (
    tester,
  ) async {
    await setUpTestDependencies(
      productDetail: FakeProductDetailRepository(product: buildProduct()),
    );
    final haptics = <String>[];
    tester.binding.defaultBinaryMessenger.setMockMethodCallHandler(
      SystemChannels.platform,
      (call) async {
        if (call.method == 'HapticFeedback.vibrate') {
          haptics.add(call.arguments as String);
        }
        return null;
      },
    );

    await pumpDetail(tester);
    await tester.tap(find.text('Agregar al carrito'));
    await tester.pump();

    expect(haptics, ['HapticFeedbackType.mediumImpact']);
    expect(find.text('Agregado al carrito'), findsOneWidget);

    await tester.pumpAndSettle(const Duration(seconds: 2));
    expect(find.text('Agregar al carrito'), findsOneWidget);
  });

  testWidgets('producto inexistente muestra el error', (tester) async {
    await setUpTestDependencies(
      productDetail: FakeProductDetailRepository(
        failure: const NotFoundFailure(),
      ),
    );

    await pumpDetail(tester);

    expect(find.byType(ErrorView), findsOneWidget);
    expect(find.text('El recurso solicitado no existe'), findsOneWidget);
  });

  testWidgets('agregar suma al contador del carrito', (tester) async {
    final cart = FakeCartRepository();
    await setUpTestDependencies(
      productDetail: FakeProductDetailRepository(product: buildProduct()),
      cart: cart,
    );

    await pumpDetail(tester);
    await tester.tap(find.text('Agregar al carrito'));
    await tester.pumpAndSettle(const Duration(seconds: 2));

    expect(cart.items.single.quantity, 1);
    expect(find.text('1'), findsOneWidget);
  });

  testWidgets('al llegar al stock avisa y no agrega', (tester) async {
    await setUpTestDependencies(
      productDetail: FakeProductDetailRepository(product: buildProduct()),
      cart: FakeCartRepository([buildCartItem(quantity: 5, stock: 5)]),
    );

    await pumpDetail(tester);
    await tester.tap(find.text('Agregar al carrito'));
    await tester.pump();

    expect(find.text('Alcanzaste el stock disponible'), findsOneWidget);
    expect(find.text('Agregado al carrito'), findsNothing);
  });
}
