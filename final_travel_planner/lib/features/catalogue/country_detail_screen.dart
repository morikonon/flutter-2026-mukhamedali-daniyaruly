import 'package:flutter/material.dart';
import 'package:url_launcher/url_launcher.dart';

import '../../core/routes.dart';
import '../trips/trip.dart';
import 'country.dart';

class CountryDetailScreen extends StatelessWidget {
  const CountryDetailScreen({super.key, required this.country});

  final Country country;

  // launchUrl возвращает false, если открыть нечем — это надо показать, а не проглотить
  Future<void> _openMaps(BuildContext context, String url) async {
    final ok = await launchUrl(
      Uri.parse(url),
      mode: LaunchMode.externalApplication,
    );
    if (!ok && context.mounted) {
      ScaffoldMessenger.of(context).showSnackBar(
        const SnackBar(content: Text('No app can open this link')),
      );
    }
  }

  Future<void> _addTrip(BuildContext context) async {
    final saved = await Navigator.pushNamed<Trip>(
      context,
      Routes.tripForm,
      arguments: country,
    );
    // null — пользователь ушёл без сохранения; mounted — экран мог закрыться за это время
    if (saved == null || !context.mounted) return;
    ScaffoldMessenger.of(context).showSnackBar(
      SnackBar(content: Text('Trip to ${saved.countryName} saved')),
    );
  }

  @override
  Widget build(BuildContext context) {
    final c = country;
    final maps = c.mapsUrl;
    return Scaffold(
      appBar: AppBar(title: Text(c.name.common)),
      body: ListView(
        padding: const EdgeInsets.all(16),
        children: [
          Image.network(
            c.flags.png,
            height: 160,
            semanticLabel: c.flags.alt,
            errorBuilder: (_, _, _) => const Icon(Icons.flag, size: 96),
          ),
          _row('Official name', c.name.official),
          _row('Capital', c.capitalLabel),
          _row('Region', '${c.region} · ${c.subregion ?? '—'}'),
          _row('Population', '${c.population}'),
          _row('Currencies', c.currencies.map((x) => x.label).join('\n')),
          _row('Languages', c.languages.values.join(', ')),
          if (maps != null)
            ListTile(
              leading: const Icon(Icons.map),
              title: const Text('Open in Google Maps'),
              onTap: () => _openMaps(context, maps),
            ),
          const SizedBox(height: 16),
          FilledButton.icon(
            onPressed: () => _addTrip(context),
            icon: const Icon(Icons.flight_takeoff),
            label: const Text('Add to my trips'),
          ),
        ],
      ),
    );
  }

  Widget _row(String label, String value) =>
      ListTile(title: Text(label), subtitle: Text(value.isEmpty ? '—' : value));
}
