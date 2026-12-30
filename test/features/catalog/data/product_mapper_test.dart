import 'package:flutter_test/flutter_test.dart';
import 'package:intercommerce/features/catalog/data/dtos/product_dto.dart';
import 'package:intercommerce/features/catalog/data/mappers/product_mapper.dart';

import '../../../helpers/fixtures.dart';

void main() {
  test('convierte el precio de la API a centavos sin errores de redondeo', () {
    expect(buildProductDto(price: 9.99).toEntity().priceCents, 999);
    expect(buildProductDto(price: 0.29).toEntity().priceCents, 29);
  });

  test('aplica valores por defecto cuando faltan campos opcionales', () {
    final dto = ProductDto.fromJson({'id': 7, 'title': 'X', 'price': 1});

    final product = dto.toEntity();

    expect(product.images, isEmpty);
    expect(product.brand, isNull);
    expect(product.priceCents, 100);
  });
}
