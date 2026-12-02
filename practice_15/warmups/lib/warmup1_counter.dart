import 'package:flutter/material.dart';
import 'package:provider/provider.dart';

void main() => runApp(
  ChangeNotifierProvider(
    create: (_) => Counter(),
    child: const MaterialApp(home: CounterScreen(title: 'First')),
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
  const CounterScreen({super.key, required this.title});

  final String title;

  @override
  Widget build(BuildContext context) {
    final count = context.watch<Counter>().value;
    return Scaffold(
      appBar: AppBar(title: Text(title)),
      body: Center(
        child: Text('$count', style: Theme.of(context).textTheme.displayLarge),
      ),
      floatingActionButton: FloatingActionButton(
        onPressed: context.read<Counter>().increment,
        child: const Icon(Icons.add),
      ),
      bottomNavigationBar: title == 'First'
          ? TextButton(
              onPressed: () => Navigator.of(context).push(
                MaterialPageRoute<void>(
                  builder: (_) => const CounterScreen(title: 'Second'),
                ),
              ),
              child: const Text('Open second screen'),
            )
          : null,
    );
  }
}
