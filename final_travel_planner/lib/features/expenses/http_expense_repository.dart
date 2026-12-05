import '../../core/api/api_client.dart';
import '../../core/api/api_exception.dart';
import 'expense.dart';
import 'expense_repository.dart';

// Расходы — второй ресурс на том же MockAPI-проекте, что и trips.
class HttpExpenseRepository implements ExpenseRepository {
  HttpExpenseRepository(this._api);

  final ApiClient _api;
  static const _path = '/api/v1/expenses';

  // MockAPI фильтрует по любому полю: ?tripId=7 вернёт расходы только этой поездки.
  @override
  Future<List<Expense>> getForTrip(String tripId) async {
    try {
      final data = await _api.getJson(_path, query: {'tripId': tripId});
      if (data is! List) {
        throw const BadResponseException('expenses: expected a list');
      }
      return [for (final e in data) _parse(e)];
    } on NotFoundException {
      // у новой поездки расходов нет — MockAPI отвечает 404, для нас это пусто
      return const [];
    }
  }

  @override
  Future<Expense> create(Expense draft) async =>
      _parse(await _api.postJson(_path, draft.toJson()..remove('id')));

  @override
  Future<void> delete(String id) => _api.delete('$_path/$id');

  Expense _parse(Object? json) {
    if (json is! Map<String, dynamic>) {
      throw const BadResponseException('expenses: item is not an object');
    }
    try {
      return Expense.fromJson(json);
    } on TypeError catch (e) {
      throw BadResponseException('expenses: $e');
    } on FormatException catch (e) {
      throw BadResponseException('expenses: bad date ${e.source}');
    } on ArgumentError catch (e) {
      throw BadResponseException('expenses: field "category": ${e.message}');
    }
  }
}
