import 'dart:async';

import 'package:flutter_bloc/flutter_bloc.dart';
import 'package:injectable/injectable.dart';
import 'package:intercommerce/core/utils/result.dart';
import 'package:intercommerce/features/product_detail/domain/usecases/refresh_product.dart';
import 'package:intercommerce/features/product_detail/domain/usecases/watch_product.dart';
import 'package:intercommerce/features/product_detail/presentation/cubit/product_detail_state.dart';

@injectable
class ProductDetailCubit extends Cubit<ProductDetailState> {
  ProductDetailCubit(this._watchProduct, this._refreshProduct)
    : super(const ProductDetailState());

  final WatchProduct _watchProduct;
  final RefreshProduct _refreshProduct;
  StreamSubscription<void>? _subscription;
  int? _productId;

  /// Muestra al instante la copia local y la actualiza desde la API.
  Future<void> load(int id) async {
    _productId = id;
    _subscription ??= _watchProduct(id).listen((product) {
      if (product != null) emit(state.copyWith(product: product));
    });
    await refresh();
  }

  Future<void> refresh() async {
    final id = _productId;
    if (id == null || state.isLoading) return;

    emit(state.copyWith(isLoading: true, failure: null));
    final result = await _refreshProduct(id);
    if (isClosed) return;

    emit(switch (result) {
      Ok() => state.copyWith(isLoading: false),
      Err(:final failure) => state.copyWith(isLoading: false, failure: failure),
    });
  }

  @override
  Future<void> close() async {
    await _subscription?.cancel();
    return super.close();
  }
}
