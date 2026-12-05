import 'shelf_entry.dart';

// Полный CRUD над нашей коллекцией; реализация — Http (MockAPI) или Fake.
abstract interface class ShelfRepository {
  Future<List<ShelfEntry>> getAll();
  Future<ShelfEntry> getById(String id);
  Future<ShelfEntry> create(ShelfEntry draft);
  Future<ShelfEntry> update(ShelfEntry entry);
  Future<void> delete(String id);
}
