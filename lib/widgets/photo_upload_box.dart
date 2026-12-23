import 'package:flutter/material.dart';

import '../core/constants/app_assets.dart';
import '../core/theme/app_spacing.dart';

/// "Upload Photo – Tap to add" box. In Phase 2 tapping it picks a sample
/// image (no camera / gallery plugin), and validation checks one was added.
class PhotoUploadBox extends FormField<String> {
  PhotoUploadBox({
    super.key,
    required String title,
    String sampleImage = AppAssets.puppy,
    super.initialValue,
    ValueChanged<String?>? onChanged,
  }) : super(
          autovalidateMode: AutovalidateMode.onUserInteractionIfError,
          validator: (value) => value == null ? 'Please add a photo' : null,
          builder: (state) {
            final theme = Theme.of(state.context);
            final colors = theme.colorScheme;
            final hasPhoto = state.value != null;

            return Column(
              children: [
                InkWell(
                  borderRadius: BorderRadius.circular(AppSpacing.radiusLg),
                  onTap: () {
                    state.didChange(hasPhoto ? null : sampleImage);
                    onChanged?.call(state.value);
                  },
                  child: AnimatedContainer(
                    duration: const Duration(milliseconds: 250),
                    height: 150,
                    width: double.infinity,
                    decoration: BoxDecoration(
                      color: colors.surfaceContainerHighest,
                      borderRadius: BorderRadius.circular(AppSpacing.radiusLg),
                      border: Border.all(color: state.hasError ? colors.error : colors.outline),
                      image: hasPhoto
                          ? DecorationImage(
                              image: AssetImage(state.value!),
                              fit: BoxFit.cover,
                              alignment: Alignment.topCenter,
                            )
                          : null,
                    ),
                    child: hasPhoto
                        ? Align(
                            alignment: Alignment.topRight,
                            child: Padding(
                              padding: const EdgeInsets.all(AppSpacing.sm),
                              child: CircleAvatar(
                                radius: 16,
                                backgroundColor: colors.surface,
                                child: Icon(Icons.close, size: 18, color: colors.onSurface),
                              ),
                            ),
                          )
                        : Column(
                            mainAxisAlignment: MainAxisAlignment.center,
                            children: [
                              Icon(Icons.photo_camera_outlined, size: 44, color: colors.onSurface),
                              const SizedBox(height: AppSpacing.sm),
                              Text(title, style: theme.textTheme.labelLarge),
                              Text('Tap to add', style: theme.textTheme.bodySmall),
                            ],
                          ),
                  ),
                ),
                if (state.hasError)
                  Padding(
                    padding: const EdgeInsets.only(top: AppSpacing.xs),
                    child: Text(state.errorText!, style: theme.textTheme.bodySmall?.copyWith(color: colors.error)),
                  ),
              ],
            );
          },
        );
}
