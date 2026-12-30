import 'package:freezed_annotation/freezed_annotation.dart';

part 'cart_summary.freezed.dart';

@freezed
abstract class CartSummary with _$CartSummary {
  const factory CartSummary({
    required int itemCount,
    required int subtotalCents,
    required int discountCents,
    required int taxCents,
    required int totalCents,
  }) = _CartSummary;

  static const empty = CartSummary(
    itemCount: 0,
    subtotalCents: 0,
    discountCents: 0,
    taxCents: 0,
    totalCents: 0,
  );
}
