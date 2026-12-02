import 'package:flutter/material.dart';
import 'package:provider/provider.dart';

void main() => runApp(
  ChangeNotifierProvider(
    create: (_) => ItemsModel(FakeRepository())..load(),
    child: const MaterialApp(home: ItemsScreen()),
  ),
);

class FakeRepository {
  FakeRepository({this.failNext = true, this.empty = false});

  bool failNext;
  final bool empty;

  Future<List<String>> fetch() async {
    await Future<void>.delayed(const Duration(seconds: 1));
    if (failNext) {
      failNext = false;
      throw Exception('network down');
    }
    return empty ? [] : ['Apple', 'Banana', 'Cherry'];
  }
}

sealed class ItemsState {
  const ItemsState();
}

class Loading extends ItemsState {
  const Loading();
}

class Failed extends ItemsState {
  const Failed(this.message);
  final String message;
}

class Loaded extends ItemsState {
  const Loaded(this.items);
  final List<String> items;
}

class ItemsModel extends ChangeNotifier {
  ItemsModel(this._repo);

  final FakeRepository _repo;
  ItemsState state = const Loading();

  Future<void> load() async {
    state = const Loading();
    notifyListeners();
    try {
      state = Loaded(await _repo.fetch());
    } on Exception catch (e) {
      state = Failed('$e');
    }
    notifyListeners();
  }
}

class ItemsScreen extends StatelessWidget {
  const ItemsScreen({super.key});

  @override
  Widget build(BuildContext context) {
    final model = context.watch<ItemsModel>();
    return Scaffold(
      appBar: AppBar(title: const Text('Items')),
      body: Center(
        child: switch (model.state) {
          Loading() => const CircularProgressIndicator(),
          Failed(:final message) => Column(
            mainAxisSize: MainAxisSize.min,
            children: [
              Text(message),
              FilledButton(onPressed: model.load, child: const Text('Retry')),
            ],
          ),
          Loaded(:final items) when items.isEmpty => const Text('No items yet'),
          Loaded(:final items) => ListView(
            children: [for (final i in items) ListTile(title: Text(i))],
          ),
        },
      ),
    );
  }
}
