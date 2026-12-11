import 'package:flutter/foundation.dart';
import 'package:flutter/material.dart';
import 'package:package_info_plus/package_info_plus.dart';

import '../../core/env.dart';

// Версия берётся из собранного приложения (pubspec version → versionName/versionCode).
class AboutScreen extends StatefulWidget {
  const AboutScreen({super.key});

  @override
  State<AboutScreen> createState() => _AboutScreenState();
}

class _AboutScreenState extends State<AboutScreen> {
  // Future создаётся один раз в State, а не в build — иначе запрос на каждую перерисовку
  final _info = PackageInfo.fromPlatform();

  static const _mode = kReleaseMode
      ? 'release'
      : kProfileMode
      ? 'profile'
      : 'debug';

  @override
  Widget build(BuildContext context) {
    return Scaffold(
      appBar: AppBar(title: const Text('About')),
      body: FutureBuilder(
        future: _info,
        builder: (context, snap) {
          final info = snap.data;
          final version = info == null
              ? '…'
              : '${info.version} (${info.buildNumber})';
          return ListView(
            children: [
              ListTile(title: const Text('Version'), subtitle: Text(version)),
              const ListTile(title: Text('Build mode'), subtitle: Text(_mode)),
              const ListTile(
                title: Text('Environment'),
                subtitle: Text(Env.name),
              ),
              const ListTile(
                title: Text('Trips host'),
                subtitle: Text(Env.host),
              ),
              const ListTile(
                title: Text('Countries host'),
                subtitle: Text(Env.countriesHost),
              ),
              const ListTile(
                title: Text('Fakes'),
                subtitle: Text(
                  Env.useFakes
                      ? 'on (offline demo)'
                      : Env.fakeCollection
                      ? 'trips and expenses only'
                      : 'off',
                ),
              ),
              ListTile(
                leading: const Icon(Icons.description),
                title: const Text('Licences'),
                onTap: () => showLicensePage(
                  context: context,
                  applicationName: 'Travel Planner',
                  applicationVersion: info?.version,
                ),
              ),
            ],
          );
        },
      ),
    );
  }
}
