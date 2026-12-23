import 'package:flutter/material.dart';
import 'package:image_picker/image_picker.dart';
import 'package:provider/provider.dart';

import '../core/theme/app_spacing.dart';
import '../data/services/photo_service.dart';
import 'app_feedback.dart';
import 'app_image.dart';

/// "Upload Photo – Tap to add" box. Tapping it opens the camera or the
/// gallery, and validation checks that a photo was added. The value of the
/// field is the path of the saved photo.
class PhotoUploadBox extends FormField<String> {
  PhotoUploadBox({
    super.key,
    required String title,
    super.initialValue,
    ValueChanged<String?>? onChanged,
  }) : super(
          autovalidateMode: AutovalidateMode.onUserInteractionIfError,
          validator: (value) => value == null ? 'Please add a photo' : null,
          builder: (state) {
            final theme = Theme.of(state.context);
            final colors = theme.colorScheme;
            final hasPhoto = state.value != null;

            void setPhoto(String? path) {
              state.didChange(path);
              onChanged?.call(path);
            }

            Future<void> pick() async {
              FocusManager.instance.primaryFocus?.unfocus();
              final photos = state.context.read<PhotoService>();
              final source = await _chooseSource(state.context);
              if (source == null || !state.mounted) return;
              await AppFeedback.attempt(state.context, () async {
                final path = await photos.pick(source);
                if (path != null && state.mounted) setPhoto(path);
              });
            }

            return Column(
              children: [
                InkWell(
                  borderRadius: BorderRadius.circular(AppSpacing.radiusLg),
                  onTap: () => hasPhoto ? setPhoto(null) : pick(),
                  child: AnimatedContainer(
                    duration: const Duration(milliseconds: 250),
                    height: 150,
                    width: double.infinity,
                    decoration: BoxDecoration(
                      color: colors.surfaceContainerHighest,
                      borderRadius: BorderRadius.circular(AppSpacing.radiusLg),
                      border: Border.all(color: state.hasError ? colors.error : colors.outline),
                    ),
                    clipBehavior: Clip.antiAlias,
                    child: hasPhoto
                        ? Stack(
                            fit: StackFit.expand,
                            children: [
                              AppImage(state.value!, alignment: Alignment.topCenter),
                              Positioned(
                                top: AppSpacing.sm,
                                right: AppSpacing.sm,
                                child: CircleAvatar(
                                  radius: 16,
                                  backgroundColor: colors.surface,
                                  child: Icon(Icons.close, size: 18, color: colors.onSurface),
                                ),
                              ),
                            ],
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

  /// Asks: take a new photo, or choose one from the gallery?
  static Future<ImageSource?> _chooseSource(BuildContext context) => showModalBottomSheet<ImageSource>(
        context: context,
        showDragHandle: true,
        builder: (context) => SafeArea(
          child: Column(
            mainAxisSize: MainAxisSize.min,
            children: [
              ListTile(
                leading: const Icon(Icons.photo_camera_outlined),
                title: const Text('Take a photo'),
                onTap: () => Navigator.pop(context, ImageSource.camera),
              ),
              ListTile(
                leading: const Icon(Icons.photo_library_outlined),
                title: const Text('Choose from gallery'),
                onTap: () => Navigator.pop(context, ImageSource.gallery),
              ),
            ],
          ),
        ),
      );
}
