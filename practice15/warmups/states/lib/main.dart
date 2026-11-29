import 'package:flutter/material.dart';
import 'package:provider/provider.dart';

abstract interface class Repository {
  Future<List<String>> load();
}

class FakeRepository implements Repository {
  bool fail = true;
  @override
  Future<List<String>> load() async {
    if (fail) throw StateError('No connection');
    return ['Aida', 'Timur'];
  }
}

sealed class LoadState {}

class Loading extends LoadState {}

class Failed extends LoadState {}

class Loaded extends LoadState {
  Loaded(this.items);
  final List<String> items;
}

class UsersModel extends ChangeNotifier {
  UsersModel(this.repository);
  final Repository repository;
  LoadState state = Loading();
  Future<void> load() async {
    state = Loading();
    notifyListeners();
    try {
      state = Loaded(await repository.load());
    } on StateError {
      state = Failed();
    }
    notifyListeners();
  }
}

void main() {
  final repository = FakeRepository();
  runApp(
    ChangeNotifierProvider(
      create: (_) => UsersModel(repository)..load(),
      child: MaterialApp(home: UsersScreen(repository: repository)),
    ),
  );
}

class UsersScreen extends StatelessWidget {
  const UsersScreen({super.key, required this.repository});
  final FakeRepository repository;
  @override
  Widget build(BuildContext context) {
    final model = context.watch<UsersModel>();
    return Scaffold(
      appBar: AppBar(title: const Text('Repository states')),
      body: switch (model.state) {
        Loading() => const Center(child: CircularProgressIndicator()),
        Failed() => Center(
          child: FilledButton(
            onPressed: () {
              repository.fail = false;
              model.load();
            },
            child: const Text('No connection · Retry'),
          ),
        ),
        Loaded(items: final items) when items.isEmpty => const Center(
          child: Text('No users yet'),
        ),
        Loaded(items: final items) => ListView(
          children: [for (final name in items) ListTile(title: Text(name))],
        ),
      },
    );
  }
}
