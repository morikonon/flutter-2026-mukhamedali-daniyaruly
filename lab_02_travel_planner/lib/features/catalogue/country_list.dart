import 'package:flutter/material.dart';

import 'country.dart';
import 'country_tile.dart';

// Узкий экран — список, от 600 px — сетка (R27).
class CountryList extends StatelessWidget {
  const CountryList({super.key, required this.countries});

  final List<Country> countries;

  @override
  Widget build(BuildContext context) {
    return LayoutBuilder(
      builder: (context, constraints) {
        // AlwaysScrollable: иначе RefreshIndicator не срабатывает на коротком списке
        const physics = AlwaysScrollableScrollPhysics();
        if (constraints.maxWidth < 600) {
          return ListView.builder(
            physics: physics,
            itemCount: countries.length,
            itemBuilder: (_, i) => CountryTile(country: countries[i]),
          );
        }
        return GridView.builder(
          physics: physics,
          padding: const EdgeInsets.all(8),
          gridDelegate: const SliverGridDelegateWithMaxCrossAxisExtent(
            maxCrossAxisExtent: 360,
            mainAxisExtent: 80,
          ),
          itemCount: countries.length,
          itemBuilder: (_, i) => CountryTile(country: countries[i]),
        );
      },
    );
  }
}
