import 'package:flutter/material.dart';
import 'package:http/http.dart' as http;

import 'app.dart';
import 'core/api_client.dart';
import 'core/env.dart';
import 'core/store.dart';
import 'features/catalogue/repository.dart';
import 'features/destinations/repository.dart';
import 'features/profile/notifier.dart';
import 'features/profile/repository.dart';
import 'features/programme/repository.dart';

void main() {
  WidgetsFlutterBinding.ensureInitialized();
  final prefs = Preferences();
  final session = SecureSession();
  final profile = ProfileNotifier(
    Env.fake
        ? FakeProfileRepository(prefs, session)
        : DeviceProfileRepository(prefs, session),
  );
  final transport = http.Client();
  final tv = ApiClient(transport, Env.catalogue, profile.expired);
  final club = ApiClient(
    transport,
    Env.collection,
    profile.expired,
    token: () => profile.token,
  );
  runApp(
    ClubApp(
      profile,
      Env.fake
          ? FakeCatalogueRepository()
          : TvCatalogueRepository(tv, JsonCache()),
      Env.fake ? FakeProgrammeRepository() : MockoonProgrammeRepository(club),
      Env.fake
          ? const FakeDestinationRepository()
          : HttpDestinationRepository(
              ApiClient(transport, Env.countries, profile.expired),
              JsonCache(fileName: 'countries.json'),
            ),
    ),
  );
  profile.restore();
}
