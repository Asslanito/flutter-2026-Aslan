import 'package:flutter/material.dart';
import 'package:provider/provider.dart';
import 'package:shared_preferences/shared_preferences.dart';

import '../../core/api/api_client.dart';
import '../../core/env.dart';
import '../users/users_model.dart';

class DebugHostTile extends StatelessWidget {
  const DebugHostTile({super.key});
  @override
  Widget build(BuildContext context) {
    final client = context.watch<ApiClient>();
    return ListTile(
      title: const Text('Developer: API host'),
      subtitle: Text(client.host),
      onTap: () async {
        final host = await showDialog<String>(
          context: context,
          builder: (ctx) => SimpleDialog(
            title: const Text('Choose host'),
            children: [
              for (final option in {Env.host, 'example.invalid'})
                SimpleDialogOption(
                  onPressed: () => Navigator.pop(ctx, option),
                  child: Text(option),
                ),
            ],
          ),
        );
        if (host == null || !context.mounted) return;
        final users = context.read<UsersModel>();
        client.host = host;
        await SharedPreferencesAsync().setString('debugHost', host);
        await users.load();
      },
    );
  }
}
