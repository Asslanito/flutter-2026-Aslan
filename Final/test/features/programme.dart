import 'dart:convert';

import 'package:flutter/material.dart';
import 'package:flutter_test/flutter_test.dart';
import 'package:http/http.dart' as http;
import 'package:http/testing.dart';
import 'package:screen_club/core/api_client.dart';
import 'package:screen_club/core/errors.dart';
import 'package:screen_club/features/catalogue/repository.dart';
import 'package:screen_club/features/programme/model.dart';
import 'package:screen_club/features/programme/notifier.dart';
import 'package:screen_club/features/programme/repository.dart';
import 'package:screen_club/features/programme/screens.dart';

import '../support.dart';

class OfflineProgramme extends FakeProgrammeRepository {
  bool offline = true;
  @override
  Future<List<Screening>> all() async {
    if (offline) throw const NoConnection();
    return super.all();
  }
}

void programmeTests() {
  testWidgets('Mockoon 503 shows the endpoint and Retry loads a discussion', (
    tester,
  ) async {
    var calls = 0;
    final api = ApiClient(
      MockClient((request) async {
        expect(request.url.path, '/screenings');
        if (++calls == 1) return http.Response('', 503);
        return http.Response(
          '[{"id":1,"showId":2,"showName":"Star Maps","day":"2030-01-01","question":"What changed?"}]',
          200,
        );
      }),
      'http://10.0.2.2:3001',
      () async {},
    );
    final vm = ProgrammeNotifier(
      MockoonProgrammeRepository(api),
      FakeCatalogueRepository(),
    );
    await screen(tester, ProgrammeScreen(vm, () {}));
    expect(find.textContaining('Connecting'), findsOneWidget);
    await vm.refresh();
    await tester.pump();
    expect(find.textContaining('503'), findsOneWidget);
    expect(find.textContaining('Mockoon · Failed'), findsOneWidget);
    await tester.tap(find.text('Retry'));
    await tester.pumpAndSettle();
    expect(find.textContaining('Mockoon · Loaded'), findsOneWidget);
    expect(find.text('Star Maps'), findsOneWidget);
    expect(calls, 2);
  });
  test(
    'HTTP writes preserve Cyrillic, auth and the encoded resource ID',
    () async {
      final requests = <String>[];
      final repo = MockoonProgrammeRepository(
        ApiClient(
          MockClient((request) async {
            requests.add('${request.method} ${request.url.path}');
            expect(request.headers['Authorization'], 'Bearer session');
            if (request.method != 'DELETE') {
              final body = jsonDecode(utf8.decode(request.bodyBytes));
              expect(body['question'], 'Что изменилось?');
              expect(body['id'], request.method == 'POST' ? null : 'a/b');
            }
            return http.Response('', 204);
          }),
          'http://localhost:3001',
          () async {},
          token: () => 'session',
        ),
      );
      const item = Screening('', 1, 'Star', '2030-01-01', 'Что изменилось?');
      await repo.save(item);
      await repo.save(item.withId('a/b'));
      await repo.remove('a/b');
      expect(requests, [
        'POST /screenings',
        'PUT /screenings/a%2Fb',
        'DELETE /screenings/a%2Fb',
      ]);
    },
  );
  testWidgets(
    'offline programme retries without silently switching to cached items',
    (tester) async {
      final repo = OfflineProgramme();
      final vm = ProgrammeNotifier(repo, FakeCatalogueRepository());
      await vm.refresh();
      await screen(tester, ProgrammeScreen(vm, () {}));
      expect(find.textContaining('Offline.'), findsOneWidget);
      repo.offline = false;
      await tester.tap(find.text('Retry'));
      await tester.pumpAndSettle();
      expect(find.text('Find a series'), findsOneWidget);
      expect(find.textContaining('Offline.'), findsNothing);
    },
  );
  const draft = Screening(
    '',
    2,
    'Star Maps',
    '2027-02-28',
    'What surprised us?',
  );
  test('join resolves by external ID when the title changes', () {
    expect(draft.resolve(FakeCatalogueRepository.shows)?.id, 2);
    expect(draft.resolve([]), isNull);
  });
  test('dates reject impossible days and accept leap days', () {
    expect(validateDay('2027-02-29'), isNotNull);
    expect(validateDay('2028-02-29'), isNull);
    expect(validateDay(''), isNotNull);
  });
  test('trim discussion prompts before enforcing minimum length', () {
    expect(validateQuestion('     Why? '), isNotNull);
    expect(validateQuestion('What changed?'), isNull);
  });
  test('programme create, edit, join and delete', () async {
    final vm = ProgrammeNotifier(
      FakeProgrammeRepository(),
      FakeCatalogueRepository(),
    );
    expect(await vm.save(draft), isTrue);
    expect((await vm.details(vm.items.single))?.name, 'Star Maps');
    final key = vm.items.single.id;
    await vm.save(Screening(key, 2, 'Star Maps', '2027-03-01', 'Who changed?'));
    expect(vm.items.single.question, 'Who changed?');
    await vm.remove(key);
    expect(vm.items, isEmpty);
    expect(await vm.remove(key), isFalse);
    expect(vm.actionError, isA<NotFound404>());
  });
  test('last error clears on a successful retry', () async {
    final repo = OfflineProgramme();
    final vm = ProgrammeNotifier(repo, FakeCatalogueRepository());
    await vm.refresh();
    expect(vm.error, isA<NoConnection>());
    repo.offline = false;
    await vm.refresh();
    expect(vm.error, isNull);
    expect(vm.loading, isFalse);
  });
  testWidgets('empty programme links to discovery', (tester) async {
    var visits = 0;
    final vm = ProgrammeNotifier(
      FakeProgrammeRepository(),
      FakeCatalogueRepository(),
    );
    await vm.refresh();
    await screen(tester, ProgrammeScreen(vm, () => visits++));
    await tester.tap(find.text('Find a series'));
    expect(visits, 1);
  });
  testWidgets('invalid form keeps both field errors visible', (tester) async {
    final vm = ProgrammeNotifier(
      FakeProgrammeRepository(),
      FakeCatalogueRepository(),
    );
    await screen(
      tester,
      ScreeningForm(vm, const Screening('', 1, 'Harbour', '', '')),
    );
    await tester.tap(find.text('Save discussion'));
    await tester.pump();
    expect(find.textContaining('valid date'), findsOneWidget);
    expect(find.textContaining('8 characters'), findsOneWidget);
    expect(find.byType(TextFormField), findsNWidgets(2));
    expect(vm.items, isEmpty);
  });
}
