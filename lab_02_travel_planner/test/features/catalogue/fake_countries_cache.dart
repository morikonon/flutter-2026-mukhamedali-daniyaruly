import 'package:travel_planner/features/catalogue/countries_cache.dart';
import 'package:travel_planner/features/catalogue/country.dart';

class FakeCountriesCache implements CountriesCache {
  List<Country>? saved;

  @override
  Future<void> save(List<Country> list) async => saved = list;

  @override
  Future<List<Country>?> load() async => saved;
}
