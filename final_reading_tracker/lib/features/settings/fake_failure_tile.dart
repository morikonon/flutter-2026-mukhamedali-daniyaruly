import 'package:flutter/material.dart';
import 'package:provider/provider.dart';

import '../../core/api/api_exception.dart';
import '../../core/fake_failure.dart';

// Только в режиме USE_FAKES: выбрать, какой ошибкой ответят фейки — для демо F10 без сети.
class FakeFailureTile extends StatefulWidget {
  const FakeFailureTile({super.key});

  @override
  State<FakeFailureTile> createState() => _FakeFailureTileState();
}

class _FakeFailureTileState extends State<FakeFailureTile> {
  static const _options = <String, ApiException?>{
    'None': null,
    'No connection': NoConnectionException(),
    'Server 503': ServerException(503),
    'Not found 404': NotFoundException(),
    'Unauthorized 401': UnauthorizedException(),
    'Bad response': BadResponseException('demo: field "title"'),
  };

  late String _selected = _options.entries
      .firstWhere(
        (e) => e.value == context.read<FakeFailure>().next,
        orElse: () => _options.entries.first,
      )
      .key;

  @override
  Widget build(BuildContext context) {
    return Padding(
      padding: const EdgeInsets.all(16),
      child: DropdownButtonFormField<String>(
        initialValue: _selected,
        decoration: const InputDecoration(
          labelText: 'Demo: fakes fail with',
          helperText: 'Pull to refresh a list to see the state',
        ),
        items: [
          for (final name in _options.keys)
            DropdownMenuItem(value: name, child: Text(name)),
        ],
        onChanged: (name) {
          if (name == null) return;
          setState(() => _selected = name);
          context.read<FakeFailure>().next = _options[name];
        },
      ),
    );
  }
}
