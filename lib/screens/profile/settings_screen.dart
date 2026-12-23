import 'package:flutter/material.dart';
import 'package:provider/provider.dart';

import '../../core/theme/app_spacing.dart';
import '../../providers/settings_provider.dart';
import '../../widgets/profile_menu_tile.dart';

/// Dark mode and notifications. The choices are saved in the database.
class SettingsScreen extends StatelessWidget {
  const SettingsScreen({super.key});

  @override
  Widget build(BuildContext context) {
    final settings = context.watch<SettingsProvider>();
    final colors = Theme.of(context).colorScheme;

    return Scaffold(
      appBar: AppBar(title: const Text('Settings')),
      body: ListView(
        padding: const EdgeInsets.all(AppSpacing.lg),
        children: [
          Card(
            color: colors.surfaceContainerHighest,
            child: Column(
              children: [
                ProfileMenuTile(
                  icon: Icons.dark_mode_outlined,
                  label: 'Dark mode',
                  onTap: () => settings.setDark(!settings.isDark),
                  trailing: Switch(value: settings.isDark, onChanged: settings.setDark),
                ),
                const Divider(height: 1),
                ProfileMenuTile(
                  icon: Icons.notifications_outlined,
                  label: 'Request updates badge',
                  onTap: () => settings.setNotifications(!settings.notificationsOn),
                  trailing: Switch(value: settings.notificationsOn, onChanged: settings.setNotifications),
                ),
                const Divider(height: 1),
                ProfileMenuTile(
                  icon: Icons.info_outline,
                  label: 'About Shelter',
                  onTap: () => showAboutDialog(
                    context: context,
                    applicationName: 'Shelter',
                    applicationVersion: '2.0.0',
                    applicationLegalese: 'Every Paw Deserves a Home.',
                  ),
                ),
              ],
            ),
          ),
        ],
      ),
    );
  }
}
