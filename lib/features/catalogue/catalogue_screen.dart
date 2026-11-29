import 'package:flutter/material.dart';
import 'package:provider/provider.dart';

import '../../core/routes.dart';
import '../../core/widgets/list_state_view.dart';
import 'trip_badge.dart';
import 'country_results.dart';
import 'catalogue_model.dart';

class CatalogueScreen extends StatefulWidget {
  const CatalogueScreen({super.key});
  @override
  State<CatalogueScreen> createState() => _CatalogueScreenState();
}

class _CatalogueScreenState extends State<CatalogueScreen> {
  late final search = TextEditingController(
    text: context.read<CatalogueModel>().query,
  );
  @override
  void dispose() {
    search.dispose();
    super.dispose();
  }

  @override
  Widget build(BuildContext context) {
    final m = context.watch<CatalogueModel>();
    return Scaffold(
      appBar: AppBar(
        title: const Text('Trip Atlas'),
        actions: [
          IconButton(
            tooltip: 'My trips',
            icon: const TripBadge(),
            onPressed: () => Navigator.pushNamed(context, Routes.trips),
          ),
          IconButton(
            tooltip: 'Settings',
            icon: const Icon(Icons.settings),
            onPressed: () => Navigator.pushNamed(context, Routes.settings),
          ),
        ],
      ),
      body: Column(
        children: [
          Padding(
            padding: const EdgeInsets.all(12),
            child: TextField(
              controller: search,
              textInputAction: TextInputAction.search,
              onSubmitted: m.load,
              decoration: const InputDecoration(
                prefixIcon: Icon(Icons.search),
                labelText: 'Search countries',
              ),
            ),
          ),
          if (m.stale)
            MaterialBanner(
              content: const Text('Saved countries · offline'),
              actions: [
                TextButton(onPressed: m.load, child: const Text('Refresh')),
              ],
            ),
          Expanded(
            child: ListStateView(
              loading: m.loading,
              error: m.error,
              empty: m.items.isEmpty,
              emptyLabel: 'No countries match this search.',
              emptyAction: 'Show all countries',
              onEmpty: () {
                search.clear();
                m.load('');
              },
              retry: m.load,
              child: CountryResults(model: m),
            ),
          ),
        ],
      ),
    );
  }
}
