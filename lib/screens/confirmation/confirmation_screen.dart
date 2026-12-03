import 'package:flutter/material.dart';
import 'package:provider/provider.dart';

import '../../core/routes/app_routes.dart';
import '../../core/theme/app_spacing.dart';
import '../../providers/navigation_provider.dart';
import '../../widgets/primary_button.dart';

/// Shown after any submitted form (adoption, stray report, volunteer).
class ConfirmationScreen extends StatelessWidget {
  const ConfirmationScreen({super.key, this.message});

  final String? message;

  void _goTo(BuildContext context, int tab) {
    context.read<NavigationProvider>().goTo(tab);
    // Clear the form screens and return to the bottom-nav shell.
    Navigator.popUntil(context, ModalRoute.withName(AppRoutes.main));
  }

  @override
  Widget build(BuildContext context) {
    final theme = Theme.of(context);
    final colors = theme.colorScheme;

    return PopScope(
      canPop: false,
      onPopInvokedWithResult: (didPop, _) {
        if (!didPop) _goTo(context, NavigationProvider.home);
      },
      child: Scaffold(
        body: SafeArea(
          child: Center(
            child: SingleChildScrollView(
              padding: const EdgeInsets.all(AppSpacing.xl),
              child: Column(
                children: [
                  // The check mark pops in with a small bounce.
                  TweenAnimationBuilder<double>(
                    tween: Tween(begin: 0, end: 1),
                    duration: const Duration(milliseconds: 700),
                    curve: Curves.elasticOut,
                    builder: (_, scale, child) => Transform.scale(scale: scale, child: child),
                    child: CircleAvatar(
                      radius: 56,
                      backgroundColor: colors.primaryContainer,
                      child: Icon(Icons.check_rounded, size: 72, color: colors.primary),
                    ),
                  ),
                  const SizedBox(height: AppSpacing.xl),
                  Text('Request Submitted!', style: theme.textTheme.headlineMedium),
                  const SizedBox(height: AppSpacing.md),
                  Text(
                    message ?? 'Your request was sent successfully. You can review its status in My Requests.',
                    textAlign: TextAlign.center,
                    style: theme.textTheme.bodyLarge,
                  ),
                  const SizedBox(height: AppSpacing.xxl),
                  PrimaryButton(
                    label: 'View My Requests',
                    onPressed: () => _goTo(context, NavigationProvider.requests),
                  ),
                  const SizedBox(height: AppSpacing.sm),
                  TextButton(
                    onPressed: () => _goTo(context, NavigationProvider.home),
                    child: const Text('Back to Home'),
                  ),
                ],
              ),
            ),
          ),
        ),
      ),
    );
  }
}
