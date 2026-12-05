import 'package:flutter/foundation.dart';
import 'package:flutter/material.dart';
import 'package:package_info_plus/package_info_plus.dart';

import '../../core/env.dart';

// About: версия (сборка), режим, окружение и хост — по нему видно, что стоит на телефоне.
class AboutScreen extends StatefulWidget {
  const AboutScreen({super.key});

  @override
  State<AboutScreen> createState() => _AboutScreenState();
}

class _AboutScreenState extends State<AboutScreen> {
  // Future создаётся один раз в State, а не в build — иначе запрос на каждый кадр.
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
                title: Text('Shelf API host'),
                subtitle: Text(Env.host),
              ),
              const ListTile(
                title: Text('Catalogue host'),
                subtitle: Text(Env.booksHost),
              ),
              const ListTile(
                title: Text('Fake repositories'),
                subtitle: Text(Env.useFakes ? 'on (offline demo)' : 'off'),
              ),
              ListTile(
                title: const Text('Licences'),
                trailing: const Icon(Icons.chevron_right),
                onTap: () => showLicensePage(
                  context: context,
                  applicationName: 'Reading Tracker',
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
