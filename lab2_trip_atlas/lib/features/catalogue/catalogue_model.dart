import 'package:flutter/foundation.dart';

import '../../core/api/api_exception.dart';
import 'catalogue_repository.dart';
import 'country.dart';

class CatalogueModel extends ChangeNotifier {
  CatalogueModel(this.repo);
  final CatalogueRepository repo;
  List<Country> items = [];
  String query = '';
  bool loading = false, stale = false;
  ApiException? error;
  int _request = 0;
  Future<void> load([String? search]) async {
    final ticket = ++_request;
    query = (search ?? query).trim();
    loading = true;
    error = null;
    stale = false;
    notifyListeners();
    try {
      final page = await repo.search(query);
      if (ticket == _request) {
        items = page.items;
        stale = page.stale;
      }
    } on ApiException catch (e) {
      if (ticket == _request) error = e;
    } finally {
      if (ticket == _request) {
        loading = false;
        notifyListeners();
      }
    }
  }

  @override
  void dispose() {
    _request++;
    super.dispose();
  }
}
