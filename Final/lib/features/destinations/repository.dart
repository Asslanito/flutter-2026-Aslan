import 'dart:developer';

import '../../core/api_client.dart';
import '../../core/errors.dart';
import '../../core/store.dart';
import 'model.dart';

abstract interface class DestinationRepository {
  Future<CountryDirectory> load();
}

class FakeDestinationRepository implements DestinationRepository {
  const FakeDestinationRepository();
  @override
  Future<CountryDirectory> load() async => (
    countries: const [
      Country('GEO', 'Georgia', 'Asia', 'Tbilisi'),
      Country('JPN', 'Japan', 'Asia', 'Tokyo'),
      Country('KAZ', 'Kazakhstan', 'Asia', 'Astana'),
      Country('PRT', 'Portugal', 'Europe', 'Lisbon'),
    ],
    cachedAt: null,
  );
}

class HttpDestinationRepository implements DestinationRepository {
  HttpDestinationRepository(this.api, this.cache);
  final ApiClient api;
  final JsonCache cache;
  List<Country> parse(Object? data) {
    if (data is! List) throw BadResponse('countries');
    return data.map(Country.fromJson).toList()
      ..sort((a, b) => a.name.compareTo(b.name));
  }

  @override
  Future<CountryDirectory> load() async {
    try {
      final raw = await api.request(
        'GET',
        'v3.1/all',
        query: {'fields': 'name,cca3,region,capital'},
      );
      final countries = parse(raw);
      try {
        await cache.write({
          'at': DateTime.now().toUtc().toIso8601String(),
          'countries': raw,
        });
      } catch (e) {
        log('Could not save the country directory', error: e);
      }
      return (countries: countries, cachedAt: null);
    } on NoConnection {
      try {
        final raw = await cache.read();
        if (raw != null) {
          final row = object(raw, 'directory');
          return (
            countries: parse(row['countries']),
            cachedAt: DateTime.parse(requiredField<String>(row, 'at')),
          );
        }
      } catch (e) {
        log('Could not read the country directory', error: e);
      }
      rethrow;
    }
  }
}
