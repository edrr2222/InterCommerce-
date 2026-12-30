import 'package:drift/drift.dart';

@DataClassName('CartItemRow')
class CartItemsTable extends Table {
  @override
  String get tableName => 'cart_items';

  IntColumn get productId => integer()();
  TextColumn get title => text()();
  TextColumn get thumbnail => text()();
  IntColumn get unitPriceCents => integer()();
  RealColumn get discountPercentage => real()();
  IntColumn get quantity => integer()();
  IntColumn get stock => integer()();
  DateTimeColumn get addedAt => dateTime().withDefault(currentDateAndTime)();

  @override
  Set<Column<Object>> get primaryKey => {productId};
}
