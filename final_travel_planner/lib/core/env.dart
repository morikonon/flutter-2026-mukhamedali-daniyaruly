// Единственное место с fromEnvironment: значения вшиваются при сборке через --dart-define(-from-file).
abstract final class Env {
  static const host = String.fromEnvironment(
    'TRIPS_HOST',
    defaultValue: '6b145435aa93651fbc35ec4c.mockapi.io',
  );
  // расходы живут в отдельном MockAPI-проекте (у бесплатного аккаунта лимит ресурсов)
  static const expensesHost = String.fromEnvironment(
    'EXPENSES_HOST',
    defaultValue: '6b1c3c6011ecea21e8b80a99.mockapi.io',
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
