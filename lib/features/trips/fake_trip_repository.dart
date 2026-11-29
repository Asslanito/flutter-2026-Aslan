import '../../core/api/api_exception.dart';
import 'trip.dart';
import 'trip_repository.dart';

class FakeTripRepository implements TripRepository {
  FakeTripRepository({this.fail = false});
  bool fail;
  final _items = <String, Trip>{};
  int _next = 1;
  void _ready() {
    if (fail) throw const NoConnectionException();
  }

  @override
  Future<List<Trip>> getAll() async {
    _ready();
    return _items.values.toList();
  }

  @override
  Future<Trip> getById(String id) async {
    _ready();
    return _items[id] ?? (throw const NotFoundException());
  }

  @override
  Future<Trip> create(Trip trip) async {
    _ready();
    final id = (_next++).toString();
    return _items[id] = trip.copyWith(id: id);
  }

  @override
  Future<Trip> update(String id, Trip trip) async {
    await getById(id);
    return _items[id] = trip.copyWith(id: id);
  }

  @override
  Future<void> delete(String id) async {
    await getById(id);
    _items.remove(id);
  }
}
