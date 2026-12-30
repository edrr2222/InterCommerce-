import 'dart:async';

import 'package:flutter_bloc/flutter_bloc.dart';
import 'package:injectable/injectable.dart';
import 'package:intercommerce/core/utils/result.dart';
import 'package:intercommerce/features/catalog/domain/usecases/search_products.dart';
import 'package:intercommerce/features/catalog/presentation/cubit/search_state.dart';

@injectable
class SearchCubit extends Cubit<SearchState> {
  SearchCubit(
    this._searchProducts, {
    @ignoreParam this.debounce = const Duration(milliseconds: 400),
  }) : super(const SearchState());

  final SearchProducts _searchProducts;
  final Duration debounce;
  Timer? _timer;

  void queryChanged(String query) {
    _timer?.cancel();
    if (query.trim().isEmpty) {
      emit(const SearchState());
      return;
    }
    emit(state.copyWith(query: query));
    _timer = Timer(debounce, () => _search(query));
  }

  Future<void> retry() => _search(state.query);

  Future<void> _search(String query) async {
    emit(state.copyWith(status: SearchStatus.loading, failure: null));
    final result = await _searchProducts(query);
    if (isClosed || state.query != query) return;

    emit(switch (result) {
      Ok(:final data) => state.copyWith(
        status: SearchStatus.success,
        results: data,
      ),
      Err(:final failure) => state.copyWith(
        status: SearchStatus.failure,
        failure: failure,
      ),
    });
  }

  @override
  Future<void> close() {
    _timer?.cancel();
    return super.close();
  }
}
