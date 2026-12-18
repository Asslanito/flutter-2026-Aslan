import 'package:flutter_test/flutter_test.dart';
import 'package:trip_atlas/features/catalogue/country.dart';
import 'package:trip_atlas/features/catalogue/fake_catalogue_repository.dart';

void main() {
  test('malformed country population', () {
    Country.fromJson({
      ...FakeCatalogueRepository.countries.first.toJson(),
      'population': 'unknown',
    });
  });
}
