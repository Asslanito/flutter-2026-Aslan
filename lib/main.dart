import 'package:flutter/foundation.dart';
import 'package:flutter/material.dart';
import 'package:provider/provider.dart';
import 'package:shared_preferences/shared_preferences.dart';

import 'core/api/api_client.dart';
import 'core/env.dart';
import 'core/routes.dart';
import 'core/storage/secure_store.dart';
import 'features/auth/auth_model.dart';
import 'features/auth/login_screen.dart';
import 'features/settings/settings_model.dart';
import 'features/settings/settings_screen.dart';
import 'features/settings/about_screen.dart';
import 'features/profile/profile_screen.dart';
import 'features/catalogue/catalogue_repository.dart';
import 'features/catalogue/http_catalogue_repository.dart';
import 'features/catalogue/fake_catalogue_repository.dart';
import 'features/catalogue/country.dart';
import 'features/catalogue/country_cache.dart';
import 'features/catalogue/catalogue_model.dart';
import 'features/catalogue/catalogue_screen.dart';
import 'features/catalogue/country_screen.dart';
import 'features/trips/trip.dart';
import 'features/trips/trip_repository.dart';
import 'features/trips/http_trip_repository.dart';
import 'features/trips/fake_trip_repository.dart';
import 'features/trips/trips_model.dart';
import 'features/trips/trips_screen.dart';
import 'features/trips/trip_form.dart';

Future<void> main() async {
  WidgetsFlutterBinding.ensureInitialized();
  final prefs = SharedPreferencesAsync();
  final settings = SettingsModel(
    prefs,
    dark: await prefs.getBool('darkMode') ?? false,
    search: await prefs.getString('initialSearch'),
    avatarPath: await prefs.getString('avatarPath'),
  );
  final store = SecureStore();
  final auth = AuthModel(store, token: await store.readToken());
  final CatalogueRepository countries = Env.useFakes
      ? FakeCatalogueRepository()
      : HttpCatalogueRepository(ApiClient.live(Env.host), CountryCache());
  final host = Env.tripsHost.isEmpty && kDebugMode
      ? '10.0.2.2:3000'
      : Env.tripsHost;
  final TripRepository trips = Env.useFakes
      ? FakeTripRepository()
      : HttpTripRepository(
          ApiClient.live(host, store: store, local: kDebugMode),
        );
  runApp(
    MultiProvider(
      providers: [
        ChangeNotifierProvider.value(value: settings),
        ChangeNotifierProvider.value(value: auth),
        ChangeNotifierProvider(
          create: (_) => CatalogueModel(countries)..load(settings.search),
        ),
        ChangeNotifierProxyProvider<AuthModel, TripsModel>(
          create: (_) => TripsModel(trips),
          update: (_, auth, previous) {
            final model = previous ?? TripsModel(trips);
            model.setSession(auth.signedIn);
            return model;
          },
        ),
      ],
      child: const TripAtlas(),
    ),
  );
}

class TripAtlas extends StatelessWidget {
  const TripAtlas({super.key});
  @override
  Widget build(BuildContext context) {
    final dark = context.select<SettingsModel, bool>((s) => s.dark);
    final signedIn = context.select<AuthModel, bool>((a) => a.signedIn);
    return MaterialApp(
      title: 'Trip Atlas',
      theme: ThemeData(colorSchemeSeed: const Color(0xff16475b)),
      darkTheme: ThemeData(
        brightness: Brightness.dark,
        colorSchemeSeed: const Color(0xff16475b),
      ),
      themeMode: dark ? ThemeMode.dark : ThemeMode.light,
      home: signedIn ? const CatalogueScreen() : const LoginScreen(),
      routes: {
        Routes.trips: (_) => const TripsScreen(),
        Routes.settings: (_) => const SettingsScreen(),
        Routes.profile: (_) => const ProfileScreen(),
        Routes.about: (_) => const AboutScreen(),
      },
      onGenerateRoute: (route) {
        final data = route.arguments;
        if (route.name == Routes.detail && data is Country) {
          return MaterialPageRoute<void>(
            settings: route,
            builder: (_) => CountryScreen(data),
          );
        }
        if (route.name == Routes.form) {
          return MaterialPageRoute<Trip>(
            settings: route,
            builder: (_) => TripForm(
              original: data is Trip ? data : null,
              country: data is String ? data : null,
            ),
          );
        }
        return null;
      },
    );
  }
}
