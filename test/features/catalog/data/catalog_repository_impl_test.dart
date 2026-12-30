import 'package:dio/dio.dart';
import 'package:flutter_test/flutter_test.dart';
import 'package:intercommerce/core/error/failures.dart';
import 'package:intercommerce/core/utils/result.dart';
import 'package:intercommerce/features/catalog/data/datasources/catalog_local_data_source.dart';
import 'package:intercommerce/features/catalog/data/datasources/catalog_remote_data_source.dart';
import 'package:intercommerce/features/catalog/data/repositories/catalog_repository_impl.dart';
import 'package:intercommerce/features/catalog/domain/entities/pagination.dart';
import 'package:mocktail/mocktail.dart';

import '../../../helpers/fixtures.dart';

class _MockRemote extends Mock implements CatalogRemoteDataSource {}

class _MockLocal extends Mock implements CatalogLocalDataSource {}

void main() {
  late _MockRemote remote;
  late _MockLocal local;
  late CatalogRepositoryImpl repository;

  final connectionError = DioException(
    requestOptions: RequestOptions(),
    type: DioExceptionType.connectionError,
  );

  setUp(() {
    remote = _MockRemote();
    local = _MockLocal();
    repository = CatalogRepositoryImpl(remote, local);
    when(
      () => local.saveCatalogPage(
        any(),
        startPosition: any(named: 'startPosition'),
      ),
    ).thenAnswer((_) async {});
  });

  group('fetchPage', () {
    test(
      'guarda la página en local con su posición y devuelve la paginación',
      () async {
        when(() => remote.getProducts(skip: 10)).thenAnswer(
          (_) async =>
              buildResponse([buildProductDto(id: 11), buildProductDto(id: 12)]),
        );

        final result = await repository.fetchPage(skip: 10);

        expect(result, isA<Ok<Pagination>>());
        expect(
          (result as Ok<Pagination>).data,
          const Pagination(loaded: 12, total: 30),
        );
        verify(
          () =>
              local.saveCatalogPage(any(that: hasLength(2)), startPosition: 10),
        ).called(1);
      },
    );

    test('sin conexión devuelve el fallo y no toca la base local', () async {
      when(() => remote.getProducts(skip: 0)).thenThrow(connectionError);

      final result = await repository.fetchPage(skip: 0);

      expect((result as Err).failure, isA<ConnectionFailure>());
      verifyNever(
        () => local.saveCatalogPage(
          any(),
          startPosition: any(named: 'startPosition'),
        ),
      );
    });
  });

  group('search', () {
    test('usa la API cuando hay conexión', () async {
      when(() => remote.search('phone')).thenAnswer(
        (_) async => buildResponse([buildProductDto(id: 5)]),
      );

      final result = await repository.search('phone');

      expect((result as Ok).data, hasLength(1));
      verifyNever(() => local.search(any()));
    });

    test('sin conexión busca en los productos guardados', () async {
      when(() => remote.search('phone')).thenThrow(connectionError);
      when(
        () => local.search('phone'),
      ).thenAnswer((_) async => [buildProduct()]);

      final result = await repository.search('phone');

      expect((result as Ok).data, [buildProduct()]);
    });

    test('un error del servidor no se oculta con datos locales', () async {
      when(() => remote.search('phone')).thenThrow(
        DioException(
          requestOptions: RequestOptions(),
          type: DioExceptionType.badResponse,
          response: Response<void>(
            requestOptions: RequestOptions(),
            statusCode: 500,
          ),
        ),
      );

      final result = await repository.search('phone');

      expect((result as Err).failure, isA<ServerFailure>());
    });
  });
}
