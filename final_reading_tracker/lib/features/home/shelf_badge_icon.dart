import 'package:flutter/material.dart';
import 'package:provider/provider.dart';

import '../shelf/shelf_model.dart';

class ShelfBadgeIcon extends StatelessWidget {
  const ShelfBadgeIcon({super.key, required this.selected});

  final bool selected;

  @override
  Widget build(BuildContext context) {
    // select, а не watch: бейдж перерисуется только при смене числа книг,
    // а не при каждом loading/filter/refreshError в ShelfModel.
    final count = context.select<ShelfModel, int>((m) => m.count);
    return Badge(
      isLabelVisible: count > 0,
      label: Text('$count'),
      child: Icon(selected ? Icons.bookmarks : Icons.bookmarks_outlined),
    );
  }
}
