import 'package:flutter/material.dart';
import 'package:provider/provider.dart';

import 'core/routes.dart';
import 'features/auth/auth_model.dart';
import 'features/auth/login_screen.dart';
import 'features/auth/onboarding_screen.dart';
import 'features/books/book.dart';
import 'features/books/book_detail_screen.dart';
import 'features/home/home_screen.dart';
import 'features/settings/about_screen.dart';
import 'features/settings/settings_model.dart';
import 'features/settings/settings_screen.dart';
import 'features/shelf/shelf_entry.dart';
import 'features/shelf/shelf_form_screen.dart';

// Корень приложения и auth gate: первый экран зависит от онбординга и токена.
class App extends StatelessWidget {
  const App({super.key});

  static const _seed = Color(0xFF2E7D32);

  @override
  Widget build(BuildContext context) {
    final dark = context.select<SettingsModel, bool>((s) => s.dark);
    final onboarded = context.select<SettingsModel, bool>((s) => s.onboarded);
    final signedIn = context.select<AuthModel, bool>((a) => a.signedIn);

    return MaterialApp(
      // Смена входа пересоздаёт навигатор: после выхода или 401 над логином не остаётся старых экранов.
      key: ValueKey(signedIn),
      title: 'Reading Tracker',
      themeMode: dark ? ThemeMode.dark : ThemeMode.light,
      theme: ThemeData(colorSchemeSeed: _seed),
      darkTheme: ThemeData(colorSchemeSeed: _seed, brightness: Brightness.dark),
      home: !onboarded
          ? const OnboardingScreen()
          : signedIn
          ? const HomeScreen()
          : const LoginScreen(),
      onGenerateRoute: _route,
    );
  }

  static Route<Object?>? _route(RouteSettings settings) {
    final args = settings.arguments;
    final Widget? screen = switch (settings.name) {
      Routes.bookDetail when args is Book => BookDetailScreen(book: args),
      Routes.shelfForm when args is ShelfEntry => ShelfFormScreen(entry: args),
      Routes.settings => const SettingsScreen(),
      Routes.about => const AboutScreen(),
      _ => null,
    };
    if (screen == null) return null;
    return MaterialPageRoute<Object?>(
      settings: settings,
      builder: (_) => screen,
    );
  }
}
