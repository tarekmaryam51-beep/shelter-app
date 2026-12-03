import 'package:flutter/material.dart';
import 'package:provider/provider.dart';

import '../../core/theme/app_spacing.dart';
import '../../providers/theme_provider.dart';
import '../../widgets/app_feedback.dart';
import '../../widgets/profile_menu_tile.dart';

class SettingsScreen extends StatefulWidget {
  const SettingsScreen({super.key});

  @override
  State<SettingsScreen> createState() => _SettingsScreenState();
}

class _SettingsScreenState extends State<SettingsScreen> {
  bool _notifications = true;

  @override
  Widget build(BuildContext context) {
    final themeProvider = context.watch<ThemeProvider>();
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
                  onTap: () => themeProvider.toggle(!themeProvider.isDark),
                  trailing: Switch(value: themeProvider.isDark, onChanged: themeProvider.toggle),
                ),
                const Divider(height: 1),
                ProfileMenuTile(
                  icon: Icons.notifications_outlined,
                  label: 'Notifications',
                  onTap: () => setState(() => _notifications = !_notifications),
                  trailing: Switch(
                    value: _notifications,
                    onChanged: (v) => setState(() => _notifications = v),
                  ),
                ),
                const Divider(height: 1),
                ProfileMenuTile(
                  icon: Icons.language,
                  label: 'Language',
                  onTap: () => AppFeedback.snack(context, 'Arabic will be added in a later phase.'),
                ),
                const Divider(height: 1),
                ProfileMenuTile(
                  icon: Icons.info_outline,
                  label: 'About Shelter',
                  onTap: () => showAboutDialog(
                    context: context,
                    applicationName: 'Shelter',
                    applicationVersion: '1.0.0 (Phase 2)',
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
