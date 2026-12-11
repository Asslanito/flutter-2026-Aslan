import 'package:flutter/material.dart';

import '../../core/widgets.dart';
import '../catalogue/model.dart' show cacheAge;
import '../programme/notifier.dart';
import '../programme/screens.dart';
import 'model.dart';
import 'notifier.dart';

class DestinationsScreen extends StatefulWidget {
  const DestinationsScreen(
    this.directory,
    this.programme,
    this.plan, {
    super.key,
  });
  final DestinationsNotifier directory;
  final ProgrammeNotifier programme;
  final ValueChanged<Country> plan;
  @override
  State<DestinationsScreen> createState() => _DestinationsState();
}

class _DestinationsState extends State<DestinationsScreen> {
  late final input = TextEditingController(text: widget.directory.query);
  @override
  void dispose() {
    input.dispose();
    super.dispose();
  }

  Widget tile(Country country) => ListTile(
    title: Text(country.name),
    subtitle: Text(country.region),
    trailing: Text(country.code),
    onTap: () => openPage<void>(
      context,
      DestinationScreen(country, widget.programme, widget.plan),
    ),
  );
  Widget rows(List<Country> countries) => SliverLayoutBuilder(
    builder: (_, constraints) {
      final columns = constraints.crossAxisExtent >= 600 ? 2 : 1;
      return SliverList.builder(
        itemCount: (countries.length / columns).ceil(),
        itemBuilder: (_, row) {
          final start = row * columns;
          return Row(
            crossAxisAlignment: CrossAxisAlignment.start,
            children: [
              for (var i = start; i < start + columns; i++)
                Expanded(
                  child: i < countries.length
                      ? tile(countries[i])
                      : const SizedBox.shrink(),
                ),
            ],
          );
        },
      );
    },
  );
  @override
  Widget build(BuildContext context) => ListenableBuilder(
    listenable: widget.directory,
    builder: (_, _) {
      final vm = widget.directory;
      final countries = vm.visible;
      return SafeArea(
        child: RefreshIndicator(
          onRefresh: vm.refresh,
          child: CustomScrollView(
            physics: const AlwaysScrollableScrollPhysics(),
            slivers: [
              SliverPadding(
                padding: const EdgeInsets.all(12),
                sliver: SliverList.list(
                  children: [
                    TextField(
                      controller: input,
                      onChanged: vm.search,
                      decoration: const InputDecoration(
                        labelText: 'Find a country or region',
                        prefixIcon: Icon(Icons.search),
                      ),
                    ),
                    if (vm.loading)
                      const LinearProgressIndicator()
                    else if (vm.error case final e?)
                      ErrorPanel(e, vm.refresh)
                    else ...[
                      if (vm.directory.cachedAt case final date?)
                        Notice(
                          'Offline · destinations saved ${cacheAge(date, DateTime.now())} ago',
                          'Retry',
                          vm.refresh,
                        ),
                      if (countries.isEmpty)
                        if (vm.query.isEmpty)
                          Notice(
                            'No destinations available.',
                            'Retry',
                            vm.refresh,
                          )
                        else
                          Notice('No matching countries.', 'Clear search', () {
                            input.clear();
                            vm.search('');
                          }),
                    ],
                  ],
                ),
              ),
              if (!vm.loading && vm.error == null) rows(countries),
            ],
          ),
        ),
      );
    },
  );
}

class DestinationScreen extends StatelessWidget {
  const DestinationScreen(this.country, this.programme, this.plan, {super.key});
  final Country country;
  final ProgrammeNotifier programme;
  final ValueChanged<Country> plan;
  @override
  Widget build(BuildContext context) => Scaffold(
    appBar: AppBar(title: Text(country.name)),
    body: PageBody([
      AdaptivePair(
        Column(
          crossAxisAlignment: CrossAxisAlignment.start,
          children: [
            Text(
              country.region,
              style: Theme.of(context).textTheme.headlineSmall,
            ),
            if (country.capital case final capital?) Text('Capital · $capital'),
            Text('Country code · ${country.code}'),
          ],
        ),
        FilledButton.icon(
          icon: const Icon(Icons.add_location_alt_outlined),
          onPressed: () => plan(country),
          label: const Text('Plan a screening here'),
        ),
      ),
      const Divider(),
      Text('Tour stops', style: Theme.of(context).textTheme.titleLarge),
      ListenableBuilder(
        listenable: programme,
        builder: (_, _) {
          if (programme.loading) return const LinearProgressIndicator();
          if (programme.error case final error?)
            return ErrorPanel(error, programme.refresh);
          final stops = programme.items.where(
            (item) => item.countryCode == country.code,
          );
          if (stops.isEmpty)
            return const Text('No screenings scheduled here yet.');
          return Column(
            children: [
              for (final stop in stops)
                ListTile(
                  title: Text(stop.showName),
                  subtitle: Text(stop.day),
                  onTap: () =>
                      openPage<void>(context, ScreeningScreen(programme, stop)),
                ),
            ],
          );
        },
      ),
    ]),
  );
}
