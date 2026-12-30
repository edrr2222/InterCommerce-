import 'package:freezed_annotation/freezed_annotation.dart';
import 'package:intercommerce/core/error/failures.dart';
import 'package:intercommerce/features/catalog/domain/entities/product.dart';

part 'product_detail_state.freezed.dart';

@freezed
abstract class ProductDetailState with _$ProductDetailState {
  const factory ProductDetailState({
    Product? product,
    @Default(false) bool isLoading,
    Failure? failure,
  }) = _ProductDetailState;

  const ProductDetailState._();

  bool get showLoader => product == null && isLoading;

  bool get showError => product == null && !isLoading && failure != null;
}
