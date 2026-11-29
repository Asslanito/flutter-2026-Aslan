import '../../core/api/api_exception.dart';
import 'catalogue_repository.dart';
import 'country.dart';
import 'country_name.dart';

class FakeCatalogueRepository implements CatalogueRepository {
  FakeCatalogueRepository({this.fail = false});
  bool fail;
  static const countries = [
    Country(
      'KAZ',
      CountryName('Kazakhstan', 'Republic of Kazakhstan'),
      'Asia',
      20426568,
      'Astana',
      'https://www.openstreetmap.org/relation/214665',
    ),
    Country(
      'JPN',
      CountryName('Japan', 'Japan'),
      'Asia',
      123800000,
      'Tokyo',
      'https://www.openstreetmap.org/relation/382313',
    ),
  ];
  @override
  Future<CountryPage> search(String query) async {
    if (fail) throw const NoConnectionException();
    return (
      items: countries
          .where(
            (c) => c.name.common.toLowerCase().contains(query.toLowerCase()),
          )
          .toList(),
      stale: false,
    );
  }
}
