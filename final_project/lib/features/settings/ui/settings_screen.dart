import 'package:flutter/material.dart';
import 'package:provider/provider.dart';

import '../../../core/app/app_info.dart';
import '../../../core/routes.dart';
import '../../auth/state/auth_notifier.dart';
import '../../plans/model/plan_filter.dart';
import '../state/settings_notifier.dart';
import 'profile_header.dart';

class SettingsScreen extends StatelessWidget {
  const SettingsScreen({super.key});

  Future<void> _signOut(BuildContext context) async {
    final auth = context.read<AuthNotifier>();
    final sure = await showDialog<bool>(
      context: context,
      builder: (context) => AlertDialog(
        title: const Text('Sign out?'),
        actions: [
          TextButton(
            onPressed: () => Navigator.of(context).pop(false),
            child: const Text('Cancel'),
          ),
          FilledButton(
            onPressed: () => Navigator.of(context).pop(true),
            child: const Text('Sign out'),
          ),
        ],
      ),
    );
    if (sure ?? false) await auth.signOut();
  }

  @override
  Widget build(BuildContext context) {
    final settings = context.watch<SettingsNotifier>();
    return Scaffold(
      appBar: AppBar(title: const Text('Profile & settings')),
      body: ListView(
        children: [
          const ProfileHeader(),
          const Divider(),
          SwitchListTile(
            secondary: const Icon(Icons.dark_mode_outlined),
            title: const Text('Dark mode'),
            value: settings.darkMode,
            onChanged: settings.setDarkMode,
          ),
          ListTile(
            leading: const Icon(Icons.filter_alt_outlined),
            title: const Text('Plan filter on start'),
            trailing: DropdownButton<PlanFilter>(
              value: settings.settings.defaultFilter,
              items: [
                for (final f in PlanFilter.values)
                  DropdownMenuItem(value: f, child: Text(f.label)),
              ],
              onChanged: (f) {
                if (f != null) settings.setDefaultFilter(f);
              },
            ),
          ),
          ListTile(
            leading: const Icon(Icons.info_outline),
            title: const Text('About ${AppInfo.name}'),
            onTap: () => Navigator.of(context).pushNamed(Routes.about),
          ),
          ListTile(
            leading: const Icon(Icons.logout),
            title: const Text('Sign out'),
            onTap: () => _signOut(context),
          ),
        ],
      ),
    );
  }
}
