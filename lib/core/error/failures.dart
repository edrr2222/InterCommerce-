import 'package:meta/meta.dart';

@immutable
sealed class Failure {
  const Failure(this.message);

  final String message;

  @override
  bool operator ==(Object other) =>
      other.runtimeType == runtimeType &&
      other is Failure &&
      other.message == message;

  @override
  int get hashCode => Object.hash(runtimeType, message);
}

final class ConnectionFailure extends Failure {
  const ConnectionFailure() : super('Sin conexión a internet');
}

final class TimeoutFailure extends Failure {
  const TimeoutFailure() : super('El servidor tardó demasiado en responder');
}

final class NotFoundFailure extends Failure {
  const NotFoundFailure() : super('El recurso solicitado no existe');
}

final class ServerFailure extends Failure {
  const ServerFailure(this.statusCode) : super('Error del servidor');

  final int? statusCode;
}

final class ParsingFailure extends Failure {
  const ParsingFailure() : super('Respuesta inválida del servidor');
}

final class CacheFailure extends Failure {
  const CacheFailure() : super('No hay datos guardados disponibles');
}

final class UnknownFailure extends Failure {
  const UnknownFailure() : super('Ocurrió un error inesperado');
}

final class StockLimitFailure extends Failure {
  const StockLimitFailure() : super('Alcanzaste el stock disponible');
}
