import '../../core/api/api_exception.dart';
import 'country.dart';
import 'country_repository.dart';

// Детерминированные данные без сети (USE_FAKES=true); fail = true — ошибка по требованию.
class FakeCountryRepository implements CountryRepository {
  FakeCountryRepository({this.fail = false, this.delay = Duration.zero});

  bool fail;
  final Duration delay;

  static const _json = [
    {
      'alpha2Code': 'KZ',
      'name': 'Kazakhstan',
      'nativeName': 'Қазақстан',
      'flags': {'png': 'https://flagcdn.com/w320/kz.png'},
      'region': 'Asia',
      'subregion': 'Central Asia',
      'population': 18754440,
      'capital': 'Astana',
      'currencies': [
        {'code': 'KZT', 'name': 'Kazakhstani tenge', 'symbol': '₸'},
      ],
      'languages': [
        {'name': 'Kazakh'},
        {'name': 'Russian'},
      ],
      'maps': {'googleMaps': 'https://goo.gl/maps/8VohJGu7ShuzZYyeA'},
    },
    {
      'alpha2Code': 'JP',
      'name': 'Japan',
      'nativeName': '日本',
      'flags': {'png': 'https://flagcdn.com/w320/jp.png'},
      'region': 'Asia',
      'subregion': 'Eastern Asia',
      'population': 125836021,
      'capital': 'Tokyo',
      'currencies': [
        {'code': 'JPY', 'name': 'Japanese yen', 'symbol': '¥'},
      ],
      'languages': [
        {'name': 'Japanese'},
      ],
      'maps': {'googleMaps': 'https://goo.gl/maps/NGTLSCSrA8bMrvnX9'},
    },
    {
      'alpha2Code': 'IT',
      'name': 'Italy',
      'nativeName': 'Italia',
      'flags': {'png': 'https://flagcdn.com/w320/it.png'},
      'region': 'Europe',
      'subregion': 'Southern Europe',
      'population': 59554023,
      'capital': 'Rome',
      'currencies': [
        {'code': 'EUR', 'name': 'Euro', 'symbol': '€'},
      ],
      'languages': [
        {'name': 'Italian'},
      ],
      'maps': {'googleMaps': 'https://goo.gl/maps/8M1K27TDj7StTRTq8'},
    },
    {
      'alpha2Code': 'DE',
      'name': 'Germany',
      'nativeName': 'Deutschland',
      'flags': {'png': 'https://flagcdn.com/w320/de.png'},
      'region': 'Europe',
      'subregion': 'Central Europe',
      'population': 83240525,
      'capital': 'Berlin',
      'currencies': [
        {'code': 'EUR', 'name': 'Euro', 'symbol': '€'},
      ],
      'languages': [
        {'name': 'German'},
      ],
      'maps': {'googleMaps': 'https://goo.gl/maps/mD9FBMq1nvXUBrkv6'},
    },
    {
      'alpha2Code': 'BR',
      'name': 'Brazil',
      'nativeName': 'Brasil',
      'flags': {'png': 'https://flagcdn.com/w320/br.png'},
      'region': 'Americas',
      'subregion': 'South America',
      'population': 212559409,
      'capital': 'Brasília',
      'currencies': [
        {'code': 'BRL', 'name': 'Brazilian real', 'symbol': r'R$'},
      ],
      'languages': [
        {'name': 'Portuguese'},
      ],
      'maps': {'googleMaps': 'https://goo.gl/maps/waCKk21HeeqFzkNC9'},
    },
  ];

  @override
  Future<CountriesResult> search({String query = '', String? region}) async {
    await Future<void>.delayed(delay);
    if (fail) throw const NoConnectionException();
    final all = [for (final json in _json) Country.fromJson(json)];
    return (
      items: [
        for (final c in all)
          if (_matches(c, query, region)) c,
      ],
      fromCache: false,
    );
  }

  // как у настоящего API: поиск по имени важнее фильтра по региону
  bool _matches(Country c, String query, String? region) {
    if (query.isNotEmpty) {
      return c.name.common.toLowerCase().contains(query.toLowerCase());
    }
    return region == null || c.region == region;
  }
}
