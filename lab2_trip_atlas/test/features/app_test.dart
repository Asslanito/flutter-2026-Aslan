import 'dart:convert';
import 'dart:io';

import 'package:flutter/material.dart';
import 'package:flutter_test/flutter_test.dart';
import 'package:provider/provider.dart';
import 'package:http/http.dart' as http;
import 'package:http/testing.dart';
import 'package:trip_atlas/core/api/api_client.dart';
import 'package:trip_atlas/core/api/api_exception.dart';
import 'package:trip_atlas/features/catalogue/country.dart';
import 'package:trip_atlas/features/catalogue/fake_catalogue_repository.dart';
import 'package:trip_atlas/features/catalogue/catalogue_model.dart';
import 'package:trip_atlas/features/catalogue/catalogue_screen.dart';
import 'package:trip_atlas/features/trips/trip.dart';
import 'package:trip_atlas/features/trips/fake_trip_repository.dart';
import 'package:trip_atlas/features/trips/http_trip_repository.dart';
import 'package:trip_atlas/features/trips/trips_model.dart';
import 'package:trip_atlas/features/trips/trips_screen.dart';

Trip sample() => Trip(
  country: 'Kazakhstan',
  date: DateTime(2027, 5, 1),
  status: 'Planned',
  budget: 250,
  notes: 'Astana',
  rating: 4,
);
void main() {
  test('country nested model round-trips', () {
    final c = FakeCatalogueRepository.countries.first;
    expect(Country.fromJson(c.toJson()).name.official, c.name.official);
  });
  test('country rejects incorrect population type', () {
    expect(
      () => Country.fromJson({
        ...FakeCatalogueRepository.countries.first.toJson(),
        'population': 'large',
      }),
      throwsA(isA<BadResponseException>()),
    );
  });
  test('trip round-trips integer JSON budget and date', () {
    final t = Trip.fromJson({...sample().toJson(), 'budget': 250});
    expect(t.budget, 250.0);
    expect(t.toJson(), sample().toJson());
  });
  test('trip rejects incorrect date', () {
    expect(
      () => Trip.fromJson({...sample().toJson(), 'date': 'invalid'}),
      throwsA(isA<BadResponseException>()),
    );
  });
  test('catalogue searches fake by query', () async {
    final m = CatalogueModel(FakeCatalogueRepository());
    await m.load('Japan');
    expect(m.items.single.code, 'JPN');
    expect(m.loading, isFalse);
  });
  test('catalogue reports connection error', () async {
    final m = CatalogueModel(FakeCatalogueRepository(fail: true));
    await m.load();
    expect(m.error, isA<NoConnectionException>());
    expect(m.loading, isFalse);
  });
  test('catalogue ignores a late completion after disposal', () async {
    final m = CatalogueModel(FakeCatalogueRepository());
    final future = m.load();
    m.dispose();
    await future;
  });
  test('trips load server data', () async {
    final repo = FakeTripRepository();
    await repo.create(sample());
    final m = TripsModel(repo);
    await m.load();
    expect(m.items, hasLength(1));
    expect(m.error, isNull);
  });
  test('trips report connection error', () async {
    final m = TripsModel(FakeTripRepository(fail: true));
    await m.load();
    expect(m.error, isA<NoConnectionException>());
    expect(m.loading, isFalse);
  });
  test('trip create update and delete reflect repository responses', () async {
    final m = TripsModel(FakeTripRepository());
    final created = await m.save(sample());
    expect(created.id, '1');
    await m.save(created.copyWith(status: 'Visited'));
    expect(m.items.single.visited, isTrue);
    await m.remove(created.id!);
    expect(m.items, isEmpty);
  });
  for (final pair in [
    (404, isA<NotFoundException>()),
    (500, isA<ServerException>()),
    (401, isA<UnauthorizedException>()),
  ]) {
    test('HTTP status is mapped before JSON', () async {
      final api = ApiClient(
        MockClient((_) async => http.Response('not json', pair.$1)),
        host: 'example.org',
      );
      await expectLater(api.request('GET', '/trips'), throwsA(pair.$2));
    });
  }
  test('socket failure is offline', () async {
    final api = ApiClient(
      MockClient((_) async => throw const SocketException('down')),
      host: 'example.org',
    );
    await expectLater(
      api.request('GET', '/trips'),
      throwsA(isA<NoConnectionException>()),
    );
  });
  test('POST uses JSON and expects a created item', () async {
    final api = ApiClient(
      MockClient((r) async {
        expect(r.method, 'POST');
        expect(r.headers['content-type'], 'application/json');
        expect(jsonDecode(r.body)['country'], 'Kazakhstan');
        return http.Response(
          jsonEncode(sample().copyWith(id: '4').toJson()),
          201,
        );
      }),
      host: 'example.org',
    );
    expect((await HttpTripRepository(api).create(sample())).id, '4');
  });
  test('DELETE accepts 204 without decoding an empty body', () async {
    final api = ApiClient(
      MockClient((r) async {
        expect(r.method, 'DELETE');
        return http.Response('', 204);
      }),
      host: 'example.org',
    );
    await HttpTripRepository(api).delete('4');
  });
  testWidgets('catalogue error offers Retry', (tester) async {
    final repo = FakeCatalogueRepository(fail: true);
    final model = CatalogueModel(repo);
    await model.load();
    await tester.pumpWidget(
      MultiProvider(
        providers: [
          ChangeNotifierProvider.value(value: model),
          ChangeNotifierProvider(
            create: (_) => TripsModel(FakeTripRepository()),
          ),
        ],
        child: const MaterialApp(home: CatalogueScreen()),
      ),
    );
    expect(find.text('No connection'), findsOneWidget);
    repo.fail = false;
    await tester.tap(find.text('Retry'));
    await tester.pumpAndSettle();
    expect(find.text('Kazakhstan'), findsOneWidget);
  });
  testWidgets('trips error offers Retry', (tester) async {
    final repo = FakeTripRepository(fail: true);
    final model = TripsModel(repo);
    await model.load();
    await tester.pumpWidget(
      ChangeNotifierProvider.value(
        value: model,
        child: const MaterialApp(home: TripsScreen()),
      ),
    );
    expect(find.text('No connection'), findsOneWidget);
    repo.fail = false;
    await tester.tap(find.text('Retry'));
    await tester.pumpAndSettle();
    expect(find.text('Your travel plans will appear here.'), findsOneWidget);
  });
}
