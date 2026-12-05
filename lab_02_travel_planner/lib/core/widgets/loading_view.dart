import 'package:flutter/material.dart';

// Общие виды состояний (R21): оба списка показывают загрузку/ошибку/пусто одинаково.
class LoadingView extends StatelessWidget {
  const LoadingView({super.key});

  @override
  Widget build(BuildContext context) =>
      const Center(child: CircularProgressIndicator());
}
