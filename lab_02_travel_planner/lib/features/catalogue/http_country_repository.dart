import '../../core/api/api_client.dart';
import '../../core/api/api_exception.dart';
import 'countries_cache.dart';
import 'country.dart';
import 'country_repository.dart';

class HttpCountryRepository implements CountryRepository {
  HttpCountryRepository(this._api, this._cache);

  final ApiClient _api;
  final CountriesCache _cache;

  // REST Countries закрыл v1–v4 (теперь только v5 с платным ключом).
  // Тот же датасет v3.1 без ключа лежит в исходниках проекта: качаем его
  // целиком (250 стран) и фильтруем здесь — модель Country не меняется.
  static const path =
      '/restcountries/restcountries/-/raw/master/src/main/resources/countriesV3.1.json';

  @override
  Future<CountriesResult> search({String query = '', String? region}) async {
    try {
      final data = await _api.getJson(path);
      if (data is! List) {
        throw const BadResponseException('countries: expected a list');
      }
      final all = [for (final e in data) _parse(e)];
      final fresh = all.where((c) => _matches(c, query, region)).toList();
      await _cache.save(fresh);
      return (items: fresh, fromCache: false);
    } on NotFoundException {
      // файл не найден — показываем пустой список, а не ошибку
      return (items: <Country>[], fromCache: false);
    } on NoConnectionException {
      final saved = await _cache.load();
      if (saved == null) rethrow;
      return (items: saved, fromCache: true);
    }
  }

  // Поиск по имени (без учёта регистра) и фильтр по региону — как делал /name и /region.
  static bool _matches(Country c, String query, String? region) {
    final q = query.toLowerCase();
    final nameOk =
        c.name.common.toLowerCase().contains(q) ||
        c.name.official.toLowerCase().contains(q);
    return nameOk && (region == null || c.region == region);
  }

  // Граница с сервером: сломанный JSON превращается в ApiException, а не в падение экрана.
  Country _parse(Object? json) {
    if (json is! Map<String, dynamic>) {
      throw const BadResponseException('countries: item is not an object');
    }
    try {
      return Country.fromJson(json);
    } on TypeError catch (e) {
      throw BadResponseException('countries: $e');
    }
  }
}
