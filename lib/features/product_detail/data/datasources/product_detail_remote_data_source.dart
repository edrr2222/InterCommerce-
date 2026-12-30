import 'package:dio/dio.dart';
import 'package:injectable/injectable.dart';
import 'package:intercommerce/features/catalog/data/dtos/product_dto.dart';

abstract interface class ProductDetailRemoteDataSource {
  Future<ProductDto> getProduct(int id);
}

@LazySingleton(as: ProductDetailRemoteDataSource)
class ProductDetailRemoteDataSourceImpl
    implements ProductDetailRemoteDataSource {
  const ProductDetailRemoteDataSourceImpl(this._dio);

  final Dio _dio;

  @override
  Future<ProductDto> getProduct(int id) async {
    final response = await _dio.get<Map<String, dynamic>>(
      '/products/$id',
      queryParameters: {'select': ProductDto.fields},
    );
    final data = response.data;
    if (data == null) throw const FormatException('Respuesta vacía');
    return ProductDto.fromJson(data);
  }
}
