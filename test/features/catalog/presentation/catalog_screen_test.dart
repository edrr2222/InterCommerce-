import 'package:flutter_test/flutter_test.dart';
import 'package:intercommerce/core/di/injection.dart';
import 'package:intercommerce/core/error/failures.dart';
import 'package:intercommerce/core/presentation/widgets/error_view.dart';
import 'package:intercommerce/features/catalog/presentation/screens/catalog_screen.dart';

import '../../../helpers/fixtures.dart';
import '../../../helpers/test_dependencies.dart';

void main() {
  tearDown(getIt.reset);

  Future<void> pumpCatalog(WidgetTester tester) =>
      pumpScreen(tester, const CatalogScreen());

  testWidgets('muestra los productos del catálogo', (tester) async {
    await setUpTestDependencies(
      catalog: FakeCatalogRepository(
        products: [
          buildProduct(title: 'Mascara'),
          buildProduct(id: 2, title: 'Perfume'),
        ],
      ),
    );

    await pumpCatalog(tester);

    expect(find.text('Mascara'), findsOneWidget);
    expect(find.text('Perfume'), findsOneWidget);
  });

  testWidgets('sin conexión ni caché muestra error con reintentar', (
    tester,
  ) async {
    await setUpTestDependencies(
      catalog: FakeCatalogRepository(failure: const ConnectionFailure()),
      network: FakeNetworkInfo(connected: false),
    );

    await pumpCatalog(tester);

    expect(find.byType(ErrorView), findsOneWidget);
    expect(find.text('Reintentar'), findsOneWidget);
  });

  testWidgets('sin conexión con caché muestra el aviso y los productos', (
    tester,
  ) async {
    await setUpTestDependencies(
      catalog: FakeCatalogRepository(
        products: [buildProduct(title: 'Mascara')],
        failure: const ConnectionFailure(),
      ),
      network: FakeNetworkInfo(connected: false),
    );

    await pumpCatalog(tester);

    expect(find.text('Mascara'), findsOneWidget);
    expect(
      find.text('Sin conexión · mostrando productos guardados'),
      findsOneWidget,
    );
  });
}
