import 'country.dart';

// fromCache = true только когда сети нет и список взят из файла — тогда экран показывает баннер.
typedef CountriesResult = ({List<Country> items, bool fromCache});

// Экран и ChangeNotifier знают только этот интерфейс: Http… или Fake… выбирает main.dart.
abstract interface class CountryRepository {
  Future<CountriesResult> search({String query = '', String? region});
}
