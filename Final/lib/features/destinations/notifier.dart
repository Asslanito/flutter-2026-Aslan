import '../../core/controller.dart';
import '../../core/errors.dart';
import 'model.dart';
import 'repository.dart';

class DestinationsNotifier extends Controller {
  DestinationsNotifier(this.repository);
  final DestinationRepository repository;
  CountryDirectory directory = (countries: [], cachedAt: null);
  String query = '';
  bool loading = false;
  ApiException? error;
  List<Country> get visible =>
      directory.countries.where((c) => c.matches(query)).toList();
  void search(String value) {
    query = value;
    changed();
  }

  Future<void> refresh() async {
    if (loading) return;
    loading = true;
    error = null;
    changed();
    try {
      directory = await repository.load();
    } on ApiException catch (e) {
      error = e;
    } finally {
      loading = false;
      changed();
    }
  }
}
