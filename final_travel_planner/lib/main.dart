import 'package:flutter/material.dart';
import 'package:provider/provider.dart';
import 'package:shared_preferences/shared_preferences.dart';

import 'app.dart';
import 'core/api/api_client.dart';
import 'core/env.dart';
import 'core/routes.dart';
import 'core/storage/secure_store.dart';
import 'features/auth/auth_model.dart';
import 'features/catalogue/catalogue_model.dart';
import 'features/catalogue/countries_cache.dart';
import 'features/catalogue/country_repository.dart';
import 'features/catalogue/fake_country_repository.dart';
import 'features/catalogue/http_country_repository.dart';
import 'features/expenses/expense_repository.dart';
import 'features/expenses/fake_expense_repository.dart';
import 'features/expenses/http_expense_repository.dart';
import 'features/settings/settings_model.dart';
import 'features/trips/fake_trip_repository.dart';
import 'features/trips/http_trip_repository.dart';
import 'features/trips/trip_repository.dart';
import 'features/trips/trips_model.dart';

// Корень композиции: единственное место, где выбираются Http… или Fake… репозитории.
Future<void> main() async {
  WidgetsFlutterBinding.ensureInitialized();

  final prefs = SharedPreferencesAsync();
  final dark = await prefs.getBool(SettingsModel.darkKey) ?? false;
  final region = await prefs.getString(SettingsModel.regionKey);
  final photo = await prefs.getString(SettingsModel.photoKey);

  const store = SecureStore();
  final token = await store.readToken();

  final CountryRepository countries;
  final TripRepository trips;
  final ExpenseRepository expenses;
  const delay = Duration(milliseconds: 600);
  // Каталог и коллекция выбираются отдельно: так можно взять реальные страны,
  // а поездки и расходы оставить фейковыми.
  if (Env.useFakes) {
    countries = FakeCountryRepository(fail: Env.fakeFail, delay: delay);
  } else {
    countries = HttpCountryRepository(
      ApiClient(null, host: Env.countriesHost),
      CountriesCache(),
    );
  }
  if (Env.useFakes || Env.fakeCollection) {
    trips = FakeTripRepository(fail: Env.fakeFail, delay: delay);
    expenses = FakeExpenseRepository(fail: Env.fakeFail, delay: delay);
  } else {
    // trips и expenses — два ресурса одного MockAPI-проекта, клиент общий
    final mockApi = ApiClient(null, host: Env.host, store: store);
    trips = HttpTripRepository(mockApi);
    expenses = HttpExpenseRepository(mockApi);
  }

  runApp(
    MultiProvider(
      providers: [
        // репозиторий нужен экрану расходов, который создаёт свою модель на поездку
        Provider<ExpenseRepository>.value(value: expenses),
        ChangeNotifierProvider(
          create: (_) => SettingsModel(
            prefs,
            dark: dark,
            region: region,
            photoPath: photo,
          ),
        ),
        ChangeNotifierProvider(create: (_) => AuthModel(store, token: token)),
        ChangeNotifierProvider(
          create: (_) => CatalogueModel(countries, region: region)..load(),
        ),
        ChangeNotifierProvider(create: (_) => TripsModel(trips)..load()),
      ],
      child: App(initialRoute: token == null ? Routes.login : Routes.catalogue),
    ),
  );
}
