// Имена маршрутов без ведущего '/': иначе initialRoute раскладывается на '/' + имя
// и под логином оказывается лишний экран.
abstract final class Routes {
  static const login = 'login';
  static const catalogue = 'catalogue';
  static const countryDetail = 'country';
  static const trips = 'trips';
  static const tripForm = 'trip-form';
  static const expenses = 'expenses';
  static const expenseForm = 'expense-form';
  static const settings = 'settings';
  static const about = 'about';
}
