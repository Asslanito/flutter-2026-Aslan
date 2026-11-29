class Geo {
  const Geo({required this.lat, required this.lng});

  final double lat;
  final double lng;

  // The server sends strings: "-37.3159"
  factory Geo.fromJson(Map<String, dynamic> json) => Geo(
        lat: double.parse(json['lat'] as String),
        lng: double.parse(json['lng'] as String),
      );

  Map<String, dynamic> toJson() => {'lat': '$lat', 'lng': '$lng'};
}
