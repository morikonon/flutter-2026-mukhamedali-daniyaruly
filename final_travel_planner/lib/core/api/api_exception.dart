// sealed: switch по ApiException без default не скомпилируется,
// пока каждый экран не обработает новый подкласс.
sealed class ApiException implements Exception {
  const ApiException();
}

// Нет ответа вообще (нет сети или таймаут) — на этом кэш стран отдаёт сохранённое.
class NoConnectionException extends ApiException {
  const NoConnectionException();
}

class ServerException extends ApiException {
  const ServerException(this.status);
  final int status;

  @override
  String toString() => 'ServerException($status)';
}

class NotFoundException extends ApiException {
  const NotFoundException();
}

class UnauthorizedException extends ApiException {
  const UnauthorizedException();
}

// Остальные 4xx: сервер понял запрос, но отказал (400, 403, 422 …).
class ClientErrorException extends ApiException {
  const ClientErrorException(this.status);
  final int status;

  @override
  String toString() => 'ClientErrorException($status)';
}

// Сервер нарушил контракт: не JSON, не тот тип поля, не тот статус.
class BadResponseException extends ApiException {
  const BadResponseException([this.detail]);
  final String? detail;

  @override
  String toString() => 'BadResponseException($detail)';
}
