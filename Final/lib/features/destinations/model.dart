import '../../core/errors.dart';

class Country {
  const Country(this.code, this.name, this.region, this.capital);
  final String code, name, region;
  final String? capital;

  factory Country.fromJson(Object? data) {
    final row = object(data, 'country');
    final names = object(row['name'], 'country.name');
    final capitals = requiredField<List<dynamic>>(row, 'capital');
    if (capitals.isNotEmpty && capitals.first is! String) {
      throw BadResponse('country.capital');
    }
    return Country(
      requiredField<String>(row, 'cca3'),
      requiredField<String>(names, 'common'),
      requiredField<String>(row, 'region'),
      capitals.isEmpty ? null : capitals.first as String,
    );
  }
  bool matches(String query) => [
    name,
    code,
    region,
  ].any((value) => value.toLowerCase().contains(query.trim().toLowerCase()));
}

typedef CountryDirectory = ({List<Country> countries, DateTime? cachedAt});
