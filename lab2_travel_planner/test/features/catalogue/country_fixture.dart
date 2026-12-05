// Ответ restcountries.com/v3.1/name/kazakhstan?fields=… (сокращён до нужных полей).
const Map<String, dynamic> countryJson = {
  'cca2': 'KZ',
  'name': {'common': 'Kazakhstan', 'official': 'Republic of Kazakhstan'},
  'flags': {'png': 'https://flagcdn.com/w320/kz.png', 'alt': 'Flag of KZ'},
  'region': 'Asia',
  'subregion': 'Central Asia',
  'population': 18754440,
  'capital': ['Astana'],
  'currencies': {
    'KZT': {'name': 'Kazakhstani tenge', 'symbol': '₸'},
  },
  'languages': {'kaz': 'Kazakh', 'rus': 'Russian'},
  'maps': {'googleMaps': 'https://goo.gl/maps/8VohJGu7ShuzZYyeA'},
};
