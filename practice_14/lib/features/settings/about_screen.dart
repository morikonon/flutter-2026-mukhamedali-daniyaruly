import 'package:flutter/foundation.dart';
import 'package:flutter/material.dart';
import 'package:package_info_plus/package_info_plus.dart';

import '../../core/env.dart';

class AboutScreen extends StatefulWidget {
  const AboutScreen({super.key});

  @override
  State<AboutScreen> createState() => _AboutScreenState();
}

class _AboutScreenState extends State<AboutScreen> {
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
          return ListView(
            children: [
              ListTile(
                title: const Text('Version'),
                subtitle: Text(
                  info == null ? '…' : '${info.version} (${info.buildNumber})',
                ),
              ),
              const ListTile(title: Text('Build mode'), subtitle: Text(_mode)),
              const ListTile(
                title: Text('Environment'),
                subtitle: Text(Env.name),
              ),
              const ListTile(title: Text('API host'), subtitle: Text(Env.host)),
              ListTile(
                leading: const Icon(Icons.description),
                title: const Text('Licences'),
                onTap: () => showLicensePage(
                  context: context,
                  applicationName: 'Users',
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
