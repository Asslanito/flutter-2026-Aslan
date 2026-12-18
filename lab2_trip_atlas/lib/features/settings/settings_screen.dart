import 'package:flutter/material.dart';
import 'package:provider/provider.dart';

import '../../core/routes.dart';
import '../auth/auth_model.dart';
import 'settings_model.dart';

class SettingsScreen extends StatelessWidget {
  const SettingsScreen({super.key});
  @override
  Widget build(BuildContext context) {
    final m = context.watch<SettingsModel>();
    return Scaffold(
      appBar: AppBar(title: const Text('Settings')),
      body: ListView(
        children: [
          SwitchListTile(
            title: const Text('Dark mode'),
            value: m.dark,
            onChanged: m.setDark,
          ),
          ListTile(
            title: const Text('Default country search'),
            subtitle: DropdownButton<String>(
              value: m.search ?? '',
              items: [
                for (final name in ['', 'Kazakhstan', 'Japan'])
                  DropdownMenuItem(
                    value: name,
                    child: Text(name.isEmpty ? 'All countries' : name),
                  ),
              ],
              onChanged: m.setSearch,
            ),
          ),
          ListTile(
            title: const Text('Profile photo'),
            onTap: () => Navigator.pushNamed(context, Routes.profile),
          ),
          ListTile(
            title: const Text('About'),
            onTap: () => Navigator.pushNamed(context, Routes.about),
          ),
          ListTile(
            title: const Text('Sign out'),
            onTap: () async {
              final nav = Navigator.of(context);
              await context.read<AuthModel>().logout();
              if (context.mounted) nav.popUntil((r) => r.isFirst);
            },
          ),
        ],
      ),
    );
  }
}
