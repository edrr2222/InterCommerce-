import 'package:freezed_annotation/freezed_annotation.dart';
import 'package:intercommerce/core/error/failures.dart';
import 'package:intercommerce/features/catalog/domain/entities/product.dart';

part 'catalog_state.freezed.dart';

@freezed
abstract class CatalogState with _$CatalogState {
  const factory CatalogState({
    @Default([]) List<Product> products,
    @Default(false) bool isLoading,
    @Default(false) bool isLoadingMore,
    @Default(true) bool hasMore,
    Failure? failure,
  }) = _CatalogState;

  const CatalogState._();

  bool get showSkeleton => products.isEmpty && isLoading;

  bool get showError => products.isEmpty && !isLoading && failure != null;

  bool get isShowingCachedData => products.isNotEmpty && failure != null;
}
