import '../../core/controller.dart';
import '../../core/errors.dart';
import '../catalogue/model.dart';
import '../catalogue/repository.dart';
import 'model.dart';
import 'repository.dart';

class ProgrammeNotifier extends Controller {
  ProgrammeNotifier(this.repository, this.catalogue);
  final ProgrammeRepository repository;
  String get source {
    final endpoint = repository.endpoint;
    if (endpoint == null) return 'Offline demo · in memory';
    final state = loading
        ? 'Connecting'
        : error == null
        ? 'Loaded'
        : 'Failed';
    return 'Mockoon · $state\n$endpoint';
  }

  final CatalogueRepository catalogue;
  List<Screening> items = [];
  bool loading = true, busy = false;
  ApiException? error, actionError;
  int _request = 0;
  Future<void> refresh() async {
    final ticket = ++_request;
    loading = true;
    changed();
    try {
      final rows = await repository.all();
      if (ticket == _request) {
        items = rows.toList()..sort((a, b) => a.day.compareTo(b.day));
        error = null;
      }
    } on ApiException catch (e) {
      if (ticket == _request) error = e;
    } finally {
      if (ticket == _request) {
        loading = false;
        changed();
      }
    }
  }

  Future<Show?> details(Screening item) async =>
      item.resolve([await catalogue.byId(item.showId)]);
  Future<bool> save(Screening item) => _change(() => repository.save(item));
  Future<bool> remove(String id) => _change(() => repository.remove(id));
  Future<bool> _change(Future<void> Function() operation) async {
    if (busy) return false;
    busy = true;
    actionError = null;
    changed();
    try {
      await operation();
      await refresh();
      return true;
    } on ApiException catch (e) {
      actionError = e;
      return false;
    } finally {
      busy = false;
      changed();
    }
  }
}
