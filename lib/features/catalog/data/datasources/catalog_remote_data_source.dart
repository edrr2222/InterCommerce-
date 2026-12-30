import 'package:dio/dio.dart';
import 'package:injectable/injectable.dart';
import 'package:intercommerce/core/network/api_config.dart';
import 'package:intercommerce/features/catalog/data/dtos/product_dto.dart';
import 'package:intercommerce/features/catalog/data/dtos/products_response_dto.dart';

abstract interface class CatalogRemoteDataSource {
  Future<ProductsResponseDto> getProducts({required int skip});

  Future<ProductsResponseDto> search(String query);
}

@LazySingleton(as: CatalogRemoteDataSource)
class CatalogRemoteDataSourceImpl implements CatalogRemoteDataSource {
  const CatalogRemoteDataSourceImpl(this._dio);

  final Dio _dio;

  @override
  Future<ProductsResponseDto> getProducts({required int skip}) => _get(
    '/products',
    {'limit': ApiConfig.pageSize, 'skip': skip},
  );

  @override
  Future<ProductsResponseDto> search(String query) =>
      _get('/products/search', {'q': query});

  Future<ProductsResponseDto> _get(
    String path,
    Map<String, Object> query,
  ) async {
    final response = await _dio.get<Map<String, dynamic>>(
      path,
      queryParameters: {...query, 'select': ProductDto.fields},
    );
    final data = response.data;
    if (data == null) throw const FormatException('Respuesta vacía');
    return ProductsResponseDto.fromJson(data);
  }
}
