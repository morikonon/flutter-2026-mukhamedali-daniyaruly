// sealed: switch по ApiException без default не скомпилируется, если добавить новый подкласс.
sealed class ApiException implements Exception {
  const ApiException();
}

// Нет ответа вообще (SocketException, таймаут) — здесь включается файловый кэш.
class NoConnectionException extends ApiException {
  const NoConnectionException();
}

class ServerException extends ApiException {
  const ServerException(this.status);
  final int status;
}

class NotFoundException extends ApiException {
  const NotFoundException();
}

class UnauthorizedException extends ApiException {
  const UnauthorizedException();
}

// Сервер ответил, но не тем: битый JSON, чужой тип поля, неожиданный статус.
class BadResponseException extends ApiException {
  const BadResponseException(this.detail);
  final String detail;

  @override
  String toString() => 'BadResponseException: $detail';
}
