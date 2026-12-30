import 'dart:async';

import 'package:flutter_bloc/flutter_bloc.dart';
import 'package:injectable/injectable.dart';
import 'package:intercommerce/core/utils/result.dart';
import 'package:intercommerce/features/catalog/domain/entities/pagination.dart';
import 'package:intercommerce/features/catalog/domain/usecases/fetch_catalog_page.dart';
import 'package:intercommerce/features/catalog/domain/usecases/watch_catalog.dart';
import 'package:intercommerce/features/catalog/presentation/cubit/catalog_state.dart';

@injectable
class CatalogCubit extends Cubit<CatalogState> {
  CatalogCubit(this._watchCatalog, this._fetchPage)
    : super(const CatalogState());

  final WatchCatalog _watchCatalog;
  final FetchCatalogPage _fetchPage;
  StreamSubscription<void>? _subscription;

  Future<void> start() async {
    _subscription ??= _watchCatalog().listen(
      (products) => emit(state.copyWith(products: products)),
    );
    await refresh();
  }

  Future<void> refresh() async {
    if (state.isLoading) return;
    emit(state.copyWith(isLoading: true, failure: null));
    final result = await _fetchPage(skip: 0);
    _apply(result, state.copyWith(isLoading: false));
  }

  Future<void> loadNextPage() async {
    final blocked =
        state.isLoading ||
        state.isLoadingMore ||
        !state.hasMore ||
        state.failure != null;
    if (blocked) return;

    emit(state.copyWith(isLoadingMore: true));
    final result = await _fetchPage(skip: state.products.length);
    _apply(result, state.copyWith(isLoadingMore: false));
  }

  Future<void> retry() {
    emit(state.copyWith(failure: null));
    return state.products.isEmpty ? refresh() : loadNextPage();
  }

  void _apply(Result<Pagination> result, CatalogState base) {
    if (isClosed) return;
    emit(switch (result) {
      Ok(:final data) => base.copyWith(hasMore: data.hasMore),
      Err(:final failure) => base.copyWith(failure: failure),
    });
  }

  @override
  Future<void> close() async {
    await _subscription?.cancel();
    return super.close();
  }
}
