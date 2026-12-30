import 'package:freezed_annotation/freezed_annotation.dart';
import 'package:intercommerce/core/error/failures.dart';
import 'package:intercommerce/features/catalog/domain/entities/product.dart';

part 'search_state.freezed.dart';

enum SearchStatus { idle, loading, success, failure }

@freezed
abstract class SearchState with _$SearchState {
  const factory SearchState({
    @Default('') String query,
    @Default(SearchStatus.idle) SearchStatus status,
    @Default([]) List<Product> results,
    Failure? failure,
  }) = _SearchState;
}
