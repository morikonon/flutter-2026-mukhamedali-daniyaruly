// Единственное место с fromEnvironment: значения вшиваются при сборке через --dart-define(-from-file).
abstract final class Env {
  static const host = String.fromEnvironment(
    'TRIPS_HOST',
    defaultValue: 'YOUR_ID.mockapi.io',
  );
  static const countriesHost = String.fromEnvironment(
    'COUNTRIES_HOST',
    defaultValue: 'restcountries.com',
  );
  static const name = String.fromEnvironment('ENV', defaultValue: 'local');
  static const useFakes = bool.fromEnvironment('USE_FAKES');
  // для защиты без сети: показать экраны ошибок на фейках
  static const fakeFail = bool.fromEnvironment('FAKE_FAIL');
}
