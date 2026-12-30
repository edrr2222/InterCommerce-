import 'package:drift/drift.dart';
import 'package:drift_flutter/drift_flutter.dart';
import 'package:intercommerce/core/database/converters.dart';
import 'package:intercommerce/features/cart/data/datasources/cart_dao.dart';
import 'package:intercommerce/features/cart/data/datasources/cart_items_table.dart';
import 'package:intercommerce/features/catalog/data/datasources/products_dao.dart';
import 'package:intercommerce/features/catalog/data/datasources/products_table.dart';

part 'app_database.g.dart';

@DriftDatabase(
  tables: [ProductsTable, CartItemsTable],
  daos: [ProductsDao, CartDao],
)
class AppDatabase extends _$AppDatabase {
  AppDatabase([QueryExecutor? executor]) : super(executor ?? _open());

  @override
  int get schemaVersion => 2;

  @override
  MigrationStrategy get migration => MigrationStrategy(
    onUpgrade: (m, from, to) async {
      if (from < 2) await m.createTable(cartItemsTable);
    },
  );

  // drift_flutter abre SQLite en un isolate de fondo: las consultas no
  // bloquean el hilo de la UI (equivalente a Dispatchers.IO en Kotlin).
  static QueryExecutor _open() => driftDatabase(name: 'intercommerce');
}
