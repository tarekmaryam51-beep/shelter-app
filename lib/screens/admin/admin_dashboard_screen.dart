import 'package:flutter/material.dart';
import 'package:provider/provider.dart';

import '../../core/routes/app_routes.dart';
import '../../core/theme/app_spacing.dart';
import '../../data/models/dashboard_stats.dart';
import '../../data/repositories/shelter_repository.dart';
import '../../providers/auth_provider.dart';
import '../../widgets/app_feedback.dart';
import '../../widgets/primary_button.dart';
import '../../widgets/stat_card.dart';
import '../../widgets/state_views.dart';

/// Shelter staff dashboard (opened by logging in with the staff account).
class AdminDashboardScreen extends StatefulWidget {
  const AdminDashboardScreen({super.key});

  @override
  State<AdminDashboardScreen> createState() => _AdminDashboardScreenState();
}

class _AdminDashboardScreenState extends State<AdminDashboardScreen> {
  late Future<DashboardStats> _stats = context.read<ShelterRepository>().getDashboardStats();

  void _reload() => setState(() {
        _stats = context.read<ShelterRepository>().getDashboardStats();
      });

  /// Opens a management screen, and counts again when the staff come back.
  Future<void> _open(String route) async {
    await Navigator.pushNamed(context, route);
    if (mounted) _reload();
  }

  Future<void> _logout() async {
    final loggedOut = await AppFeedback.attempt(context, context.read<AuthProvider>().logout);
    if (loggedOut && mounted) Navigator.pushReplacementNamed(context, AppRoutes.login);
  }

  @override
  Widget build(BuildContext context) {
    final theme = Theme.of(context);
    final green = theme.colorScheme.secondary;

    return Scaffold(
      appBar: AppBar(
        title: const Text('Shelter Dashboard'),
        automaticallyImplyLeading: false,
        actions: [
          IconButton(
            tooltip: 'Log out',
            icon: const Icon(Icons.logout),
            onPressed: _logout,
          ),
        ],
      ),
      body: SafeArea(
        child: FutureBuilder<DashboardStats>(
          future: _stats,
          builder: (context, snapshot) {
            if (snapshot.hasError) {
              return ErrorView(message: 'Could not load the dashboard.', onRetry: _reload);
            }
            if (!snapshot.hasData) return const LoadingView();
            final stats = snapshot.data!;
            return ListView(
              padding: const EdgeInsets.all(AppSpacing.lg),
              children: [
                GridView(
                  shrinkWrap: true,
                  physics: const NeverScrollableScrollPhysics(),
                  gridDelegate: const SliverGridDelegateWithFixedCrossAxisCount(
                    crossAxisCount: 2,
                    mainAxisSpacing: AppSpacing.md,
                    crossAxisSpacing: AppSpacing.md,
                    mainAxisExtent: 150,
                  ),
                  children: [
                    StatCard(icon: Icons.pets, value: stats.totalAnimals, label: 'Total Animals'),
                    StatCard(icon: Icons.home, value: stats.available, label: 'Available'),
                    StatCard(icon: Icons.assignment_outlined, value: stats.pendingRequests, label: 'Pending Requests'),
                    StatCard(icon: Icons.warning_amber_rounded, value: stats.newReports, label: 'New Reports'),
                  ],
                ),
                const SizedBox(height: AppSpacing.xl),
                PrimaryButton(
                  label: 'Manage Animals',
                  backgroundColor: green,
                  onPressed: () => _open(AppRoutes.manageAnimals),
                ),
                const SizedBox(height: AppSpacing.md),
                PrimaryButton(
                  label: 'Manage Requests',
                  backgroundColor: green,
                  onPressed: () => _open(AppRoutes.manageRequests),
                ),
                const SizedBox(height: AppSpacing.md),
                PrimaryButton(
                  label: 'Manage Reports',
                  backgroundColor: green,
                  onPressed: () => _open(AppRoutes.manageReports),
                ),
              ],
            );
          },
        ),
      ),
    );
  }
}
