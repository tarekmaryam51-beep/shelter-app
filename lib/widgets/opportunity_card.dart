import 'package:flutter/material.dart';

import '../core/theme/app_spacing.dart';
import '../data/models/volunteer_opportunity.dart';
import 'app_image.dart';

/// Volunteer opportunity row. Highlights when selected.
class OpportunityCard extends StatelessWidget {
  const OpportunityCard({
    super.key,
    required this.opportunity,
    required this.selected,
    required this.onTap,
    this.applied = false,
  });

  final VolunteerOpportunity opportunity;
  final bool selected;
  final VoidCallback onTap;

  /// True if the user already applied for this activity.
  final bool applied;

  @override
  Widget build(BuildContext context) {
    final theme = Theme.of(context);
    final colors = theme.colorScheme;

    return GestureDetector(
      onTap: onTap,
      child: AnimatedContainer(
        duration: const Duration(milliseconds: 250),
        padding: const EdgeInsets.all(AppSpacing.sm),
        // Same height for one-line and two-line titles.
        constraints: const BoxConstraints(minHeight: 100),
        decoration: BoxDecoration(
          color: colors.surfaceContainerHighest,
          borderRadius: BorderRadius.circular(AppSpacing.radiusLg),
          border: Border.all(
            color: selected ? colors.primary : colors.outline.withAlpha(120),
            width: selected ? 2 : 1,
          ),
          boxShadow: [
            BoxShadow(color: colors.shadow.withAlpha(selected ? 40 : 15), blurRadius: 8, offset: const Offset(0, 3)),
          ],
        ),
        child: Row(
          children: [
            ClipRRect(
              borderRadius: BorderRadius.circular(AppSpacing.radiusSm),
              child: AppImage(opportunity.imagePath, width: 84, height: 64),
            ),
            const SizedBox(width: AppSpacing.md),
            Expanded(
              child: Column(
                crossAxisAlignment: CrossAxisAlignment.start,
                children: [
                  Text(
                    opportunity.title,
                    style: theme.textTheme.bodyLarge?.copyWith(fontWeight: FontWeight.w600, color: colors.secondary),
                  ),
                  Text('${opportunity.date}\n${opportunity.place}', style: theme.textTheme.bodySmall),
                  if (applied) Text('Applied', style: theme.textTheme.labelMedium?.copyWith(color: colors.primary)),
                ],
              ),
            ),
            Icon(
              selected ? Icons.check_circle : Icons.arrow_forward,
              color: selected ? colors.primary : colors.secondary,
            ),
          ],
        ),
      ),
    );
  }
}
