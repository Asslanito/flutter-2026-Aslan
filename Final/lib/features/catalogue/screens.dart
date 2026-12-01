import 'package:flutter/material.dart';

import '../../core/widgets.dart';
import 'model.dart';
import 'notifier.dart';

class CatalogueScreen extends StatefulWidget {
  const CatalogueScreen(this.controller, this.schedule, {super.key});
  final CatalogueNotifier controller;
  final ValueChanged<Show> schedule;
  @override
  State<CatalogueScreen> createState() => _CatalogueState();
}

class _CatalogueState extends State<CatalogueScreen> {
  late final input = TextEditingController(text: widget.controller.query);
  @override
  void dispose() {
    input.dispose();
    super.dispose();
  }

  void reset() {
    input.text = 'star';
    widget.controller.search('star');
  }

  @override
  Widget build(BuildContext context) => ListenableBuilder(
    listenable: widget.controller,
    builder: (_, _) => PageBody([
      TextField(
        controller: input,
        decoration: const InputDecoration(
          labelText: 'Search series',
          prefixIcon: Icon(Icons.search),
        ),
        onChanged: widget.controller.search,
      ),
      const SizedBox(height: 12),
      ...results(),
    ]),
  );
  List<Widget> results() {
    final state = widget.controller;
    if (state.loading)
      return [const Center(child: CircularProgressIndicator())];
    if (state.error case final error?)
      return [ErrorPanel(error, state.refresh)];
    final data = state.results;
    return [
      if (data?.cachedAt case final saved?)
        Notice(
          'Offline · cached results for “${data?.query}” · ${cacheAge(saved, DateTime.now())} old',
          'Retry',
          state.refresh,
        ),
      if (data == null || data.shows.isEmpty)
        Notice(
          'No series found. Try a different title.',
          'Browse Star titles',
          reset,
        )
      else
        for (final show in data.shows)
          Card(
            child: ListTile(
              title: Text(show.name),
              subtitle: Text(show.genres.join(' · ')),
              trailing: const Icon(Icons.chevron_right),
              onTap: () =>
                  openPage<void>(context, ShowScreen(show, widget.schedule)),
            ),
          ),
    ];
  }
}

class ShowScreen extends StatelessWidget {
  const ShowScreen(this.show, this.schedule, {super.key});
  final Show show;
  final ValueChanged<Show> schedule;
  @override
  Widget build(BuildContext context) => Scaffold(
    appBar: AppBar(title: const Text('Series details')),
    body: PageBody([
      AdaptivePair(
        Column(
          crossAxisAlignment: CrossAxisAlignment.start,
          children: [
            const Icon(Icons.movie_filter_outlined, size: 54),
            Text(show.name, style: Theme.of(context).textTheme.headlineMedium),
            Text([...show.genres, ?show.network].join(' · ')),
          ],
        ),
        Column(
          crossAxisAlignment: CrossAxisAlignment.start,
          children: [
            Text(show.description),
            const SizedBox(height: 20),
            FilledButton.icon(
              onPressed: () => schedule(show),
              icon: const Icon(Icons.event_outlined),
              label: const Text('Schedule discussion'),
            ),
          ],
        ),
      ),
    ]),
  );
}
