import '../../core/api/json_fields.dart';
import 'country_name.dart';

class Country {
  const Country(
    this.code,
    this.name,
    this.region,
    this.population,
    this.capital,
    this.mapUrl,
  );
  final String code, region;
  final CountryName name;
  final int population;
  final String? capital, mapUrl;
  factory Country.fromJson(Json j) {
    final cities = field<List>(j, 'capital', 'country');
    final maps = field<Json>(j, 'maps', 'country');
    return Country(
      field(j, 'cca3', 'country'),
      CountryName.fromJson(field(j, 'name', 'country')),
      field(j, 'region', 'country'),
      field<num>(j, 'population', 'country').toInt(),
      cities.isEmpty
          ? null
          : field<String>({'capital': cities.first}, 'capital', 'country'),
      field<String?>(maps, 'openStreetMaps', 'country.maps'),
    );
  }
  Json toJson() => {
    'cca3': code,
    'name': name.toJson(),
    'region': region,
    'population': population,
    'capital': [?capital],
    'maps': {'openStreetMaps': mapUrl},
  };
  Country copyWith({
    String? code,
    CountryName? name,
    String? region,
    int? population,
    String? capital,
    String? mapUrl,
  }) => Country(
    code ?? this.code,
    name ?? this.name,
    region ?? this.region,
    population ?? this.population,
    capital ?? this.capital,
    mapUrl ?? this.mapUrl,
  );
}
