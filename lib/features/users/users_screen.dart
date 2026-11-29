import 'widgets/user_list.dart';
import 'widgets/loading_view.dart';
import 'widgets/offline.dart';
import 'widgets/server_error.dart';
import 'widgets/generic_error.dart';
import 'widgets/message_view.dart';
import 'package:flutter/material.dart';
import 'package:provider/provider.dart';

import '../../core/api/api_exception.dart';
import '../profile/profile_screen.dart';
import '../settings/settings_model.dart';
import '../settings/settings_screen.dart';
import 'new_user_screen.dart';


import 'users_model.dart';

class UsersScreen extends StatelessWidget {
  const UsersScreen({super.key});

  @override
  Widget build(BuildContext context) {
    final m = context.watch<UsersModel>();
    final city = context.select<SettingsModel, String?>((s) => s.city);
    final shown = city == null
        ? m.items
        : [
            for (final u in m.items)
              if (u.address.city == city) u,
          ];

    final Widget body = m.loading
        ? const LoadingView()
        : switch (m.error) {
            null => UserList(items: shown),
            NoConnectionException() => Offline(onRetry: m.load),
            NotFoundException() || UnauthorizedException() => MessageView(
                icon: Icons.block,
                title: 'The server rejected the request.',
                onRetry: m.load,
              ),
            ServerException(:final status) =>
              ServerError(status, onRetry: m.load),
            BadResponseException() => const GenericError(),
          };

    return Scaffold(
      appBar: AppBar(
        title: Text(city == null ? 'Users' : 'Users · $city'),
        actions: [
          IconButton(
            icon: const Icon(Icons.account_circle),
            onPressed: () => Navigator.of(context).push(
              MaterialPageRoute<void>(builder: (_) => const ProfileScreen()),
            ),
          ),
          IconButton(
            icon: const Icon(Icons.settings),
            onPressed: () => Navigator.of(context).push(
              MaterialPageRoute<void>(builder: (_) => const SettingsScreen()),
            ),
          ),
        ],
      ),
      body: Column(
        children: [
          if (m.fromCache && m.error == null)
            MaterialBanner(
              content: const Text('Saved data · no connection'),
              actions: [
                TextButton(onPressed: m.load, child: const Text('Retry')),
              ],
            ),
          Expanded(child: RefreshIndicator(onRefresh: m.load, child: body)),
        ],
      ),
      floatingActionButton: FloatingActionButton(
        onPressed: () => Navigator.of(context).push(
          MaterialPageRoute<void>(builder: (_) => const NewUserScreen()),
        ),
        child: const Icon(Icons.add),
      ),
    );
  }
}
