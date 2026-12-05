import '../../core/api/api_client.dart';
import '../../core/api/api_exception.dart';
import 'countries_cache.dart';
import 'country.dart';
import 'country_repository.dart';

class HttpCountryRepository implements CountryRepository {
  HttpCountryRepository(this._api, this._cache);

  final ApiClient _api;
  final CountriesCache _cache;

  // /all без fields отвечает 400, а больше 10 полей API не принимает.
  static const _fields =
      'name,cca2,flags,capital,region,subregion,population,currencies,languages,maps';

  @override
  Future<CountriesResult> search({String query = '', String? region}) async {
    final path = query.isNotEmpty
        ? '/v3.1/name/$query'
        : region != null
        ? '/v3.1/region/$region'
        : '/v3.1/all';
    try {
      final data = await _api.getJson(path, query: {'fields': _fields});
      if (data is! List) {
        throw const BadResponseException('countries: expected a list');
      }
      final fresh = [for (final e in data) _parse(e)];
      await _cache.save(fresh);
      return (items: fresh, fromCache: false);
    } on NotFoundException {
      // REST Countries отвечает 404, когда поиск ничего не нашёл — это пустой список, не ошибка
      return (items: <Country>[], fromCache: false);
    } on NoConnectionException {
      final saved = await _cache.load();
      if (saved == null) rethrow;
      return (items: saved, fromCache: true);
    }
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
