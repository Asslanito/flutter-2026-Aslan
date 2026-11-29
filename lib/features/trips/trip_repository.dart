import 'trip.dart';

abstract interface class TripRepository {
  Future<List<Trip>> getAll();
  Future<Trip> getById(String id);
  Future<Trip> create(Trip trip);
  Future<Trip> update(String id, Trip trip);
  Future<void> delete(String id);
}
