import 'dart:io';

import 'package:flutter/material.dart';

import '../../core/env.dart';
import '../../core/widgets.dart';
import 'model.dart';
import 'notifier.dart';

class LoginScreen extends StatefulWidget {
  const LoginScreen(this.profile, {super.key});
  final ProfileNotifier profile;
  @override
  State<LoginScreen> createState() => _LoginState();
}

class _LoginState extends State<LoginScreen> {
  final form = GlobalKey<FormState>();
  String login = '', password = '';
  @override
  Widget build(BuildContext context) => Scaffold(
    appBar: AppBar(title: const Text('Screen Club')),
    body: PageBody([
      Form(
        key: form,
        child: Column(
          crossAxisAlignment: CrossAxisAlignment.start,
          children: [
            const Icon(Icons.local_movies_outlined, size: 56),
            const SizedBox(height: 20),
            Text(
              'Plan your next screening',
              style: Theme.of(context).textTheme.headlineMedium,
            ),
            const Text(
              'Demo sign-in accepts any login and password. Use made-up details.',
            ),
            const SizedBox(height: 20),
            TextFormField(
              decoration: const InputDecoration(labelText: 'Login'),
              validator: validateLogin,
              textInputAction: TextInputAction.next,
              onChanged: (s) => login = s,
            ),
            const SizedBox(height: 12),
            TextFormField(
              decoration: const InputDecoration(labelText: 'Password'),
              validator: validatePassword,
              obscureText: true,
              autocorrect: false,
              enableSuggestions: false,
              textInputAction: TextInputAction.done,
              onChanged: (s) => password = s,
              onFieldSubmitted: (_) => submit(),
            ),
            if (widget.profile.error case final error?) Text(error),
            const SizedBox(height: 12),
            FilledButton(
              onPressed: widget.profile.busy ? null : submit,
              child: const Text('Sign in'),
            ),
          ],
        ),
      ),
    ]),
  );
  void submit() {
    if (form.currentState?.validate() == true)
      widget.profile.login(login, password);
  }
}

class ProfileScreen extends StatelessWidget {
  const ProfileScreen(this.controller, {super.key});
  final ProfileNotifier controller;
  Widget portrait(String? photo) {
    if (photo == null || photo == 'demo')
      return Icon(
        photo == 'demo' ? Icons.face : Icons.account_circle_outlined,
        size: 80,
      );
    return Image.file(
      File(photo),
      width: 96,
      height: 96,
      fit: BoxFit.cover,
      errorBuilder: (_, _, _) => const Icon(Icons.person, size: 80),
    );
  }

  Future<void> replacePortrait(BuildContext context) async {
    if (controller.profile.photo != null &&
        !await confirm(context, 'Replace portrait?', 'Replace')) {
      return;
    }
    if (context.mounted) await controller.photo();
  }

  @override
  Widget build(BuildContext context) {
    final photo = controller.profile.photo;
    return PageBody([
      AdaptivePair(
        Column(
          crossAxisAlignment: CrossAxisAlignment.start,
          children: [
            portrait(photo),
            const SizedBox(height: 12),
            Text(
              'Club organiser',
              style: Theme.of(context).textTheme.headlineSmall,
            ),
            OutlinedButton.icon(
              icon: const Icon(Icons.camera_alt_outlined),
              onPressed: controller.busy
                  ? null
                  : () => replacePortrait(context),
              label: Text(Env.fake ? 'Use demo portrait' : 'Take portrait'),
            ),
            if (controller.error case final e?) Text(e),
          ],
        ),
        Column(
          children: [
            ListTile(
              title: const Text('Appearance'),
              trailing: const Icon(Icons.chevron_right),
              onTap: () => openPage<void>(context, SettingsScreen(controller)),
            ),
            ListTile(
              title: const Text('About Screen Club'),
              trailing: const Icon(Icons.chevron_right),
              onTap: () => openPage<void>(context, const AboutScreen()),
            ),
            ListTile(
              title: const Text('Sign out'),
              onTap: controller.busy
                  ? null
                  : () async {
                      if (await confirm(
                            context,
                            'Sign out of Screen Club?',
                            'Sign out',
                          ) &&
                          context.mounted)
                        await controller.logout();
                    },
            ),
          ],
        ),
      ),
    ]);
  }
}

class SettingsScreen extends StatelessWidget {
  const SettingsScreen(this.controller, {super.key});
  final ProfileNotifier controller;
  @override
  Widget build(BuildContext context) => ListenableBuilder(
    listenable: controller,
    builder: (_, _) => Scaffold(
      appBar: AppBar(title: const Text('Appearance')),
      body: PageBody([
        for (final mode in ClubTheme.values)
          ListTile(
            title: Text(mode.name),
            trailing: controller.profile.theme == mode
                ? const Icon(Icons.check)
                : null,
            onTap: controller.busy ? null : () => controller.setTheme(mode),
          ),
        if (controller.error case final e?) Text(e),
      ]),
    ),
  );
}

class AboutScreen extends StatelessWidget {
  const AboutScreen({super.key});
  @override
  Widget build(BuildContext context) => Scaffold(
    appBar: AppBar(title: const Text('About Screen Club')),
    body: PageBody([
      for (final item in {
        'Version': Env.version,
        'Mode': Env.fake ? 'Fake' : 'Real',
        'Environment': Env.name,
        'Destinations host': Env.countriesHost,
        'Catalogue host': Uri.parse(Env.catalogue).authority,
        'Programme host': Uri.parse(Env.collection).authority,
        'Catalogue credit': 'TVmaze · CC BY-SA · https://www.tvmaze.com',
      }.entries)
        ListTile(title: Text(item.key), subtitle: SelectableText(item.value)),
    ]),
  );
}
