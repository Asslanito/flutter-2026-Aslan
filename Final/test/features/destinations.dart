import 'dart:async';
import 'dart:convert';
import 'dart:io';

import 'package:flutter/material.dart';
import 'package:flutter_test/flutter_test.dart';
import 'package:http/http.dart' as http;
import 'package:http/testing.dart';
import 'package:screen_club/core/api_client.dart';
import 'package:screen_club/core/errors.dart';
import 'package:screen_club/core/store.dart';
import 'package:screen_club/features/catalogue/repository.dart';
import 'package:screen_club/features/destinations/model.dart';
import 'package:screen_club/features/destinations/notifier.dart';
import 'package:screen_club/features/destinations/repository.dart';
import 'package:screen_club/features/destinations/screens.dart';
import 'package:screen_club/features/programme/model.dart';
import 'package:screen_club/features/programme/notifier.dart';
import 'package:screen_club/features/programme/repository.dart';

import '../support.dart';

class DelayedDirectory implements DestinationRepository {
  Completer<CountryDirectory> pending = Completer<CountryDirectory>();
  @override
  Future<CountryDirectory> load() => pending.future;
}

void destinationTests() {
  test('country directory uses the Lab 2 endpoint, is cached separately and recovers', () async {
    final folder = await Directory.systemTemp.createTemp('tour-test');
    addTearDown(() => folder.delete(recursive: true));
    final shows = JsonCache(directory: () async => folder);
    await shows.write({'query': 'star'});
    var offline = false;
    final api = ApiClient(
      MockClient((req) async {
        expect(req.url.path, '/v3.1/all');
        expect(req.url.queryParameters['fields'], contains('cca3'));
        if (offline) throw const SocketException('offline');
        return http.Response(
          jsonEncode([
            {
              'name': {'common': 'Kazakhstan'},
              'cca3': 'KAZ',
              'region': 'Asia',
              'capital': ['Astana'],
            },
          ]),
          200,
        );
      }),
      'https://countries.invalid',
      () async {},
    );
    final vm = DestinationsNotifier(
      HttpDestinationRepository(
        api,
        JsonCache(directory: () async => folder, fileName: 'countries.json'),
      ),
    );
    await vm.refresh();
    expect(vm.visible.single.capital, 'Astana');
    offline = true;
    await vm.refresh();
    expect(vm.directory.cachedAt, isNotNull);
    expect((await shows.read()), {'query': 'star'});
    vm.search(' kaz ');
    expect(vm.visible.single.code, 'KAZ');
    vm.search('Europe');
    expect(vm.visible, isEmpty);
    offline = false;
    await vm.refresh();
    expect(vm.directory.cachedAt, isNull);
  });
  test('destination requests finish safely after disposal', () async {
    final repo = DelayedDirectory();
    final vm = DestinationsNotifier(repo);
    var changes = 0;
    vm.addListener(() => changes++);
    final pending = vm.refresh();
    vm.dispose();
    repo.pending.complete((countries: <Country>[], cachedAt: null));
    await pending;
    expect(changes, 1);
  });
  test('legacy discussions and tour stops survive a CRUD round trip', () {
    const legacy = Screening(
      '1',
      1,
      'Harbour',
      '2027-02-01',
      'Who is speaking?',
    );
    expect(
      Screening.fromJson({'id': '1', ...legacy.toJson()}).countryCode,
      isNull,
    );
    const tour = Screening(
      '',
      1,
      'Harbour',
      '2027-02-01',
      'Who is speaking?',
      countryCode: 'KAZ',
      countryName: 'Kazakhstan',
    );
    final saved = tour.withId('2');
    expect(
      Screening.fromJson({'id': saved.id, ...saved.toJson()}).itineraryLabel,
      '2027-02-01 · Kazakhstan',
    );
  });
  testWidgets(
    'destinations show loading, offline error, retry, empty search and data',
    (tester) async {
      final repo = DelayedDirectory();
      final vm = DestinationsNotifier(repo);
      final programme = ProgrammeNotifier(
        FakeProgrammeRepository(),
        FakeCatalogueRepository(),
      );
      final pending = vm.refresh();
      await screen(tester, DestinationsScreen(vm, programme, (_) {}));
      expect(find.byType(LinearProgressIndicator), findsOneWidget);
      repo.pending.completeError(const NoConnection());
      await pending;
      await tester.pump();
      expect(find.text('Retry'), findsOneWidget);
      repo.pending = Completer<CountryDirectory>();
      await tester.tap(find.text('Retry'));
      await tester.pump();
      repo.pending.complete(await const FakeDestinationRepository().load());
      await tester.pump();
      await tester.enterText(find.byType(TextField), 'unknown');
      await tester.pump();
      expect(find.text('Clear search'), findsOneWidget);
      await tester.tap(find.text('Clear search'));
      await tester.pump();
      expect(find.text('Kazakhstan'), findsOneWidget);
    },
  );
  testWidgets('country card lists only its own programme stops', (
    tester,
  ) async {
    final vm = ProgrammeNotifier(
      FakeProgrammeRepository(),
      FakeCatalogueRepository(),
    );
    await vm.save(
      const Screening(
        '',
        1,
        'Japan screening',
        '2027-01-01',
        'Who changed?',
        countryCode: 'JPN',
        countryName: 'Japan',
      ),
    );
    await vm.save(
      const Screening(
        '',
        2,
        'Other screening',
        '2027-01-01',
        'What changed?',
        countryCode: 'KAZ',
        countryName: 'Kazakhstan',
      ),
    );
    await screen(
      tester,
      DestinationScreen(
        const Country('JPN', 'Japan', 'Asia', 'Tokyo'),
        vm,
        (_) {},
      ),
    );
    expect(find.text('Japan screening'), findsOneWidget);
    expect(find.text('Other screening'), findsNothing);
  });
}
