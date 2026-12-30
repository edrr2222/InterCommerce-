import 'package:flutter_test/flutter_test.dart';
import 'package:intercommerce/app/app.dart';

void main() {
  testWidgets('la app arranca y muestra el nombre', (tester) async {
    await tester.pumpWidget(const InterCommerceApp());

    expect(find.text('InterCommerce'), findsOneWidget);
  });
}
