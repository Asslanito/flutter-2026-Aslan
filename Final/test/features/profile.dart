import 'package:flutter/material.dart';
import 'package:flutter_test/flutter_test.dart';
import 'package:screen_club/app.dart';
import 'package:screen_club/features/catalogue/repository.dart';
import 'package:screen_club/features/profile/model.dart';
import 'package:screen_club/features/profile/notifier.dart';
import 'package:screen_club/features/profile/screens.dart';
import 'package:screen_club/features/programme/repository.dart';

import 'package:screen_club/features/destinations/repository.dart';

import '../support.dart';

void profileTests() {
  test('login persists, restores and clears the token', () async {
    final store = MemorySession();
    final repo = MemoryProfile(store);
    final first = ProfileNotifier(repo);
    await first.login('no');
    expect(store.value, isNull);
    await first.login('club');
    expect(store.value, isNotNull);
    final restarted = ProfileNotifier(repo);
    await restarted.restore();
    expect(restarted.token, first.token);
    await restarted.logout();
    expect(store.value, isNull);
  });
  test('theme survives a new controller and fake portrait loads', () async {
    final repo = MemoryProfile();
    final vm = ProfileNotifier(repo);
    await vm.setTheme(ClubTheme.dark);
    await vm.photo();
    expect(vm.profile.photo, 'demo');
    final again = ProfileNotifier(repo);
    await again.restore();
    expect(again.profile.theme, ClubTheme.dark);
  });
  testWidgets('settings offers the three themes', (tester) async {
    final vm = profile();
    await screen(tester, SettingsScreen(vm));
    await tester.tap(find.text('dark'));
    await tester.pump();
    expect(vm.profile.theme, ClubTheme.dark);
    expect(find.byIcon(Icons.check), findsOneWidget);
  });
  testWidgets('auth gate drops nested routes on 401', (tester) async {
    final vm = profile();
    await vm.restore();
    await tester.pumpWidget(
      ClubApp(
        vm,
        FakeCatalogueRepository(),
        FakeProgrammeRepository(),
        const FakeDestinationRepository(),
      ),
    );
    expect(find.text('Sign in'), findsOneWidget);
    await tester.enterText(find.byType(TextFormField), 'CLUB');
    await tester.tap(find.text('Sign in'));
    await tester.pumpAndSettle();
    await tester.tap(find.text('Kazakhstan'));
    await tester.pumpAndSettle();
    expect(find.text('Plan a screening here'), findsOneWidget);
    await vm.expired();
    await tester.pumpAndSettle();
    expect(find.text('Plan a screening here'), findsNothing);
    expect(find.text('Sign in'), findsOneWidget);
    expect(await vm.repository.readToken(), isNull);
  });
}
