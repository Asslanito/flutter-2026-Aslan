import 'package:flutter/material.dart';
import 'package:url_launcher/url_launcher.dart';

import '../../core/routes.dart';
import '../trips/trip.dart';
import 'country.dart';

class CountryScreen extends StatelessWidget {
  const CountryScreen(this.country, {super.key});
  final Country country;
  Future<void> _open(BuildContext context) async {
    final url = Uri.tryParse(country.mapUrl ?? '');
    if (url != null && url.scheme == 'https' && await launchUrl(url)) return;
    if (context.mounted) {
      ScaffoldMessenger.of(
        context,
      ).showSnackBar(const SnackBar(content: Text('Could not open the map.')));
    }
  }

  @override
  Widget build(BuildContext context) => Scaffold(
    appBar: AppBar(title: Text(country.name.common)),
    body: ListView(
      padding: const EdgeInsets.all(20),
      children: [
        Text(
          country.name.official,
          style: Theme.of(context).textTheme.headlineSmall,
        ),
        for (final pair in [
          ('Region', country.region),
          ('Capital', country.capital ?? '—'),
          ('Population', country.population.toString()),
          ('Country code', country.code),
        ])
          ListTile(title: Text(pair.$1), subtitle: Text(pair.$2)),
        if (country.mapUrl != null)
          OutlinedButton.icon(
            onPressed: () => _open(context),
            icon: const Icon(Icons.map_outlined),
            label: const Text('Open map'),
          ),
        FilledButton(
          onPressed: () async {
            final saved = await Navigator.pushNamed<Trip>(
              context,
              Routes.form,
              arguments: country.name.common,
            );
            if (context.mounted && saved != null) {
              ScaffoldMessenger.of(
                context,
              ).showSnackBar(SnackBar(content: Text('Saved ${saved.country}')));
            }
          },
          child: const Text('Add to my trips'),
        ),
      ],
    ),
  );
}
