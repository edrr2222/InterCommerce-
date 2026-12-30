import 'package:flutter_test/flutter_test.dart';
import 'package:intercommerce/core/error/failures.dart';
import 'package:intercommerce/core/utils/result.dart';
import 'package:intercommerce/features/cart/domain/entities/cart_item.dart';
import 'package:intercommerce/features/cart/domain/repositories/cart_repository.dart';
import 'package:intercommerce/features/cart/domain/usecases/add_to_cart.dart';
import 'package:intercommerce/features/cart/domain/usecases/update_cart_quantity.dart';
import 'package:mocktail/mocktail.dart';

import '../../../helpers/fixtures.dart';

class _MockCartRepository extends Mock implements CartRepository {}

void main() {
  late _MockCartRepository repository;

  setUpAll(() => registerFallbackValue(buildCartItem()));

  setUp(() {
    repository = _MockCartRepository();
    when(() => repository.saveItem(any())).thenAnswer((_) async {});
    when(() => repository.removeItem(any())).thenAnswer((_) async {});
  });

  group('AddToCart', () {
    test('agrega un producto nuevo con cantidad 1', () async {
      when(() => repository.findItem(1)).thenAnswer((_) async => null);

      final result = await AddToCart(repository)(buildProduct());

      expect(result, isA<Ok<void>>());
      final saved =
          verify(() => repository.saveItem(captureAny())).captured.single
              as CartItem;
      expect(saved.quantity, 1);
      expect(saved.unitPriceCents, 1000);
    });

    test('incrementa la cantidad y conserva el precio original', () async {
      when(() => repository.findItem(1)).thenAnswer(
        (_) async => buildCartItem(price: 800, quantity: 2),
      );

      await AddToCart(repository)(buildProduct());

      final saved =
          verify(() => repository.saveItem(captureAny())).captured.single
              as CartItem;
      expect(saved.quantity, 3);
      expect(saved.unitPriceCents, 800);
    });

    test('no supera el stock disponible', () async {
      when(() => repository.findItem(1)).thenAnswer(
        (_) async => buildCartItem(quantity: 5),
      );

      final result = await AddToCart(repository)(buildProduct());

      expect((result as Err).failure, isA<StockLimitFailure>());
      verifyNever(() => repository.saveItem(any()));
    });
  });

  group('UpdateCartQuantity', () {
    test('cantidad cero elimina el producto', () async {
      await UpdateCartQuantity(repository)(buildCartItem(), 0);

      verify(() => repository.removeItem(1)).called(1);
    });

    test('rechaza cantidades mayores al stock', () async {
      final result = await UpdateCartQuantity(repository)(
        buildCartItem(stock: 2),
        3,
      );

      expect((result as Err).failure, isA<StockLimitFailure>());
    });
  });
}
