import '../../core/api/json_read.dart';
import 'country_flags.dart';
import 'country_name.dart';
import 'currency.dart';

// Страна из REST Countries; неизменяемая, с вложенными объектами name/flags/currencies.
class Country {
  const Country({
    required this.code,
    required this.name,
    required this.flags,
    required this.region,
    required this.population,
    this.capitals = const [],
    this.subregion,
    this.currencies = const [],
    this.languages = const {},
    this.mapsUrl,
  });

  final String code;
  final CountryName name;
  final CountryFlags flags;
  final String region;
  final int population;
  final List<String> capitals;
  final String? subregion;
  final List<Currency> currencies;
  final Map<String, String> languages;
  final String? mapsUrl;

  // Производное значение живёт в модели, а не в build() (R16).
  String get capitalLabel => capitals.isEmpty ? '—' : capitals.join(', ');

  factory Country.fromJson(Map<String, dynamic> json) {
    final currencies = json.read<Map<String, dynamic>?>('currencies') ?? {};
    final languages = json.read<Map<String, dynamic>?>('languages') ?? {};
    final maps = json.read<Map<String, dynamic>?>('maps');
    return Country(
      code: json.read<String>('cca2'),
      name: CountryName.fromJson(json.read<Map<String, dynamic>>('name')),
      flags: CountryFlags.fromJson(json.read<Map<String, dynamic>>('flags')),
      region: json.read<String>('region'),
      // JSON-число может прийти как 5.0 — читаем num и приводим
      population: json.read<num>('population').toInt(),
      capitals: [
        for (final c in json.read<List<dynamic>?>('capital') ?? []) c as String,
      ],
      subregion: json.read<String?>('subregion'),
      currencies: [
        for (final e in currencies.entries)
          Currency.fromJson(e.key, e.value as Map<String, dynamic>),
      ],
      languages: {for (final e in languages.entries) e.key: e.value as String},
      mapsUrl: maps?.read<String?>('googleMaps'),
    );
  }

  Map<String, dynamic> toJson() => {
    'cca2': code,
    'name': name.toJson(),
    'flags': flags.toJson(),
    'region': region,
    'population': population,
    'capital': capitals,
    'subregion': subregion,
    'currencies': {for (final c in currencies) c.code: c.toJson()},
    'languages': languages,
    'maps': {'googleMaps': mapsUrl},
  };

  Country copyWith({
    String? code,
    CountryName? name,
    CountryFlags? flags,
    String? region,
    int? population,
    List<String>? capitals,
    String? subregion,
    List<Currency>? currencies,
    Map<String, String>? languages,
    String? mapsUrl,
  }) => Country(
    code: code ?? this.code,
    name: name ?? this.name,
    flags: flags ?? this.flags,
    region: region ?? this.region,
    population: population ?? this.population,
    capitals: capitals ?? this.capitals,
    subregion: subregion ?? this.subregion,
    currencies: currencies ?? this.currencies,
    languages: languages ?? this.languages,
    mapsUrl: mapsUrl ?? this.mapsUrl,
  );
}
