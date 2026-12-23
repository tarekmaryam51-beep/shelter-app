import 'package:flutter/material.dart';
import 'package:provider/provider.dart';

import '../../core/routes/app_routes.dart';
import '../../core/theme/app_spacing.dart';
import '../../providers/auth_provider.dart';
import '../../providers/navigation_provider.dart';
import '../../providers/pets_provider.dart';
import '../../widgets/app_feedback.dart';
import '../../widgets/leaf_background.dart';
import '../../widgets/profile_menu_tile.dart';

class ProfileScreen extends StatelessWidget {
  const ProfileScreen({super.key});

  Future<void> _logout(BuildContext context) async {
    final confirmed = await AppFeedback.confirm(
      context,
      title: 'Log out?',
      message: 'You will need to log in again to send requests.',
      yes: 'Log Out',
    );
    if (!confirmed || !context.mounted) return;
    final loggedOut = await AppFeedback.attempt(context, context.read<AuthProvider>().logout);
    if (!loggedOut || !context.mounted) return;
    context.read<NavigationProvider>().goTo(NavigationProvider.home);
    Navigator.pushNamedAndRemoveUntil(context, AppRoutes.login, (_) => false);
  }

  @override
  Widget build(BuildContext context) {
    final theme = Theme.of(context);
    final colors = theme.colorScheme;
    // Null for a moment while logging out.
    final user = context.watch<AuthProvider>().user;
    if (user == null) return const SizedBox();

    return LeafBackground(
        mirrored: true,
        showBottom: false,
        child: SafeArea(
          child: ListView(
            padding: const EdgeInsets.all(AppSpacing.lg),
            children: [
              const SizedBox(height: AppSpacing.lg),
              Center(
                child: Container(
                  padding: const EdgeInsets.all(AppSpacing.xs),
                  decoration:
                      BoxDecoration(shape: BoxShape.circle, border: Border.all(color: colors.primary, width: 3)),
                  child: CircleAvatar(
                    radius: 56,
                    backgroundColor: colors.primaryContainer,
                    child: Text(user.initials, style: theme.textTheme.headlineMedium?.copyWith(color: colors.primary)),
                  ),
                ),
              ),
              const SizedBox(height: AppSpacing.md),
              Text(user.name, textAlign: TextAlign.center, style: theme.textTheme.titleLarge),
              Text(user.email, textAlign: TextAlign.center, style: theme.textTheme.bodySmall),
              const SizedBox(height: AppSpacing.xl),
              Card(
                color: colors.surfaceContainerHighest,
                child: Column(
                  children: [
                    ProfileMenuTile(
                      icon: Icons.edit_outlined,
                      label: 'Edit Profile',
                      onTap: () => Navigator.pushNamed(context, AppRoutes.editProfile),
                    ),
                    const Divider(height: 1),
                    ProfileMenuTile(
                      icon: Icons.assignment_outlined,
                      label: 'My Requests',
                      onTap: () => context.read<NavigationProvider>().goTo(NavigationProvider.requests),
                    ),
                    const Divider(height: 1),
                    ProfileMenuTile(
                      icon: Icons.favorite_border,
                      label: 'My Favourites',
                      onTap: () {
                        context.read<PetsProvider>().showFavoritesOnly(true);
                        context.read<NavigationProvider>().goTo(NavigationProvider.explore);
                      },
                    ),
                    const Divider(height: 1),
                    ProfileMenuTile(
                      icon: Icons.settings_outlined,
                      label: 'Settings',
                      onTap: () => Navigator.pushNamed(context, AppRoutes.settings),
                    ),
                    const Divider(height: 1),
                    ProfileMenuTile(
                      icon: Icons.logout,
                      label: 'Log Out',
                      isDestructive: true,
                      onTap: () => _logout(context),
                    ),
                  ],
                ),
              ),
            ],
          ),
        ));
  }
}
