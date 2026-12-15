import 'dart:async';
import 'dart:io';
import 'dart:convert';

import 'package:flutter/material.dart';
import 'package:flutter_test/flutter_test.dart';
import 'package:http/http.dart' as http;
import 'package:http/testing.dart';
import 'package:screen_club/core/api_client.dart';
import 'package:screen_club/core/errors.dart';
import 'package:screen_club/core/store.dart';
import 'package:screen_club/features/catalogue/model.dart';
import 'package:screen_club/features/catalogue/notifier.dart';
import 'package:screen_club/features/catalogue/repository.dart';
import 'package:screen_club/features/catalogue/screens.dart';

import '../support.dart';

class DelayedCatalogue extends FakeCatalogueRepository {
  final calls = <Completer<Results>>[];
  @override
  Future<Results> search(String query) {
    final pending = Completer<Results>();
    calls.add(pending);
    return pending.future;
  }
}

class FlakyCatalogue extends FakeCatalogueRepository {
  bool fail = true;
  @override
  Future<Results> search(String query) async {
    if (fail) throw const Server5xx(503);
    return super.search(query);
  }
}

void catalogueTests() {
  test('nullable network, HTML synopsis and round trip', () {
    const show = Show(2, 'North', [], summary: '<b>Sleep</b> &amp; dreams');
    final parsed = Show.fromJson(show.toJson());
    expect(parsed.network, isNull);
    expect(parsed.description, 'Sleep & dreams');
  });
  test('invalid nested network names identify the field', () {
    expect(
      () => Show.fromJson({
        'id': 2,
        'name': 'North',
        'genres': [],
        'network': <String, dynamic>{},
      }),
      throwsA(isA<BadResponse>().having((e) => e.field, 'field', 'name')),
    );
  });
  test('age uses minutes, hours and days', () {
    final date = DateTime.utc(2026);
    for (final entry in {
      0: 'less than a minute',
      10: '10 min',
      120: '2 h',
      2880: '2 d',
    }.entries) {
      expect(
        cacheAge(date, date.add(Duration(minutes: entry.key))),
        entry.value,
      );
    }
  });
  test('latest search wins and disposed requests stay silent', () async {
    final repo = DelayedCatalogue();
    final vm = CatalogueNotifier(repo);
    final old = vm.refresh();
    final newer = vm.refresh();
    repo.calls[1].complete(const Results([], 'latest'));
    await newer;
    repo.calls[0].complete(const Results([], 'old'));
    await old;
    expect(vm.results?.query, 'latest');
    final last = vm.refresh();
    vm.dispose();
    repo.calls.last.complete(const Results([], 'disposed'));
    await last;
    expect(vm.results?.query, 'latest');
  });
  test('server query, dated disk cache and online retry', () async {
    final dir = await Directory.systemTemp.createTemp('club-cache');
    addTearDown(() => dir.delete(recursive: true));
    var offline = false;
    final api = ApiClient(
      MockClient((req) async {
        if (offline) throw const SocketException('offline');
        expect(req.url.queryParameters['q'], 'North');
        return http.Response(
          jsonEncode([
            {'show': const Show(4, 'North', []).toJson()},
          ]),
          200,
        );
      }),
      'https://catalogue.invalid',
      () async {},
    );
    final repo = TvCatalogueRepository(
      api,
      JsonCache(directory: () async => dir),
    );
    expect((await repo.search('North')).cachedAt, isNull);
    offline = true;
    final cached = await repo.search('North');
    expect(cached.cachedAt, isNotNull);
    expect(cached.shows.single.id, 4);
    await expectLater(repo.search('South'), throwsA(isA<NoConnection>()));
    offline = false;
    expect((await repo.search('North')).cachedAt, isNull);
  });
  testWidgets('list shows 503, retries, then debounces an empty search', (
    tester,
  ) async {
    final repo = FlakyCatalogue();
    final vm = CatalogueNotifier(repo);
    await screen(tester, CatalogueScreen(vm, (_) {}));
    expect(find.byType(CircularProgressIndicator), findsOneWidget);
    await vm.refresh();
    await tester.pump();
    expect(find.textContaining('503'), findsOneWidget);
    repo.fail = false;
    await tester.tap(find.text('Retry'));
    await tester.pumpAndSettle();
    expect(find.text('Star Harbour'), findsOneWidget);
    await tester.enterText(find.byType(TextField), 'nothing');
    await tester.pump();
    expect(find.byType(CircularProgressIndicator), findsOneWidget);
    await tester.pump(const Duration(milliseconds: 351));
    await tester.pump();
    expect(find.text('Browse Star titles'), findsOneWidget);
    vm.dispose();
  });
}

