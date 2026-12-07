import 'package:flutter/foundation.dart';
import 'package:flutter/material.dart';
import 'package:package_info_plus/package_info_plus.dart';

import '../../../core/app/app_info.dart';
import '../../../core/env.dart';

class AboutScreen extends StatefulWidget {
  const AboutScreen({super.key});

  @override
  State<AboutScreen> createState() => _AboutScreenState();
}

class _AboutScreenState extends State<AboutScreen> {
  // Created once here, not in build (a Future in build re-runs every frame).
  late final Future<PackageInfo> _info = PackageInfo.fromPlatform();

  static String get _mode => kReleaseMode
      ? 'release'
      : kProfileMode
      ? 'profile'
      : 'debug';

  @override
  Widget build(BuildContext context) {
    return Scaffold(
      appBar: AppBar(title: const Text('About')),
      body: FutureBuilder<PackageInfo>(
        future: _info,
        builder: (context, snapshot) {
          final info = snapshot.data;
          final version = info == null
              ? '…'
              : '${info.version} (${info.buildNumber})';
          return ListView(
            children: [
              const ListTile(
                leading: Icon(Icons.shopping_cart_checkout, size: 40),
                title: Text(AppInfo.name),
                subtitle: Text(AppInfo.tagline),
              ),
              ListTile(title: const Text('Version'), trailing: Text(version)),
              ListTile(title: const Text('Mode'), trailing: Text(_mode)),
              const ListTile(
                title: Text('Environment'),
                trailing: Text(Env.name),
              ),
              const ListTile(
                title: Text('Data'),
                trailing: Text(Env.useFakes ? 'fakes (offline)' : 'network'),
              ),
              const ListTile(
                title: Text('Catalogue host'),
                subtitle: Text(Env.catalogHost),
              ),
              const ListTile(
                title: Text('Plans host'),
                subtitle: Text(Env.plansHost),
              ),
              ListTile(
                title: const Text('Licences'),
                trailing: const Icon(Icons.chevron_right),
                onTap: () => showLicensePage(
                  context: context,
                  applicationName: AppInfo.name,
                  applicationVersion: version,
                ),
              ),
            ],
          );
        },
      ),
    );
  }
}
