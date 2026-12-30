import 'package:drift/native.dart';
import 'package:flutter_test/flutter_test.dart';
import 'package:intercommerce/core/database/app_database.dart';

import '../../helpers/fixtures.dart';

void main() {
  test('migrar de la versión 1 crea la tabla del carrito', () async {
    final db = AppDatabase(
      NativeDatabase.memory(
        setup: (raw) {
          raw
            ..execute('CREATE TABLE products (id INTEGER PRIMARY KEY)')
            ..userVersion = 1;
        },
      ),
    );
    addTearDown(db.close);

    await db.cartDao.upsert(
      CartItemsTableCompanion.insert(
        title: buildCartItem().title,
        thumbnail: '',
        unitPriceCents: 100,
        discountPercentage: 0,
        quantity: 1,
        stock: 1,
      ),
    );

    expect(await db.cartDao.watchAll().first, hasLength(1));
  });
}
