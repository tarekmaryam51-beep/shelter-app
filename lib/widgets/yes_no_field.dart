import 'package:flutter/material.dart';

import '../core/theme/app_spacing.dart';

/// A "Yes / No" question with radio-style options and validation.
class YesNoField extends FormField<bool> {
  YesNoField({
    super.key,
    required String question,
    ValueChanged<bool>? onChanged,
    super.initialValue,
  }) : super(
          autovalidateMode: AutovalidateMode.onUserInteractionIfError,
          validator: (value) => value == null ? 'Please choose an answer' : null,
          builder: (state) {
            final theme = Theme.of(state.context);

            Widget option(bool value, String text) {
              final selected = state.value == value;
              return InkWell(
                borderRadius: BorderRadius.circular(AppSpacing.radiusSm),
                onTap: () {
                  state.didChange(value);
                  onChanged?.call(value);
                },
                child: Padding(
                  padding: const EdgeInsets.symmetric(vertical: AppSpacing.xs, horizontal: AppSpacing.xs),
                  child: Row(
                    mainAxisSize: MainAxisSize.min,
                    children: [
                      Icon(
                        selected ? Icons.radio_button_checked : Icons.radio_button_unchecked,
                        color: selected ? theme.colorScheme.primary : theme.colorScheme.onSurfaceVariant,
                      ),
                      const SizedBox(width: AppSpacing.sm),
                      Text(text, style: theme.textTheme.bodyMedium),
                    ],
                  ),
                ),
              );
            }

            return Column(
              crossAxisAlignment: CrossAxisAlignment.start,
              children: [
                Text(question, style: theme.textTheme.bodyLarge?.copyWith(fontWeight: FontWeight.w600)),
                const SizedBox(height: AppSpacing.xs),
                Row(children: [option(true, 'Yes'), const SizedBox(width: AppSpacing.xl), option(false, 'No')]),
                if (state.hasError)
                  Padding(
                    padding: const EdgeInsets.only(left: AppSpacing.md),
                    child: Text(
                      state.errorText!,
                      style: theme.textTheme.bodySmall?.copyWith(color: theme.colorScheme.error),
                    ),
                  ),
              ],
            );
          },
        );
}
