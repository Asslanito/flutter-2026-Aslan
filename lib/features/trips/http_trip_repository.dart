import '../../core/api/api_client.dart';
import '../../core/api/json_fields.dart';
import 'trip.dart';
import 'trip_repository.dart';

class HttpTripRepository implements TripRepository {
  HttpTripRepository(this.api);
  final ApiClient api;
  Trip _trip(dynamic data) {
    final json = object(data, 'trip');
    field<String>(json, 'id', 'trip');
    return Trip.fromJson(json);
  }

  @override
  Future<List<Trip>> getAll() async => [
    for (final j in array(await api.request('GET', '/trips'), 'trips'))
      _trip(j),
  ];
  @override
  Future<Trip> getById(String id) async =>
      _trip(await api.request('GET', '/trips/$id'));
  @override
  Future<Trip> create(Trip trip) async => _trip(
    await api.request(
      'POST',
      '/trips',
      body: trip.toJson()..remove('id'),
      expected: {201},
    ),
  );
  @override
  Future<Trip> update(String id, Trip trip) async =>
      _trip(await api.request('PUT', '/trips/$id', body: trip.toJson()));
  @override
  Future<void> delete(String id) async {
    await api.request('DELETE', '/trips/$id', expected: {200, 204});
  }
}
