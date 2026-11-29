import 'package:flutter/foundation.dart';

import '../../core/api/api_exception.dart';
import 'trip.dart';
import 'trip_repository.dart';

class TripsModel extends ChangeNotifier {
  TripsModel(this.repo);
  final TripRepository repo;
  List<Trip> items = [];
  ApiException? error;
  bool loading = false, saving = false, _alive = true;
  bool _signedIn = false;
  void setSession(bool signedIn) {
    if (_signedIn == signedIn) return;
    _signedIn = signedIn;
    if (signedIn) {
      load();
    } else {
      _revision++;
      items = [];
      loading = false;
      error = null;
      _changed();
    }
  }

  int _revision = 0;
  void _changed() {
    if (_alive) notifyListeners();
  }

  Future<void> load() async {
    final version = ++_revision;
    loading = true;
    error = null;
    _changed();
    try {
      final rows = await repo.getAll();
      if (version == _revision) items = rows;
    } on ApiException catch (e) {
      if (version == _revision) error = e;
    } finally {
      if (version == _revision) {
        loading = false;
        _changed();
      }
    }
  }

  Future<T> _write<T>(Future<T> Function() action) async {
    if (saving) {
      throw const BadResponseException('A change is already in progress.');
    }
    saving = true;
    _changed();
    try {
      return await action();
    } finally {
      saving = false;
      _changed();
    }
  }

  Future<Trip> save(Trip trip) => _write(() async {
    final id = trip.id;
    final saved = id == null
        ? await repo.create(trip)
        : await repo.update(id, trip);
    await load();
    return saved;
  });
  Future<void> remove(String id) => _write(() async {
    await repo.delete(id);
    await load();
  });
  @override
  void dispose() {
    _alive = false;
    _revision++;
    super.dispose();
  }
}
