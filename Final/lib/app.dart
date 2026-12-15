import 'package:flutter/material.dart';

import 'core/widgets.dart';
import 'features/destinations/model.dart';
import 'features/destinations/repository.dart';
import 'features/destinations/notifier.dart';
import 'features/destinations/screens.dart';
import 'features/catalogue/model.dart';
import 'features/catalogue/notifier.dart';
import 'features/catalogue/repository.dart';
import 'features/catalogue/screens.dart';
import 'features/profile/notifier.dart';
import 'features/profile/screens.dart';
import 'features/programme/model.dart';
import 'features/programme/notifier.dart';
import 'features/programme/repository.dart';
import 'features/programme/screens.dart';

class ClubApp extends StatelessWidget {
  const ClubApp(
    this.profile,
    this.catalogue,
    this.programme,
    this.destinations, {
    super.key,
  });
  final ProfileNotifier profile;
  final CatalogueRepository catalogue;
  final ProgrammeRepository programme;
  final DestinationRepository destinations;
  ThemeData theme(Brightness brightness) => ThemeData(
    colorScheme: ColorScheme.fromSeed(
      seedColor: const Color(0xff16475b),
      brightness: brightness,
    ),
    useMaterial3: true,
    inputDecorationTheme: const InputDecorationTheme(
      border: OutlineInputBorder(),
    ),
  );
  @override
  Widget build(BuildContext context) => ListenableBuilder(
    listenable: profile,
    builder: (_, _) => MaterialApp(
      key: ValueKey(profile.token != null),
      title: 'Screen Club',
      debugShowCheckedModeBanner: false,
      theme: theme(Brightness.light),
      darkTheme: theme(Brightness.dark),
      themeMode: ThemeMode.values.byName(profile.profile.theme.name),
      home: profile.starting
          ? Scaffold(
              body: Center(
                child: profile.error == null
                    ? const CircularProgressIndicator()
                    : Notice(
                        'Could not open your profile.',
                        'Retry',
                        profile.restore,
                      ),
              ),
            )
          : profile.token == null
          ? LoginScreen(profile)
          : ClubHome(profile, catalogue, programme, destinations),
    ),
  );
}

class ClubHome extends StatefulWidget {
  const ClubHome(
    this.profile,
    this.catalogue,
    this.programme,
    this.destinations, {
    super.key,
  });
  final ProfileNotifier profile;
  final CatalogueRepository catalogue;
  final ProgrammeRepository programme;
  final DestinationRepository destinations;
  @override
  State<ClubHome> createState() => _HomeState();
}

class _HomeState extends State<ClubHome> {
  late final CatalogueNotifier catalogue;
  late final ProgrammeNotifier programme;
  late final DestinationsNotifier destinations;
  int selected = 0;
  static const titles = ['Discover', 'Programme', 'Destinations', 'Profile'];
  static const icons = [
    Icons.movie_filter_outlined,
    Icons.event_outlined,
    Icons.public,
    Icons.person_outline,
  ];
  @override
  void initState() {
    super.initState();
    destinations = DestinationsNotifier(widget.destinations)..refresh();
    catalogue = CatalogueNotifier(widget.catalogue)..refresh();
    programme = ProgrammeNotifier(widget.programme, widget.catalogue)
      ..refresh();
  }

  @override
  void dispose() {
    catalogue.dispose();
    programme.dispose();
    destinations.dispose();
    super.dispose();
  }

  void plan(Country country) {
    openPage<void>(
      context,
      Scaffold(
        appBar: AppBar(title: Text('Screening in ${country.name}')),
        body: CatalogueScreen(catalogue, (show) => schedule(show, country)),
      ),
    );
  }

  Future<void> schedule(Show show, [Country? country]) async {
    final today = DateTime.now().toIso8601String().split('T').first;
    final saved = await openPage<bool>(
      context,
      ScreeningForm(
        programme,
        Screening(
          '',
          show.id,
          show.name,
          today,
          '',
          countryCode: country?.code,
          countryName: country?.name,
        ),
      ),
    );
    if (saved == true && mounted) {
      Navigator.popUntil(context, (route) => route.isFirst);
      // save() already refreshed the programme.
      setState(() => selected = 1);
    }
  }

  void select(int i) {
    setState(() => selected = i);
    if (i == 1) programme.refresh();
  }

  List<Widget> destinationActions() => [
    ListenableBuilder(
      listenable: programme,
      builder: (_, _) => IconButton(
        tooltip: 'Club itinerary',
        onPressed: () => select(1),
        icon: Badge.count(
          count: programme.items.length,
          isLabelVisible: programme.items.isNotEmpty && programme.error == null,
          child: const Icon(Icons.event_outlined),
        ),
      ),
    ),
    IconButton(
      tooltip: 'Appearance',
      onPressed: () => openPage<void>(context, SettingsScreen(widget.profile)),
      icon: const Icon(Icons.settings_outlined),
    ),
  ];
  @override
  Widget build(BuildContext context) => Scaffold(
    appBar: AppBar(
      title: Text(titles[selected]),
      actions: selected == 0 || selected == 2 ? destinationActions() : null,
    ),
    drawer: Drawer(
      child: SafeArea(
        child: ListView(
          children: [
            Padding(
              padding: const EdgeInsets.all(20),
              child: Text(
                'Screen Club',
                style: Theme.of(context).textTheme.headlineSmall,
              ),
            ),
            for (var i = 0; i < titles.length; i++)
              ListTile(
                leading: Icon(icons[i]),
                title: Text(titles[i]),
                selected: i == selected,
                onTap: () {
                  Navigator.pop(context);
                  select(i);
                },
              ),
          ],
        ),
      ),
    ),
    body: switch (selected) {
      0 => CatalogueScreen(catalogue, schedule),
      2 => DestinationsScreen(destinations, programme, plan),
      1 => ProgrammeScreen(programme, () => select(0)),
      _ => ListenableBuilder(
        listenable: widget.profile,
        builder: (_, _) => ProfileScreen(widget.profile),
      ),
    },
  );
}
