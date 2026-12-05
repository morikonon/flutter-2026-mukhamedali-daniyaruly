import 'package:flutter/material.dart';

import '../../core/routes.dart';
import 'country.dart';

class CountryTile extends StatelessWidget {
  const CountryTile({super.key, required this.country});

  final Country country;

  @override
  Widget build(BuildContext context) {
    return Card(
      child: ListTile(
        leading: SizedBox(
          width: 48,
          child: Image.network(
            country.flags.png,
            errorBuilder: (_, _, _) => const Icon(Icons.flag),
          ),
        ),
        title: Text(country.name.common),
        subtitle: Text('${country.capitalLabel} · ${country.region}'),
        onTap: () => Navigator.pushNamed(
          context,
          Routes.countryDetail,
          arguments: country,
        ),
      ),
    );
  }
}
