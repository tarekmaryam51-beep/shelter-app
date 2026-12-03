import 'package:flutter/material.dart';

import '../core/theme/app_spacing.dart';

/// Number tile on the admin dashboard (e.g. "120 Total Animals").
class StatCard extends StatelessWidget {
  const StatCard({super.key, required this.icon, required this.value, required this.label});

  final IconData icon;
  final int value;
  final String label;

  @override
  Widget build(BuildContext context) {
    final theme = Theme.of(context);
    return Card(
      child: Padding(
        padding: const EdgeInsets.all(AppSpacing.lg),
        child: Column(
          mainAxisAlignment: MainAxisAlignment.center,
          children: [
            Icon(icon, size: 36, color: theme.colorScheme.primary),
            const SizedBox(height: AppSpacing.sm),
            // Counts up from 0 when the dashboard opens.
            TweenAnimationBuilder<int>(
              tween: IntTween(begin: 0, end: value),
              duration: const Duration(milliseconds: 900),
              builder: (_, v, __) => Text('$v', style: theme.textTheme.titleLarge),
            ),
            Text(label, textAlign: TextAlign.center, style: theme.textTheme.labelMedium),
          ],
        ),
      ),
    );
  }
}
