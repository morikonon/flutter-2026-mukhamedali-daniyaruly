import '../../core/api/json_read.dart';
import 'country_flags.dart';
import 'country_name.dart';
import 'currency.dart';

// Страна из countries.dev; неизменяемая, с вложенными объектами flags и currencies.
class Country {
  const Country({
    required this.code,
    required this.name,
    required this.flags,
    required this.region,
    required this.population,
    this.capital,
    this.subregion,
    this.currencies = const [],
    this.languages = const [],
    this.mapsUrl,
  });

  final String code;
  final CountryName name;
  final CountryFlags flags;
  final String region;
  final int population;
  final String? capital;
  final String? subregion;
  final List<Currency> currencies;
  final List<String> languages;
  final String? mapsUrl;

  // Производное значение живёт в модели, а не в build() (R16).
  String get capitalLabel => capital ?? '—';

  factory Country.fromJson(Map<String, dynamic> json) => Country(
    code: json.read<String>('alpha2Code'),
    name: CountryName(
      common: json.read<String>('name'),
      native: json.read<String>('nativeName'),
    ),
    flags: CountryFlags.fromJson(json.read<Map<String, dynamic>>('flags')),
    region: json.read<String>('region'),
    // JSON-число может прийти как 5.0 — читаем num и приводим
    population: json.read<num>('population').toInt(),
    // у Антарктиды и пары островов столицы нет
    capital: json.read<String?>('capital'),
    subregion: json.read<String?>('subregion'),
    currencies: [
      for (final e in json.read<List<dynamic>?>('currencies') ?? [])
        Currency.fromJson(e as Map<String, dynamic>),
    ],
    languages: [
      for (final e in json.read<List<dynamic>?>('languages') ?? [])
        (e as Map<String, dynamic>).read<String>('name'),
    ],
    mapsUrl: json
        .read<Map<String, dynamic>?>('maps')
        ?.read<String?>('googleMaps'),
  );

  // Тот же формат, что у API: кэш читается обратно тем же fromJson.
  Map<String, dynamic> toJson() => {
    'alpha2Code': code,
    'name': name.common,
    'nativeName': name.native,
    'flags': flags.toJson(),
    'region': region,
    'population': population,
    'capital': capital,
    'subregion': subregion,
    'currencies': [for (final c in currencies) c.toJson()],
    'languages': [
      for (final l in languages) {'name': l},
    ],
    'maps': {'googleMaps': mapsUrl},
  };

  Country copyWith({
    String? code,
    CountryName? name,
    CountryFlags? flags,
    String? region,
    int? population,
    String? capital,
    String? subregion,
    List<Currency>? currencies,
    List<String>? languages,
    String? mapsUrl,
  }) => Country(
    code: code ?? this.code,
    name: name ?? this.name,
    flags: flags ?? this.flags,
    region: region ?? this.region,
    population: population ?? this.population,
    capital: capital ?? this.capital,
    subregion: subregion ?? this.subregion,
    currencies: currencies ?? this.currencies,
    languages: languages ?? this.languages,
    mapsUrl: mapsUrl ?? this.mapsUrl,
  );
}
