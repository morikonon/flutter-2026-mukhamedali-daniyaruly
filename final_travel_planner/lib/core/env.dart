// Единственное место с fromEnvironment: значения вшиваются при сборке через --dart-define(-from-file).
abstract final class Env {
  static const host = String.fromEnvironment(
    'TRIPS_HOST',
    defaultValue: 'YOUR_ID.mockapi.io',
  );
  static const countriesHost = String.fromEnvironment(
    'COUNTRIES_HOST',
    defaultValue: 'countries.dev',
  );
  static const name = String.fromEnvironment('ENV', defaultValue: 'local');
  // всё приложение без сети: и страны, и поездки с расходами
  static const useFakes = bool.fromEnvironment('USE_FAKES');
  // страны с настоящего API, а поездки и расходы — фейковые (пока нет своего MockAPI)
  static const fakeCollection = bool.fromEnvironment('FAKE_COLLECTION');
  // для защиты без сети: показать экраны ошибок на фейках
  static const fakeFail = bool.fromEnvironment('FAKE_FAIL');
}
