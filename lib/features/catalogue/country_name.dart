import '../../core/api/json_fields.dart';

class CountryName {
  const CountryName(this.common, this.official);
  final String common, official;
  factory CountryName.fromJson(Json j) => CountryName(
    field(j, 'common', 'country.name'),
    field(j, 'official', 'country.name'),
  );
  Json toJson() => {'common': common, 'official': official};
  CountryName copyWith({String? common, String? official}) =>
      CountryName(common ?? this.common, official ?? this.official);
}
