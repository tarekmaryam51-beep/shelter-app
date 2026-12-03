import 'package:flutter/material.dart';

import '../core/theme/app_spacing.dart';

/// Lays its children out in one row, all with the same width.
class PillRow extends StatelessWidget {
  const PillRow({super.key, required this.children});

  final List<Widget> children;

  @override
  Widget build(BuildContext context) {
    return Row(
      spacing: AppSpacing.sm,
      children: [for (final child in children) Expanded(child: child)],
    );
  }
}
