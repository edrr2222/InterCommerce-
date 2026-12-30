import 'package:drift/drift.dart';
import 'package:intercommerce/core/database/converters.dart';

@DataClassName('ProductRow')
class ProductsTable extends Table {
  @override
  String get tableName => 'products';

  IntColumn get id => integer()();
  TextColumn get title => text()();
  TextColumn get description => text()();
  TextColumn get category => text()();
  IntColumn get priceCents => integer()();
  RealColumn get discountPercentage => real()();
  RealColumn get rating => real()();
  IntColumn get stock => integer()();
  TextColumn get thumbnail => text()();
  TextColumn get images => text().map(const StringListConverter())();
  TextColumn get brand => text().nullable()();
  IntColumn get catalogPosition => integer().nullable()();
  DateTimeColumn get updatedAt => dateTime()();

  @override
  Set<Column<Object>> get primaryKey => {id};
}
