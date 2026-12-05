import 'dart:async';

import 'package:flutter/material.dart';
import 'package:provider/provider.dart';

import '../books/books_model.dart';
import '../books/books_screen.dart';
import '../goals/goal_model.dart';
import '../goals/goal_screen.dart';
import '../shelf/shelf_model.dart';
import '../shelf/shelf_screen.dart';
import 'shelf_badge_icon.dart';

// Оболочка после входа: три вкладки — каталог, полка, цель.
class HomeScreen extends StatefulWidget {
  const HomeScreen({super.key});

  @override
  State<HomeScreen> createState() => _HomeScreenState();
}

class _HomeScreenState extends State<HomeScreen> {
  int _tab = 0;

  @override
  void initState() {
    super.initState();
    // После первого кадра: notifyListeners во время build запрещён.
    WidgetsBinding.instance.addPostFrameCallback((_) {
      unawaited(context.read<BooksModel>().load());
      unawaited(context.read<ShelfModel>().load());
      unawaited(context.read<GoalModel>().load());
    });
  }

  void _open(int tab) => setState(() => _tab = tab);

  @override
  Widget build(BuildContext context) {
    return Scaffold(
      body: IndexedStack(
        index: _tab,
        children: [
          const BooksScreen(),
          ShelfScreen(onFindBook: () => _open(0)),
          const GoalScreen(),
        ],
      ),
      bottomNavigationBar: NavigationBar(
        selectedIndex: _tab,
        onDestinationSelected: _open,
        destinations: [
          const NavigationDestination(icon: Icon(Icons.search), label: 'Books'),
          NavigationDestination(
            icon: ShelfBadgeIcon(selected: _tab == 1),
            label: 'My shelf',
          ),
          const NavigationDestination(
            icon: Icon(Icons.flag_outlined),
            label: 'Goal',
          ),
        ],
      ),
    );
  }
}
