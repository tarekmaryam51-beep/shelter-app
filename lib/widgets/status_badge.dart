import 'package:flutter/material.dart';

import '../core/theme/app_colors.dart';
import '../core/theme/app_spacing.dart';
import '../data/models/shelter_request.dart';

/// Coloured label for a request status: Pending, In Progress, Approved, Rejected.
class StatusBadge extends StatelessWidget {
  const StatusBadge({super.key, required this.status});

  final RequestStatus status;

  Color get _color => switch (status) {
        RequestStatus.pending => AppColors.pending,
        RequestStatus.inProgress => AppColors.inProgress,
        RequestStatus.approved => AppColors.approved,
        RequestStatus.rejected => AppColors.rejected,
      };

  @override
  Widget build(BuildContext context) {
    final onColor = status == RequestStatus.rejected ? AppColors.white : AppColors.textMain;
    return Container(
      padding: const EdgeInsets.symmetric(horizontal: AppSpacing.md, vertical: AppSpacing.xs),
      decoration: BoxDecoration(color: _color, borderRadius: BorderRadius.circular(AppSpacing.radiusSm)),
      child: Text(
        status.label,
        style: Theme.of(context).textTheme.labelMedium?.copyWith(color: onColor),
      ),
    );
  }
}
