import 'dart:io';

import 'package:http/http.dart' as http;
import 'package:screen_club/core/api_client.dart';
import 'package:screen_club/features/programme/model.dart';
import 'package:screen_club/features/programme/repository.dart';

Future<void> main() async {
  final client = http.Client();
  final repo = MockoonProgrammeRepository(
    ApiClient(client, 'http://127.0.0.1:3001', () async {}),
  );
  final name = 'Mockoon check ${DateTime.now().microsecondsSinceEpoch}';
  Screening entry(String id, String question) =>
      Screening(id, 1, name, '2030-01-01', question, countryCode: 'KAZ');
  try {
    await repo.save(entry('', 'First question?'));
    final created = (await repo.all()).singleWhere((s) => s.showName == name);
    try {
      await repo.save(entry(created.id, 'Что изменилось?'));
      final updated = (await repo.all()).singleWhere((s) => s.id == created.id);
      if (updated.question != 'Что изменилось?' ||
          updated.countryCode != 'KAZ') {
        throw StateError('Update failed');
      }
    } finally {
      await repo.remove(created.id);
    }
    if ((await repo.all()).any((s) => s.showName == name)) {
      throw StateError('Delete failed');
    }
    stdout.writeln('Mockoon /screenings passed POST, GET, PUT and DELETE.');
  } finally {
    client.close();
  }
}
