import 'package:flutter/material.dart';
import 'package:flutter_test/flutter_test.dart';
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
