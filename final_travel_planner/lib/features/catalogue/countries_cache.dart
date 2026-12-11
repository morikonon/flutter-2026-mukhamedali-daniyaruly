import 'dart:convert';
import 'dart:io';

import 'package:flutter/foundation.dart';
import 'package:path_provider/path_provider.dart';

import 'country.dart';

// Последний удачный список — в Documents: Temporary система может очистить в любой момент.
class CountriesCache {
  Future<File> _file() async {
    final dir = await getApplicationDocumentsDirectory();
    return File('${dir.path}/countries.json');
  }

  // В браузере нет файловой системы: там кэш просто выключен.
  Future<void> save(List<Country> list) async {
    if (kIsWeb) return;
    final file = await _file();
    await file.writeAsString(jsonEncode([for (final c in list) c.toJson()]));
  }

  Future<List<Country>?> load() async {
    if (kIsWeb) return null;
    final file = await _file();
    if (!await file.exists()) return null;
    try {
      final data = jsonDecode(await file.readAsString()) as List<dynamic>;
      return [
        for (final e in data) Country.fromJson(e as Map<String, dynamic>),
      ];
    } on FormatException {
      // битый файл кэша = кэша нет: экран покажет честный офлайн-вид
      return null;
    }
  }
}
