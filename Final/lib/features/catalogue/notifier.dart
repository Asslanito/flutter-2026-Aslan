import 'dart:async';

import '../../core/controller.dart';
import '../../core/errors.dart';
import 'model.dart';
import 'repository.dart';

class CatalogueNotifier extends Controller {
  CatalogueNotifier(this.repository);
  final CatalogueRepository repository;
  String query = 'star';
  bool loading = true;
  Results? results;
  ApiException? error;
  Timer? _timer;
  int _generation = 0;
  void search(String text) {
    query = text.trim();
    _timer?.cancel();
    _generation++;
    error = null;
    results = null;
    loading = query.isNotEmpty;
    changed();
    if (loading) _timer = Timer(const Duration(milliseconds: 350), refresh);
  }

  Future<void> refresh() async {
    if (query.isEmpty) return;
    final ticket = ++_generation;
    loading = true;
    error = null;
    changed();
    try {
      final value = await repository.search(query);
      if (ticket == _generation) results = value;
    } on ApiException catch (e) {
      if (ticket == _generation) error = e;
    } finally {
      if (ticket == _generation) {
        loading = false;
        changed();
      }
    }
  }

  @override
  void dispose() {
    _timer?.cancel();
    _generation++;
    super.dispose();
  }
}
