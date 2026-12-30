import 'package:flutter_test/flutter_test.dart';
import 'package:intercommerce/app/app.dart';
import 'package:intercommerce/core/di/injection.dart';

import '../helpers/test_dependencies.dart';

void main() {
  setUp(setUpTestDependencies);
  tearDown(getIt.reset);

  testWidgets('la app arranca en el catálogo', (tester) async {
    await tester.pumpWidget(const InterCommerceApp());
    await tester.pumpAndSettle();

    expect(find.text('InterCommerce'), findsOneWidget);
  });
}
