import 'package:flutter/material.dart';

import '../core/theme/app_spacing.dart';
import '../data/models/shelter_request.dart';
import 'app_image.dart';
import 'status_badge.dart';

/// One request on My Requests: image, title, date and status.
class RequestCard extends StatelessWidget {
  const RequestCard({super.key, required this.request, this.onTap, this.showUpdate = false});

  final ShelterRequest request;
  final VoidCallback? onTap;

  /// Marks a request that the shelter updated (only on My Requests).
  final bool showUpdate;

  static const _months = [
    'January',
    'February',
    'March',
    'April',
    'May',
    'June',
    'July',
    'August',
    'September',
    'October',
    'November',
    'December'
  ];

  String get _date => '${_months[request.date.month - 1]} ${request.date.day}, ${request.date.year}';

  @override
  Widget build(BuildContext context) {
    final theme = Theme.of(context);
    return Card(
      clipBehavior: Clip.antiAlias,
      child: InkWell(
        onTap: onTap,
        child: Padding(
          padding: const EdgeInsets.all(AppSpacing.md),
          child: Row(
            children: [
              ClipRRect(
                borderRadius: BorderRadius.circular(AppSpacing.radiusSm),
                child: AppImage(request.imagePath, width: 76, height: 76),
              ),
              const SizedBox(width: AppSpacing.md),
              Expanded(
                child: Column(
                  crossAxisAlignment: CrossAxisAlignment.start,
                  children: [
                    Text(
                      request.title,
                      maxLines: 2,
                      overflow: TextOverflow.ellipsis,
                      style: theme.textTheme.bodyLarge?.copyWith(
                        fontWeight: FontWeight.w600,
                        color: theme.colorScheme.tertiary,
                      ),
                    ),
                    const SizedBox(height: AppSpacing.xs),
                    Text(_date, style: theme.textTheme.bodySmall),
                    if (showUpdate && request.hasUpdate)
                      Text(
                        'New update',
                        style: theme.textTheme.labelMedium?.copyWith(color: theme.colorScheme.primary),
                      ),
                  ],
                ),
              ),
              const SizedBox(width: AppSpacing.sm),
              StatusBadge(status: request.status),
            ],
          ),
        ),
      ),
    );
  }
}
