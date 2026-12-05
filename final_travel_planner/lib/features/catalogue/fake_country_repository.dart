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
      'cca2': 'KZ',
      'name': {'common': 'Kazakhstan', 'official': 'Republic of Kazakhstan'},
      'flags': {'png': 'https://flagcdn.com/w320/kz.png', 'alt': null},
      'region': 'Asia',
      'subregion': 'Central Asia',
      'population': 18754440,
      'capital': ['Astana'],
      'currencies': {
        'KZT': {'name': 'Kazakhstani tenge', 'symbol': '₸'},
      },
      'languages': {'kaz': 'Kazakh', 'rus': 'Russian'},
      'maps': {'googleMaps': 'https://goo.gl/maps/8VohJGu7ShuzZYyeA'},
    },
    {
      'cca2': 'JP',
      'name': {'common': 'Japan', 'official': 'Japan'},
      'flags': {'png': 'https://flagcdn.com/w320/jp.png', 'alt': null},
      'region': 'Asia',
      'subregion': 'Eastern Asia',
      'population': 125836021,
      'capital': ['Tokyo'],
      'currencies': {
        'JPY': {'name': 'Japanese yen', 'symbol': '¥'},
      },
      'languages': {'jpn': 'Japanese'},
      'maps': {'googleMaps': 'https://goo.gl/maps/NGTLSCSrA8bMrvnX9'},
    },
    {
      'cca2': 'IT',
      'name': {'common': 'Italy', 'official': 'Italian Republic'},
      'flags': {'png': 'https://flagcdn.com/w320/it.png', 'alt': null},
      'region': 'Europe',
      'subregion': 'Southern Europe',
      'population': 59554023,
      'capital': ['Rome'],
      'currencies': {
        'EUR': {'name': 'Euro', 'symbol': '€'},
      },
      'languages': {'ita': 'Italian'},
      'maps': {'googleMaps': 'https://goo.gl/maps/8M1K27TDj7StTRTq8'},
    },
    {
      'cca2': 'BR',
      'name': {'common': 'Brazil', 'official': 'Federative Republic of Brazil'},
      'flags': {'png': 'https://flagcdn.com/w320/br.png', 'alt': null},
      'region': 'Americas',
      'subregion': 'South America',
      'population': 212559409,
      'capital': ['Brasília'],
      'currencies': {
        'BRL': {'name': 'Brazilian real', 'symbol': r'R$'},
      },
      'languages': {'por': 'Portuguese'},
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
