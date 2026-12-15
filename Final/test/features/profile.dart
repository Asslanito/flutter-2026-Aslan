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
  testWidgets('replacing an existing portrait needs confirmation', (
    tester,
  ) async {
    final vm = profile();
    await vm.photo();
    await screen(tester, ProfileScreen(vm));
    await tester.tap(find.byIcon(Icons.camera_alt_outlined));
    await tester.pumpAndSettle();
    expect(find.text('Replace portrait?'), findsOneWidget);
    await tester.tap(find.text('Cancel'));
    await tester.pumpAndSettle();
    expect(find.text('Replace portrait?'), findsNothing);
    expect(vm.profile.photo, 'demo');
  });
  test('login persists, restores and clears the token', () async {
    final store = MemorySession();
    final repo = MemoryProfile(store);
    final first = ProfileNotifier(repo);
    await first.login('   ', 'valid');
    expect(store.value, isNull);
    await first.login('user', '  ');
    expect(store.value, isNull);
    await first.login('aslan', '123');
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
    await tester.tap(find.text('Sign in'));
    await tester.pump();
    expect(find.text('Enter a login.'), findsOneWidget);
    expect(find.text('Enter a password.'), findsOneWidget);
    await tester.enterText(find.byType(TextFormField).first, 'guest42');
    await tester.enterText(find.byType(TextFormField).last, 'x');
    await tester.tap(find.text('Sign in'));
    await tester.pumpAndSettle();
    await tester.tap(find.text('Star Harbour'));
    await tester.pumpAndSettle();
    expect(find.text('Schedule discussion'), findsOneWidget);
    await vm.expired();
    await tester.pumpAndSettle();
    expect(find.text('Schedule discussion'), findsNothing);
    expect(find.text('Sign in'), findsOneWidget);
    expect(await vm.repository.readToken(), isNull);
  });
}
