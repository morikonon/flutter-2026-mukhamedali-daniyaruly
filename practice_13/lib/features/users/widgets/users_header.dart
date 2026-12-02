import 'package:flutter/material.dart';

class UsersHeader extends StatelessWidget {
  const UsersHeader({
    super.key,
    required this.count,
    this.city,
    required this.onClear,
  });

  final int count;
  final String? city;
  final VoidCallback onClear;

  @override
  Widget build(BuildContext context) {
    final city = this.city;
    return Padding(
      padding: const EdgeInsets.fromLTRB(16, 8, 16, 0),
      child: Row(
        children: [
          Text('$count users', style: Theme.of(context).textTheme.titleMedium),
          const Spacer(),
          if (city != null) InputChip(label: Text(city), onDeleted: onClear),
        ],
      ),
    );
  }
}
