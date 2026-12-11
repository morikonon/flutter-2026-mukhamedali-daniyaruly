import 'package:flutter_test/flutter_test.dart';
import 'package:travel_planner/features/catalogue/country.dart';

import 'country_fixture.dart';

void main() {
  test('fromJson parses names, nested flags and currencies', () {
    final c = Country.fromJson(countryJson);
    expect((c.name.common, c.name.native), ('Kazakhstan', 'Қазақстан'));
    expect(c.flags.png, endsWith('kz.png'));
    expect(c.currencies.single.label, 'Kazakhstani tenge (₸, KZT)');
    expect(c.capitalLabel, 'Astana');
    expect(c.languages, ['Kazakh', 'Russian']);
  });

  test('population as a String → TypeError naming the field', () {
    expect(
      () => Country.fromJson({...countryJson, 'population': '18754440'}),
      throwsA(
        isA<TypeError>().having((e) => '$e', 'message', contains('population')),
      ),
    );
  });

  test('absent nullable fields → defaults, not a crash', () {
    final json = Map<String, dynamic>.of(countryJson)
      ..remove('capital')
      ..remove('subregion')
      ..remove('maps');
    final c = Country.fromJson(json);
    expect((c.capitalLabel, c.subregion, c.mapsUrl), ('—', null, null));
  });

  test('toJson → fromJson round trip keeps everything', () {
    final c = Country.fromJson(countryJson);
    expect(Country.fromJson(c.toJson()).toJson(), c.toJson());
  });
}
