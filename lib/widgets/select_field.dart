import 'package:flutter/material.dart';

import '../core/theme/app_spacing.dart';

/// A "Select type  >" field that opens a bottom sheet of options.
/// Works inside a [Form] and supports validation.
class SelectField extends FormField<String> {
  SelectField({
    super.key,
    this.label,
    required String hint,
    required List<String> options,
    super.initialValue,
    ValueChanged<String>? onChanged,
    super.validator,
  }) : super(
          autovalidateMode: AutovalidateMode.onUserInteractionIfError,
          builder: (state) {
            final context = state.context;
            final theme = Theme.of(context);
            final colors = theme.colorScheme;
            final hasError = state.hasError;

            Future<void> pick() async {
              // Otherwise the keyboard opens again when the sheet closes.
              FocusManager.instance.primaryFocus?.unfocus();
              final picked = await showModalBottomSheet<String>(
                context: context,
                showDragHandle: true,
                builder: (_) => SafeArea(
                  child: ListView(
                    shrinkWrap: true,
                    children: [
                      for (final option in options)
                        ListTile(
                          title: Text(option),
                          trailing: option == state.value ? Icon(Icons.check_circle, color: colors.primary) : null,
                          onTap: () => Navigator.pop(context, option),
                        ),
                    ],
                  ),
                ),
              );
              if (picked != null) {
                state.didChange(picked);
                onChanged?.call(picked);
              }
            }

            return Column(
              crossAxisAlignment: CrossAxisAlignment.start,
              children: [
                if (label != null) ...[
                  Text(label, style: theme.textTheme.bodyLarge?.copyWith(fontWeight: FontWeight.w600)),
                  const SizedBox(height: AppSpacing.sm),
                ],
                InkWell(
                  onTap: pick,
                  borderRadius: BorderRadius.circular(AppSpacing.radiusLg),
                  child: InputDecorator(
                    isEmpty: state.value == null,
                    decoration: InputDecoration(
                      hintText: hint,
                      hintMaxLines: 1,
                      contentPadding: const EdgeInsets.only(left: AppSpacing.lg, top: 14, bottom: 14),
                      errorText: hasError ? state.errorText : null,
                      suffixIcon: const Icon(Icons.keyboard_arrow_down_rounded),
                      suffixIconConstraints: const BoxConstraints(minWidth: 40, minHeight: 48),
                    ),
                    child: state.value == null ? null : Text(state.value!, style: theme.textTheme.bodyMedium),
                  ),
                ),
              ],
            );
          },
        );

  final String? label;
}
