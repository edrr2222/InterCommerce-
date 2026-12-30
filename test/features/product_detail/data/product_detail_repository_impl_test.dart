import 'package:dio/dio.dart';
import 'package:flutter_test/flutter_test.dart';
import 'package:intercommerce/core/error/failures.dart';
import 'package:intercommerce/core/utils/result.dart';
import 'package:intercommerce/features/catalog/domain/entities/product.dart';
import 'package:intercommerce/features/product_detail/data/datasources/product_detail_local_data_source.dart';
import 'package:intercommerce/features/product_detail/data/datasources/product_detail_remote_data_source.dart';
import 'package:intercommerce/features/product_detail/data/repositories/product_detail_repository_impl.dart';
import 'package:mocktail/mocktail.dart';

import '../../../helpers/fixtures.dart';

class _MockRemote extends Mock implements ProductDetailRemoteDataSource {}

class _MockLocal extends Mock implements ProductDetailLocalDataSource {}

void main() {
  late _MockRemote remote;
  late _MockLocal local;
  late ProductDetailRepositoryImpl repository;

  setUpAll(() => registerFallbackValue(buildProduct()));

  setUp(() {
    remote = _MockRemote();
    local = _MockLocal();
    repository = ProductDetailRepositoryImpl(remote, local);
    when(() => local.saveProduct(any())).thenAnswer((_) async {});
  });

  test('guarda en local el detalle descargado', () async {
    when(
      () => remote.getProduct(3),
    ).thenAnswer((_) async => buildProductDto(id: 3));

    final result = await repository.refreshProduct(3);

    expect((result as Ok<Product>).data.id, 3);
    verify(() => local.saveProduct(result.data)).called(1);
  });

  test('un 404 se reporta como NotFoundFailure', () async {
    when(() => remote.getProduct(999)).thenThrow(
      DioException(
        requestOptions: RequestOptions(),
        type: DioExceptionType.badResponse,
        response: Response<void>(
          requestOptions: RequestOptions(),
          statusCode: 404,
        ),
      ),
    );

    final result = await repository.refreshProduct(999);

    expect((result as Err).failure, isA<NotFoundFailure>());
    verifyNever(() => local.saveProduct(any()));
  });
}
