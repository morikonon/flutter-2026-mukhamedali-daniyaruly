import 'api/api_exception.dart';

// Рубильник для демо с USE_FAKES: все Fake-репозитории кидают это исключение,
// пока его не сбросят. Так любое состояние ошибки показывается без сети.
class FakeFailure {
  ApiException? next;
}
