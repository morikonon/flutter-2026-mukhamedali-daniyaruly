import 'dart:io';

import 'package:flutter/material.dart';
import 'package:image_picker/image_picker.dart';
import 'package:path_provider/path_provider.dart';
import 'package:permission_handler/permission_handler.dart';
import 'package:provider/provider.dart';

import 'settings_model.dart';

// Фото профиля: камера только после разрешения, все статусы обработаны.
class ProfilePhoto extends StatefulWidget {
  const ProfilePhoto({super.key});

  @override
  State<ProfilePhoto> createState() => _ProfilePhotoState();
}

class _ProfilePhotoState extends State<ProfilePhoto> {
  Future<void> _pick(ImageSource source) async {
    final picked = await ImagePicker().pickImage(
      source: source,
      maxWidth: 1024,
      imageQuality: 85,
    );
    // Cancel в пикере → null, ничего не меняем.
    if (picked == null) return;
    // Копия в Documents: временную папку ОС чистит, а фото должно пережить перезапуск.
    final dir = await getApplicationDocumentsDirectory();
    final saved = await File(picked.path).copy('${dir.path}/avatar.jpg');
    // Путь тот же — выбрасываем старую картинку из кэша изображений.
    await FileImage(saved).evict();
    if (!mounted) return;
    await context.read<SettingsModel>().setAvatar(saved.path);
  }

  Future<void> _takePhoto() async {
    final status = await Permission.camera.request();
    if (!mounted) return;
    switch (status) {
      case PermissionStatus.granted || PermissionStatus.limited:
        await _pick(ImageSource.camera);
      case PermissionStatus.permanentlyDenied:
        await _askOpenSettings();
      case PermissionStatus.denied ||
          PermissionStatus.restricted ||
          PermissionStatus.provisional:
        ScaffoldMessenger.of(context).showSnackBar(
          const SnackBar(content: Text('Camera access is needed for a photo.')),
        );
    }
  }

  Future<void> _askOpenSettings() async {
    final open = await showDialog<bool>(
      context: context,
      builder: (ctx) => AlertDialog(
        title: const Text('Camera is blocked'),
        content: const Text(
          'You turned camera access off. Open Settings to allow it.',
        ),
        actions: [
          TextButton(
            onPressed: () => Navigator.pop(ctx, false),
            child: const Text('Cancel'),
          ),
          FilledButton(
            onPressed: () => Navigator.pop(ctx, true),
            child: const Text('Open settings'),
          ),
        ],
      ),
    );
    if (open == true) await openAppSettings();
  }

  @override
  Widget build(BuildContext context) {
    final path = context.select<SettingsModel, String?>((s) => s.avatarPath);
    final file = path == null ? null : File(path);
    final hasPhoto = file != null && file.existsSync();
    return Padding(
      padding: const EdgeInsets.all(16),
      child: Column(
        children: [
          CircleAvatar(
            radius: 48,
            backgroundImage: hasPhoto ? FileImage(file) : null,
            child: hasPhoto ? null : const Icon(Icons.person, size: 48),
          ),
          const SizedBox(height: 12),
          Wrap(
            spacing: 8,
            runSpacing: 8,
            alignment: WrapAlignment.center,
            children: [
              OutlinedButton.icon(
                onPressed: () => _pick(ImageSource.gallery),
                icon: const Icon(Icons.photo),
                label: const Text('Choose photo'),
              ),
              OutlinedButton.icon(
                onPressed: _takePhoto,
                icon: const Icon(Icons.camera_alt),
                label: const Text('Take photo'),
              ),
            ],
          ),
        ],
      ),
    );
  }
}
