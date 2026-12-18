import '../../core/api/api_client.dart';
import '../../core/api/api_exception.dart';
import '../../core/api/json_fields.dart';
import 'catalogue_repository.dart';
import 'country.dart';
import 'country_cache.dart';

class HttpCatalogueRepository implements CatalogueRepository {
  HttpCatalogueRepository(this.api, this.cache);
  final ApiClient api;
  final CountryCache cache;
  @override
  Future<CountryPage> search(String query) async {
    final q = query.trim();
    try {
      if (q.contains('/') || q.contains('..')) {
        return (items: <Country>[], stale: false);
      }
      final raw = await api.request(
        'GET',
        q.isEmpty ? '/v3.1/all' : '/v3.1/name/$q',
        query: {'fields': 'name,cca3,region,population,capital,maps'},
      );
      final items = [
        for (final j in array(raw, 'countries'))
          Country.fromJson(object(j, 'country')),
      ]..sort((a, b) => a.name.common.compareTo(b.name.common));
      await cache.save(q, items);
      return (items: items, stale: false);
    } on NoConnectionException {
      final items = await cache.read(q);
      if (items == null) rethrow;
      return (items: items, stale: true);
    } on NotFoundException {
      if (q.isEmpty) rethrow;
      return (items: <Country>[], stale: false);
    }
  }
}
