import 'package:drift/native.dart';
import 'package:flutter_test/flutter_test.dart';
import 'package:intercommerce/core/database/app_database.dart';
import 'package:intercommerce/features/cart/data/repositories/cart_repository_impl.dart';

import '../../../helpers/fixtures.dart';

void main() {
  late AppDatabase db;
  late CartRepositoryImpl repository;

  setUp(() {
    db = AppDatabase(NativeDatabase.memory());
    repository = CartRepositoryImpl(db);
  });

  tearDown(() => db.close());

  test('guarda y emite los productos del carrito', () async {
    await repository.saveItem(buildCartItem(quantity: 2));
    await repository.saveItem(buildCartItem(productId: 2));

    final items = await repository.watchItems().first;

    expect(items.map((i) => i.productId), [1, 2]);
    expect(items.first.quantity, 2);
  });

  test('guardar el mismo producto actualiza su cantidad', () async {
    await repository.saveItem(buildCartItem());
    await repository.saveItem(buildCartItem(quantity: 4));

    expect((await repository.findItem(1))?.quantity, 4);
    expect(await repository.watchItems().first, hasLength(1));
  });

  test('elimina un producto y vacía el carrito', () async {
    await repository.saveItem(buildCartItem());
    await repository.saveItem(buildCartItem(productId: 2));

    await repository.removeItem(1);
    expect((await repository.watchItems().first).single.productId, 2);

    await repository.clear();
    expect(await repository.watchItems().first, isEmpty);
  });
}
