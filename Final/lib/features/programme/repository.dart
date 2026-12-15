import '../../core/api_client.dart';
import '../../core/errors.dart';
import 'model.dart';

abstract interface class ProgrammeRepository {
  String? get endpoint;
  Future<List<Screening>> all();
  Future<void> save(Screening item);
  Future<void> remove(String id);
}

class FakeProgrammeRepository implements ProgrammeRepository {
  @override
  String? get endpoint => null;
  final Map<String, Screening> _items = {};
  int _next = 1;
  @override
  Future<List<Screening>> all() async => _items.values.toList();
  @override
  Future<void> save(Screening item) async {
    if (item.id.isNotEmpty && !_items.containsKey(item.id))
      throw const NotFound404();
    final id = item.id.isEmpty ? '${_next++}' : item.id;
    _items[id] = item.withId(id);
  }

  @override
  Future<void> remove(String id) async {
    if (_items.remove(id) == null) throw const NotFound404();
  }
}

class MockoonProgrammeRepository implements ProgrammeRepository {
  MockoonProgrammeRepository(this.api);
  final ApiClient api;
  @override
  String get endpoint => '${api.base}/screenings';
  @override
  Future<List<Screening>> all() async {
    final data = await api.request('GET', 'screenings');
    if (data is! List) throw BadResponse('screenings');
    return data.map(Screening.fromJson).toList();
  }

  @override
  Future<void> save(Screening item) async {
    final create = item.id.isEmpty;
    await api.request(
      create ? 'POST' : 'PUT',
      create ? 'screenings' : 'screenings/${Uri.encodeComponent(item.id)}',
      body: {...item.toJson(), if (!create) 'id': item.id},
    );
  }

  @override
  Future<void> remove(String id) async {
    await api.request('DELETE', 'screenings/${Uri.encodeComponent(id)}');
  }
}
