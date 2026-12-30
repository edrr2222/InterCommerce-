import 'dart:io';

import 'package:dio/dio.dart';
import 'package:intercommerce/core/error/failures.dart';
import 'package:json_annotation/json_annotation.dart';

/// Punto único que traduce cualquier excepción de la capa de datos a un
/// [Failure]: timeouts, HTTP 404/500, deserialización y pérdida de conexión.
abstract final class ErrorMapper {
  static Failure map(Object error) => switch (error) {
    final DioException e => _fromDio(e),
    SocketException() => const ConnectionFailure(),
    FormatException() ||
    TypeError() ||
    CheckedFromJsonException() => const ParsingFailure(),
    _ => const UnknownFailure(),
  };

  static Failure _fromDio(DioException e) => switch (e.type) {
    DioExceptionType.connectionTimeout ||
    DioExceptionType.sendTimeout ||
    DioExceptionType.receiveTimeout => const TimeoutFailure(),
    DioExceptionType.connectionError => const ConnectionFailure(),
    DioExceptionType.badResponse => _fromStatus(e.response?.statusCode),
    DioExceptionType.unknown when e.error != null => map(e.error!),
    _ => const UnknownFailure(),
  };

  static Failure _fromStatus(int? code) =>
      code == 404 ? const NotFoundFailure() : ServerFailure(code);
}
