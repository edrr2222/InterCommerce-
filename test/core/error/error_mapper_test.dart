import 'dart:io';

import 'package:dio/dio.dart';
import 'package:flutter_test/flutter_test.dart';
import 'package:intercommerce/core/error/error_mapper.dart';
import 'package:intercommerce/core/error/failures.dart';

void main() {
  final options = RequestOptions(path: '/products');

  DioException dioError(DioExceptionType type, {int? status, Object? error}) {
    return DioException(
      requestOptions: options,
      type: type,
      error: error,
      response: status == null
          ? null
          : Response<void>(requestOptions: options, statusCode: status),
    );
  }

  group('ErrorMapper', () {
    test('timeouts se convierten en TimeoutFailure', () {
      for (final type in [
        DioExceptionType.connectionTimeout,
        DioExceptionType.sendTimeout,
        DioExceptionType.receiveTimeout,
      ]) {
        expect(ErrorMapper.map(dioError(type)), isA<TimeoutFailure>());
      }
    });

    test('error de conexión se convierte en ConnectionFailure', () {
      expect(
        ErrorMapper.map(dioError(DioExceptionType.connectionError)),
        isA<ConnectionFailure>(),
      );
    });

    test('HTTP 404 se convierte en NotFoundFailure', () {
      expect(
        ErrorMapper.map(dioError(DioExceptionType.badResponse, status: 404)),
        isA<NotFoundFailure>(),
      );
    });

    test('HTTP 500 se convierte en ServerFailure con su código', () {
      final failure = ErrorMapper.map(
        dioError(DioExceptionType.badResponse, status: 500),
      );

      expect(failure, isA<ServerFailure>());
      expect((failure as ServerFailure).statusCode, 500);
    });

    test('SocketException dentro de Dio se convierte en ConnectionFailure', () {
      final error = dioError(
        DioExceptionType.unknown,
        error: const SocketException('sin red'),
      );

      expect(ErrorMapper.map(error), isA<ConnectionFailure>());
    });

    test('errores de deserialización se convierten en ParsingFailure', () {
      expect(
        ErrorMapper.map(const FormatException()),
        isA<ParsingFailure>(),
      );
      expect(
        ErrorMapper.map(
          dioError(DioExceptionType.unknown, error: const FormatException()),
        ),
        isA<ParsingFailure>(),
      );
    });

    test('cualquier otro error se convierte en UnknownFailure', () {
      expect(ErrorMapper.map(Exception('x')), isA<UnknownFailure>());
    });
  });
}
