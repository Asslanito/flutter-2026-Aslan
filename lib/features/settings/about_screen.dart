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
  late final info = PackageInfo.fromPlatform();
  @override
  Widget build(BuildContext context) => Scaffold(
    appBar: AppBar(title: const Text('About')),
    body: ListView(
      children: [
        FutureBuilder<PackageInfo>(
          future: info,
          builder: (_, snapshot) => ListTile(
            title: Text(
              snapshot.hasData
                  ? 'Version ${snapshot.data?.version} (${snapshot.data?.buildNumber})'
                  : 'Version',
            ),
            subtitle: Text(
              kReleaseMode
                  ? 'release'
                  : kProfileMode
                  ? 'profile'
                  : 'debug',
            ),
          ),
        ),
        const ListTile(title: Text(Env.name), subtitle: Text(Env.host)),
        ListTile(
          title: const Text('Open-source licences'),
          onTap: () => showLicensePage(context: context),
        ),
      ],
    ),
  );
}
