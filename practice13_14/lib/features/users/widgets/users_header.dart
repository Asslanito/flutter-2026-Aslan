import 'package:flutter/material.dart';

import '../../profile/profile_screen.dart';
import '../../settings/settings_screen.dart';

class UsersHeader extends StatelessWidget implements PreferredSizeWidget {
  const UsersHeader({super.key, this.city});
  final String? city;
  @override
  Size get preferredSize => const Size.fromHeight(kToolbarHeight);
  @override
  Widget build(BuildContext context) => AppBar(
    title: Text(city == null ? 'Users' : 'Users · $city'),
    actions: [
      for (final item in [
        (Icons.account_circle, 'Profile', const ProfileScreen()),
        (Icons.settings, 'Settings', const SettingsScreen()),
      ])
        IconButton(
          icon: Icon(item.$1),
          tooltip: item.$2,
          onPressed: () =>
              Navigator.of(context)
                  .push(MaterialPageRoute<void>(builder: (_) => item.$3)),
        ),
    ],
  );
}
