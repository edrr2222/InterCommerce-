// GENERATED CODE - DO NOT MODIFY BY HAND
// dart format width=80

// **************************************************************************
// InjectableConfigGenerator
// **************************************************************************

// ignore_for_file: type=lint
// coverage:ignore-file

// ignore_for_file: no_leading_underscores_for_library_prefixes
import 'package:connectivity_plus/connectivity_plus.dart' as _i895;
import 'package:dio/dio.dart' as _i361;
import 'package:get_it/get_it.dart' as _i174;
import 'package:injectable/injectable.dart' as _i526;
import 'package:intercommerce/core/database/app_database.dart' as _i558;
import 'package:intercommerce/core/di/core_module.dart' as _i425;
import 'package:intercommerce/core/network/connectivity_cubit.dart' as _i285;
import 'package:intercommerce/core/network/network_info.dart' as _i620;
import 'package:intercommerce/features/cart/data/repositories/cart_repository_impl.dart'
    as _i325;
import 'package:intercommerce/features/cart/domain/cart_pricing_calculator.dart'
    as _i196;
import 'package:intercommerce/features/cart/domain/repositories/cart_repository.dart'
    as _i196;
import 'package:intercommerce/features/cart/domain/usecases/add_to_cart.dart'
    as _i77;
import 'package:intercommerce/features/cart/domain/usecases/clear_cart.dart'
    as _i875;
import 'package:intercommerce/features/cart/domain/usecases/remove_from_cart.dart'
    as _i437;
import 'package:intercommerce/features/cart/domain/usecases/update_cart_quantity.dart'
    as _i632;
import 'package:intercommerce/features/cart/domain/usecases/watch_cart.dart'
    as _i199;
import 'package:intercommerce/features/cart/presentation/cubit/cart_cubit.dart'
    as _i781;
import 'package:intercommerce/features/catalog/data/datasources/catalog_local_data_source.dart'
    as _i257;
import 'package:intercommerce/features/catalog/data/datasources/catalog_remote_data_source.dart'
    as _i1065;
import 'package:intercommerce/features/catalog/data/repositories/catalog_repository_impl.dart'
    as _i435;
import 'package:intercommerce/features/catalog/domain/repositories/catalog_repository.dart'
    as _i465;
import 'package:intercommerce/features/catalog/domain/usecases/fetch_catalog_page.dart'
    as _i729;
import 'package:intercommerce/features/catalog/domain/usecases/search_products.dart'
    as _i278;
import 'package:intercommerce/features/catalog/domain/usecases/watch_catalog.dart'
    as _i190;
import 'package:intercommerce/features/catalog/presentation/cubit/catalog_cubit.dart'
    as _i29;
import 'package:intercommerce/features/catalog/presentation/cubit/search_cubit.dart'
    as _i365;
import 'package:intercommerce/features/product_detail/data/datasources/product_detail_local_data_source.dart'
    as _i947;
import 'package:intercommerce/features/product_detail/data/datasources/product_detail_remote_data_source.dart'
    as _i538;
import 'package:intercommerce/features/product_detail/data/repositories/product_detail_repository_impl.dart'
    as _i1033;
import 'package:intercommerce/features/product_detail/domain/repositories/product_detail_repository.dart'
    as _i697;
import 'package:intercommerce/features/product_detail/domain/usecases/refresh_product.dart'
    as _i110;
import 'package:intercommerce/features/product_detail/domain/usecases/watch_product.dart'
    as _i69;
import 'package:intercommerce/features/product_detail/presentation/cubit/product_detail_cubit.dart'
    as _i120;

