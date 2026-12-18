import 'dart:io';

import 'package:flutter/material.dart';
import 'package:flutter/services.dart';
import 'package:flutter_test/flutter_test.dart';
import 'package:provider/provider.dart';
import 'package:trip_atlas/features/catalogue/catalogue_model.dart';
import 'package:trip_atlas/features/catalogue/catalogue_screen.dart';
import 'package:trip_atlas/features/catalogue/fake_catalogue_repository.dart';
import 'package:trip_atlas/features/trips/trips_model.dart';
import 'package:trip_atlas/features/trips/fake_trip_repository.dart';

void main() {
  for (final fail in [false, true]) {
    testWidgets('capture catalogue $fail', (tester) async {
      await tester.runAsync(() async {
        final font = FontLoader('Roboto')
          ..addFont(
            Future.value(
              ByteData.sublistView(
                await File('C:/Windows/Fonts/arial.ttf').readAsBytes(),
              ),
            ),
          );
        await font.load();
        final icons = FontLoader('MaterialIcons')
          ..addFont(
            Future.value(
              ByteData.sublistView(
                await File(
                  'build/unit_test_assets/fonts/MaterialIcons-Regular.otf',
                ).readAsBytes(),
              ),
            ),
          );
        await icons.load();
      });
      tester.view.physicalSize = const Size(440, 850);
      tester.view.devicePixelRatio = 1;
      addTearDown(tester.view.resetPhysicalSize);
      addTearDown(tester.view.resetDevicePixelRatio);
      final m = CatalogueModel(FakeCatalogueRepository(fail: fail));
      await m.load();
      await tester.pumpWidget(
        MultiProvider(
          providers: [
            ChangeNotifierProvider.value(value: m),
            ChangeNotifierProvider(
              create: (_) => TripsModel(FakeTripRepository()),
            ),
          ],
          child: MaterialApp(
            debugShowCheckedModeBanner: false,
            theme: ThemeData(
              fontFamily: 'Roboto',
              colorSchemeSeed: const Color(0xff16475b),
            ),
            home: const CatalogueScreen(),
          ),
        ),
      );
      await tester.pumpAndSettle();
      await expectLater(
        find.byType(MaterialApp),
        matchesGoldenFile(
          '../docs/screenshot_${fail ? 'offline' : 'list'}.png',
        ),
      );
    });
  }
}
