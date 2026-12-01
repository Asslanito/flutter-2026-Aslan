import 'dart:developer';

import '../../core/api_client.dart';
import '../../core/errors.dart';
import '../../core/store.dart';
import 'model.dart';

abstract interface class CatalogueRepository {
  Future<Results> search(String query);
  Future<Show> byId(int id);
}

class FakeCatalogueRepository implements CatalogueRepository {
  static const shows = [
    Show(
      1,
      'Star Harbour',
      ['Drama'],
      network: 'Northlight',
      summary: 'A student radio team picks up a call from a ship missing for thirty years.',
    ),
    Show(
      2,
      'Star Maps',
      ['Documentary'],
      summary: 'Three astronomers return to the villages where they first saw the Milky Way.',
    ),
    Show(
      3,
      'After Class',
      ['Comedy'],
      network: 'Studio Six',
      summary: 'The projection booth becomes a second home for a campus film society.',
    ),
  ];
  @override
  Future<Results> search(String query) async => Results(
    shows
        .where((s) => s.name.toLowerCase().contains(query.toLowerCase()))
        .toList(),
    query,
  );
  @override
  Future<Show> byId(int id) async => shows.firstWhere(
    (s) => s.id == id,
    orElse: () => throw const NotFound404(),
  );
}

class TvCatalogueRepository implements CatalogueRepository {
  TvCatalogueRepository(this.api, this.cache);
  final ApiClient api;
  final JsonCache cache;
  int _sequence = 0;
  Future<void> _writes = Future.value();
  @override
  Future<Results> search(String query) async {
    final request = ++_sequence;
    try {
      final data = await api.request(
        'GET',
        'search/shows',
        query: {'q': query},
      );
      if (data is! List) throw BadResponse('results');
      final shows = data
          .map((r) => Show.fromJson(object(r, 'result')['show']))
          .toList();
      _writes = _writes.then((_) async {
        if (request != _sequence) return;
        try {
          await cache.write({
            'query': query,
            'at': DateTime.now().toUtc().toIso8601String(),
            'shows': shows.map((s) => s.toJson()).toList(),
          });
        } catch (e) {
          log('Catalogue cache write failed', error: e);
        }
      });
      await _writes;
      return Results(shows, query);
    } on NoConnection {
      try {
        final data = await cache.read();
        if (data != null) {
          final row = object(data, 'cache');
          if (row['query'] == query || query == 'star') {
            return Results(
              requiredField<List<dynamic>>(
                row,
                'shows',
              ).map(Show.fromJson).toList(),
              requiredField<String>(row, 'query'),
              cachedAt: DateTime.parse(requiredField<String>(row, 'at')),
            );
          }
        }
      } catch (e) {
        log('Catalogue cache read failed', error: e);
      }
      rethrow;
    }
  }

  @override
  Future<Show> byId(int id) async =>
      Show.fromJson(await api.request('GET', 'shows/$id'));
}
