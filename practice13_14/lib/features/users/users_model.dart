import 'package:flutter/foundation.dart';

import '../../core/api/api_exception.dart';
import 'user.dart';
import 'user_repository.dart';

class UsersModel extends ChangeNotifier {
  UsersModel(this._repo);

  final UserRepository _repo;

  List<User> items = const [];
  ApiException? error;
  bool loading = false;
  bool saving = false;
  bool fromCache = false;
  bool _alive = true;
  int _request = 0;
  void _changed() {
    if (_alive) notifyListeners();
  }

  @override
  void dispose() {
    _alive = false;
    _request++;
    super.dispose();
  }

  List<String> get cities => ({
    for (final u in items)
      if (u.address.city.isNotEmpty) u.address.city,
  }.toList()..sort());

  Future<void> load() async {
    final request = ++_request;
    loading = true;
    error = null;
    _changed();
    try {
      final r = await _repo.getAll();
      if (request != _request) return;
      items = r.items;
      fromCache = r.fromCache;
    } on ApiException catch (e) {
      if (request != _request) return;
      error = e;
      fromCache = false;
    } finally {
      if (request == _request) {
        loading = false;
        _changed();
      }
    }
  }

  Future<void> create(User draft) async {
    if (saving) return; // a double tap sends one request
    saving = true;
    _changed();
    try {
      final created = await _repo.create(draft);
      items = [created, ...items];
    } finally {
      saving = false;
      _changed();
    }
  }
}
