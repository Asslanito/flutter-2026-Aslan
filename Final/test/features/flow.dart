import 'package:flutter/material.dart';
import 'package:flutter_test/flutter_test.dart';
import 'package:screen_club/app.dart';
import 'package:screen_club/features/catalogue/repository.dart';
import 'package:screen_club/features/catalogue/screens.dart';
import 'package:screen_club/features/programme/repository.dart';

import 'package:screen_club/features/destinations/repository.dart';

import '../support.dart';

void flowTests() {
  testWidgets('create, edit, cancel removal, confirm removal and sign out', (
    tester,
  ) async {
    final vm = profile();
    await vm.restore();
    await vm.login('student', 'demo');
    await tester.pumpWidget(
      ClubApp(
        vm,
        FakeCatalogueRepository(),
        FakeProgrammeRepository(),
        const FakeDestinationRepository(),
      ),
    );
    await tester.pumpAndSettle();
    Future<void> tap(String label) async {
      await tester.ensureVisible(find.text(label).last);
      await tester.tap(find.text(label).last);
      await tester.pumpAndSettle();
    }

    expect(find.text('Search series'), findsOneWidget);
    await tester.tap(find.byTooltip('Open navigation menu'));
    await tester.pumpAndSettle();
    await tap('Destinations');
    await tap('Kazakhstan');
    await tap('Plan a screening here');
    await tap('Star Harbour');
    await tap('Schedule discussion');
    expect(find.text('Kazakhstan'), findsOneWidget);
    await tester.enterText(
      find.byType(TextFormField).last,
      'Who sends the radio signal?',
    );
    await tap('Save discussion');
    expect(find.text('Programme'), findsOneWidget);
    expect(find.textContaining('Kazakhstan'), findsOneWidget);
    await tap('Star Harbour');
    await tap('Edit discussion');
    await tester.enterText(
      find.byType(TextFormField).last,
      'Who received the message?',
    );
    await tap('Save discussion');
    expect(find.text('Who received the message?'), findsOneWidget);
    expect(find.textContaining('Kazakhstan'), findsOneWidget);
    await tap('Remove discussion');
    await tap('Cancel');
    expect(find.text('Discussion details'), findsOneWidget);
    await tap('Remove discussion');
    await tap('Remove');
    await tap('Find a series');
    await tester.tap(find.byTooltip('Open navigation menu'));
    await tester.pumpAndSettle();
    await tap('Profile');
    await tap('Sign out');
    await tap('Sign out');
    expect(find.text('Sign in'), findsOneWidget);
    expect(await vm.repository.readToken(), isNull);
  });
  testWidgets('series panels switch at 600 px and allow 320 percent text', (
    tester,
  ) async {
    tester.view.devicePixelRatio = 1;
    addTearDown(tester.view.resetDevicePixelRatio);
    addTearDown(tester.view.resetPhysicalSize);
    final show = FakeCatalogueRepository.shows.first;
    for (final width in [320.0, 599.0, 600.0, 660.0]) {
      tester.view.physicalSize = Size(width, 1200);
      await tester.pumpWidget(
        MaterialApp(
          builder: (context, child) => MediaQuery(
            data: MediaQuery.of(context)
                .copyWith(textScaler: TextScaler.linear(3.2)),
            child: child ?? const SizedBox(),
          ),
          home: ShowScreen(show, (_) {}),
        ),
      );
      await tester.pumpAndSettle();
      final title = tester.getTopLeft(find.text(show.name));
      final synopsis = tester.getTopLeft(find.text(show.description));
      if (width < 600) {
        expect(synopsis.dy, greaterThan(title.dy));
      } else {
        expect(synopsis.dx, greaterThan(title.dx));
      }
      expect(tester.takeException(), isNull);
    }
  });
}
