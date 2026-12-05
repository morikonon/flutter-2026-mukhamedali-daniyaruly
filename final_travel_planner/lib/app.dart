import 'package:flutter/material.dart';
import 'package:provider/provider.dart';

import 'core/routes.dart';
import 'features/auth/login_screen.dart';
import 'features/catalogue/catalogue_screen.dart';
import 'features/catalogue/country.dart';
import 'features/catalogue/country_detail_screen.dart';
import 'features/expenses/expense.dart';
import 'features/expenses/expense_form_screen.dart';
import 'features/expenses/expense_repository.dart';
import 'features/expenses/expenses_model.dart';
import 'features/expenses/expenses_screen.dart';
import 'features/settings/about_screen.dart';
import 'features/settings/settings_model.dart';
import 'features/settings/settings_screen.dart';
import 'features/trips/trip.dart';
import 'features/trips/trip_form_screen.dart';
import 'features/trips/trips_screen.dart';

class App extends StatelessWidget {
  const App({super.key, required this.initialRoute});

  // логин или каталог — решает сохранённый токен (R28)
  final String initialRoute;

  static const _seed = Color(0xFF00897B);

  Route<dynamic>? _route(RouteSettings s) {
    final args = s.arguments;
    return switch (s.name) {
      Routes.login => _page(s, const LoginScreen()),
      Routes.catalogue => _page(s, const CatalogueScreen()),
      Routes.countryDetail when args is Country => _page(
        s,
        CountryDetailScreen(country: args),
      ),
      Routes.trips => _page(s, const TripsScreen()),
      // форма возвращает Trip через pop, поэтому маршрут типизирован
      Routes.tripForm => MaterialPageRoute<Trip>(
        settings: s,
        builder: (_) => TripFormScreen(
          trip: args is Trip ? args : null,
          country: args is Country ? args : null,
        ),
      ),
      // ExpensesModel живёт, пока открыт экран поездки, и закрывается вместе с ним
      Routes.expenses when args is Trip => _page(
        s,
        ChangeNotifierProvider(
          create: (ctx) =>
              ExpensesModel(ctx.read<ExpenseRepository>(), args)..load(),
          child: const ExpensesScreen(),
        ),
      ),
      // форма получает ту же модель, что и экран расходов
      Routes.expenseForm when args is ExpensesModel =>
        MaterialPageRoute<Expense>(
          settings: s,
          builder: (_) => ChangeNotifierProvider.value(
            value: args,
            child: const ExpenseFormScreen(),
          ),
        ),
      Routes.settings => _page(s, const SettingsScreen()),
      Routes.about => _page(s, const AboutScreen()),
      _ => null,
    };
  }

  Route<void> _page(RouteSettings s, Widget screen) =>
      MaterialPageRoute<void>(settings: s, builder: (_) => screen);

  @override
  Widget build(BuildContext context) {
    final dark = context.watch<SettingsModel>().dark;
    return MaterialApp(
      title: 'Travel Planner',
      themeMode: dark ? ThemeMode.dark : ThemeMode.light,
      theme: ThemeData(colorSchemeSeed: _seed),
      darkTheme: ThemeData(colorSchemeSeed: _seed, brightness: Brightness.dark),
      initialRoute: initialRoute,
      onGenerateRoute: _route,
    );
  }
}
