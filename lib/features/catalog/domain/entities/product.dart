import 'package:freezed_annotation/freezed_annotation.dart';

part 'product.freezed.dart';

/// Entidad pura de negocio. Los precios se guardan en centavos para evitar
/// errores de redondeo con `double` en totales, impuestos y descuentos.
@freezed
abstract class Product with _$Product {
  const factory Product({
    required int id,
    required String title,
    required String description,
    required String category,
    required int priceCents,
    required double discountPercentage,
    required double rating,
    required int stock,
    required String thumbnail,
    required List<String> images,
    String? brand,
  }) = _Product;

  const Product._();

  int get finalPriceCents =>
      priceCents - (priceCents * discountPercentage / 100).round();

  bool get hasDiscount => discountPercentage > 0;
}
