import 'country.dart';

typedef CountryPage = ({List<Country> items, bool stale});

abstract interface class CatalogueRepository {
  Future<CountryPage> search(String query);
}
