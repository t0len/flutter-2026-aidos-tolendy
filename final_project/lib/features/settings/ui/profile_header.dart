import 'dart:io';

import 'package:flutter/material.dart';
import 'package:provider/provider.dart';

import '../../../core/app/app_info.dart';
import '../../auth/state/auth_notifier.dart';
import '../data/photo_outcome.dart';
import '../data/profile_photo_repository.dart';
import '../state/settings_notifier.dart';

class ProfileHeader extends StatelessWidget {
  const ProfileHeader({super.key});

  Future<void> _takePhoto(BuildContext context) async {
    final photos = context.read<ProfilePhotoRepository>();
    final settings = context.read<SettingsNotifier>();
    final messenger = ScaffoldMessenger.of(context);
    final result = await photos.takePhoto();
    final path = result.path;
    switch (result.outcome) {
      case PhotoOutcome.saved when path != null:
        await settings.setPhotoPath(path);
      case PhotoOutcome.saved || PhotoOutcome.cancelled:
        return;
      case PhotoOutcome.denied:
        messenger.showSnackBar(
          const SnackBar(
            content: Text('Without the camera there is no photo.'),
          ),
        );
      case PhotoOutcome.permanentlyDenied:
        if (!context.mounted) return;
        if (await _askOpenSettings(context)) await photos.openSettings();
    }
  }

  Future<bool> _askOpenSettings(BuildContext context) async {
    final answer = await showDialog<bool>(
      context: context,
      builder: (context) => AlertDialog(
        title: const Text('Camera is blocked'),
        content: const Text(
          'Allow the camera for ${AppInfo.name} in the system settings.',
        ),
        actions: [
          TextButton(
            onPressed: () => Navigator.of(context).pop(false),
            child: const Text('Not now'),
          ),
          FilledButton(
            onPressed: () => Navigator.of(context).pop(true),
            child: const Text('Open settings'),
          ),
        ],
      ),
    );
    return answer ?? false;
  }

  @override
  Widget build(BuildContext context) {
    final photo = context.select<SettingsNotifier, String?>(
      (s) => s.settings.photoPath,
    );
    final name = context.select<AuthNotifier, String>(
      (a) => a.user?.fullName ?? 'Student',
    );
    final file = photo == null ? null : File(photo);
    final hasPhoto = file != null && file.existsSync();
    return ListTile(
      contentPadding: const EdgeInsets.all(16),
      leading: CircleAvatar(
        radius: 32,
        backgroundImage: hasPhoto ? FileImage(file) : null,
        child: hasPhoto ? null : const Icon(Icons.person, size: 32),
      ),
      title: Text(name, style: Theme.of(context).textTheme.titleLarge),
      subtitle: TextButton.icon(
        style: TextButton.styleFrom(alignment: Alignment.centerLeft),
        onPressed: () => _takePhoto(context),
        icon: const Icon(Icons.photo_camera_outlined),
        label: const Text('Take a profile photo'),
      ),
    );
  }
}
