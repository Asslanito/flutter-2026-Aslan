import 'package:flutter/material.dart';
import 'package:provider/provider.dart';

void main() => runApp(
  ChangeNotifierProvider(
    create: (_) => Counter(),
    child: const MaterialApp(home: CounterScreen()),
  ),
);

class Counter extends ChangeNotifier {
  int value = 0;
  void increment() {
    value++;
    notifyListeners();
  }
}

class CounterScreen extends StatelessWidget {
  const CounterScreen({super.key, this.second = false});
  final bool second;
  @override
  Widget build(BuildContext context) => Scaffold(
    appBar: AppBar(title: Text(second ? 'Shared counter' : 'Counter')),
    body: Center(
      child: Column(
        mainAxisSize: MainAxisSize.min,
        children: [
          Text('${context.watch<Counter>().value}'),
          FilledButton(
            onPressed: context.read<Counter>().increment,
            child: const Text('Add one'),
          ),
          if (!second)
            TextButton(
              onPressed: () => Navigator.push(
                context,
                MaterialPageRoute<void>(
                  builder: (_) => const CounterScreen(second: true),
                ),
              ),
              child: const Text('Second screen'),
            ),
        ],
      ),
    ),
  );
}