extension GetItInjectableX on _i174.GetIt {
  // initializes the registration of main-scope dependencies inside of GetIt
  _i174.GetIt init({
    String? environment,
    _i526.EnvironmentFilter? environmentFilter,
  }) {
    final gh = _i526.GetItHelper(this, environment, environmentFilter);
    final coreModule = _$CoreModule();
    gh.factory<_i196.CartPricingCalculator>(
      () => const _i196.CartPricingCalculator(),
    );
    gh.lazySingleton<_i361.Dio>(() => coreModule.dio);
    gh.lazySingleton<_i558.AppDatabase>(
      () => coreModule.database,
      dispose: _i425.closeDatabase,
    );
    gh.lazySingleton<_i895.Connectivity>(() => coreModule.connectivity);
    gh.lazySingleton<_i196.CartRepository>(
      () => _i325.CartRepositoryImpl(gh<_i558.AppDatabase>()),
    );
    gh.lazySingleton<_i620.NetworkInfo>(
      () => coreModule.networkInfo(gh<_i895.Connectivity>()),
    );
    gh.lazySingleton<_i538.ProductDetailRemoteDataSource>(
      () => _i538.ProductDetailRemoteDataSourceImpl(gh<_i361.Dio>()),
    );
    gh.lazySingleton<_i1065.CatalogRemoteDataSource>(
      () => _i1065.CatalogRemoteDataSourceImpl(gh<_i361.Dio>()),
    );
    gh.lazySingleton<_i947.ProductDetailLocalDataSource>(
      () => _i947.ProductDetailLocalDataSourceImpl(gh<_i558.AppDatabase>()),
    );
    gh.lazySingleton<_i257.CatalogLocalDataSource>(
      () => _i257.CatalogLocalDataSourceImpl(gh<_i558.AppDatabase>()),
    );
    gh.factory<_i77.AddToCart>(
      () => _i77.AddToCart(gh<_i196.CartRepository>()),
    );
    gh.factory<_i875.ClearCart>(
      () => _i875.ClearCart(gh<_i196.CartRepository>()),
    );
    gh.factory<_i437.RemoveFromCart>(
      () => _i437.RemoveFromCart(gh<_i196.CartRepository>()),
    );
    gh.factory<_i632.UpdateCartQuantity>(
      () => _i632.UpdateCartQuantity(gh<_i196.CartRepository>()),
    );
    gh.factory<_i199.WatchCart>(
      () => _i199.WatchCart(
        gh<_i196.CartRepository>(),
        gh<_i196.CartPricingCalculator>(),
      ),
    );
    gh.lazySingleton<_i697.ProductDetailRepository>(
      () => _i1033.ProductDetailRepositoryImpl(
        gh<_i538.ProductDetailRemoteDataSource>(),
        gh<_i947.ProductDetailLocalDataSource>(),
      ),
    );
    gh.factory<_i285.ConnectivityCubit>(
      () => _i285.ConnectivityCubit(gh<_i620.NetworkInfo>()),
    );
    gh.lazySingleton<_i465.CatalogRepository>(
      () => _i435.CatalogRepositoryImpl(
        gh<_i1065.CatalogRemoteDataSource>(),
        gh<_i257.CatalogLocalDataSource>(),
      ),
    );
    gh.factory<_i781.CartCubit>(
      () => _i781.CartCubit(
        gh<_i199.WatchCart>(),
        gh<_i77.AddToCart>(),
        gh<_i632.UpdateCartQuantity>(),
        gh<_i437.RemoveFromCart>(),
        gh<_i875.ClearCart>(),
      ),
    );
    gh.factory<_i729.FetchCatalogPage>(
      () => _i729.FetchCatalogPage(gh<_i465.CatalogRepository>()),
    );
    gh.factory<_i278.SearchProducts>(
      () => _i278.SearchProducts(gh<_i465.CatalogRepository>()),
    );
    gh.factory<_i190.WatchCatalog>(
      () => _i190.WatchCatalog(gh<_i465.CatalogRepository>()),
    );
    gh.factory<_i365.SearchCubit>(
      () => _i365.SearchCubit(gh<_i278.SearchProducts>()),
    );
    gh.factory<_i29.CatalogCubit>(
      () => _i29.CatalogCubit(
        gh<_i190.WatchCatalog>(),
        gh<_i729.FetchCatalogPage>(),
      ),
    );
    gh.factory<_i110.RefreshProduct>(
      () => _i110.RefreshProduct(gh<_i697.ProductDetailRepository>()),
    );
    gh.factory<_i69.WatchProduct>(
      () => _i69.WatchProduct(gh<_i697.ProductDetailRepository>()),
    );
    gh.factory<_i120.ProductDetailCubit>(
      () => _i120.ProductDetailCubit(
        gh<_i69.WatchProduct>(),
        gh<_i110.RefreshProduct>(),
      ),
    );
    return this;
  }
}

class _$CoreModule extends _i425.CoreModule {}
