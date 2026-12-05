// Единственное место с fromEnvironment: всё, что меняется между сборками, задаётся через --dart-define.
abstract final class Env {
  static const name = String.fromEnvironment('ENV', defaultValue: 'local');
  static const useFakes = bool.fromEnvironment('USE_FAKES');
  static const booksHost = String.fromEnvironment(
    'BOOKS_HOST',
    defaultValue: 'openlibrary.org',
  );
  static const shelfHost = String.fromEnvironment(
    'SHELF_HOST',
    defaultValue: 'YOUR_ID.mockapi.io',
  );

  // В About показываем хост нашего бэкенда — именно его меняют между env.
  static const host = shelfHost;
}
