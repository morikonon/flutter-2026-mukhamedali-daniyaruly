import 'package:flutter/material.dart';
import 'package:url_launcher/url_launcher.dart';

// launchUrl возвращает bool: false — на телефоне нет приложения для ссылки, говорим об этом.
abstract final class LinkOpener {
  static Future<void> open(BuildContext context, Uri uri) async {
    final ok = await launchUrl(uri, mode: LaunchMode.externalApplication);
    if (!ok && context.mounted) {
      ScaffoldMessenger.of(context).showSnackBar(
        const SnackBar(content: Text('No app can open this link')),
      );
    }
  }
}
