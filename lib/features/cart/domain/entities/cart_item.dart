import 'package:freezed_annotation/freezed_annotation.dart';

part 'cart_item.freezed.dart';

@freezed
abstract class CartItem with _$CartItem {
  const factory CartItem({
    required int productId,
    required String title,
    required String thumbnail,
    required int unitPriceCents,
    required double discountPercentage,
    required int quantity,
    required int stock,
  }) = _CartItem;

  const CartItem._();

  int get unitDiscountCents =>
      (unitPriceCents * discountPercentage / 100).round();

  int get finalUnitPriceCents => unitPriceCents - unitDiscountCents;
}
