import 'package:flutter/material.dart';

import '../core/theme/app_spacing.dart';
import '../data/models/shelter_request.dart';
import 'app_image.dart';
import 'status_badge.dart';

/// Everything the user wrote in a request: photo, status and all the answers.
/// Shown in a bottom sheet by My Requests and by the admin screens.
class RequestDetails extends StatelessWidget {
  const RequestDetails({super.key, required this.request, this.actions = const []});

  final ShelterRequest request;

  /// Buttons at the end, for example "Cancel Request" or the new status.
  final List<Widget> actions;

  /// Opens the sheet with this content.
  static Future<T?> show<T>(BuildContext context, RequestDetails details) => showModalBottomSheet<T>(
        context: context,
        showDragHandle: true,
        isScrollControlled: true, // the sheet can be taller than half the screen
        useSafeArea: true,
        builder: (_) => details,
      );

  @override
  Widget build(BuildContext context) {
    final theme = Theme.of(context);
    return SafeArea(
      child: SingleChildScrollView(
        padding: const EdgeInsets.fromLTRB(AppSpacing.lg, 0, AppSpacing.lg, AppSpacing.lg),
        child: Column(
          mainAxisSize: MainAxisSize.min,
          crossAxisAlignment: CrossAxisAlignment.stretch,
          children: [
            ClipRRect(
              borderRadius: BorderRadius.circular(AppSpacing.radiusLg),
              child: AppImage(request.imagePath, height: 160, alignment: Alignment.topCenter),
            ),
            const SizedBox(height: AppSpacing.lg),
            Row(
              children: [
                Expanded(child: Text(request.title, style: theme.textTheme.titleMedium)),
                const SizedBox(width: AppSpacing.sm),
                StatusBadge(status: request.status),
              ],
            ),
            const SizedBox(height: AppSpacing.md),
            for (final entry in request.details.entries)
              Padding(
                padding: const EdgeInsets.only(bottom: AppSpacing.sm),
                child: Row(
                  crossAxisAlignment: CrossAxisAlignment.start,
                  children: [
                    SizedBox(width: 130, child: Text(entry.key, style: theme.textTheme.bodySmall)),
                    Expanded(child: Text(entry.value, style: theme.textTheme.bodyMedium)),
                  ],
                ),
              ),
            const SizedBox(height: AppSpacing.sm),
            ...actions,
          ],
        ),
      ),
    );
  }
}
