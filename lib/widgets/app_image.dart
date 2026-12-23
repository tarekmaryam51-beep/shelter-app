import 'dart:io';

import 'package:flutter/material.dart';

/// Shows a bundled image or a photo saved on the phone, depending on [path].
/// If the file is missing it shows a paw instead of an error.
class AppImage extends StatelessWidget {
  const AppImage(this.path,
      {super.key, this.width, this.height, this.fit = BoxFit.cover, this.alignment = Alignment.center});

  final String path;
  final double? width;
  final double? height;
  final BoxFit fit;

  /// Which part of the photo stays visible when it is cropped.
  final Alignment alignment;

  @override
  Widget build(BuildContext context) {
    final ImageProvider image = path.startsWith('assets/') ? AssetImage(path) : FileImage(File(path));
    return Image(
      image: image,
      width: width,
      height: height,
      fit: fit,
      alignment: alignment,
      errorBuilder: (context, _, __) => Container(
        width: width,
        height: height,
        color: Theme.of(context).colorScheme.primaryContainer,
        child: Icon(Icons.pets, color: Theme.of(context).colorScheme.primary),
      ),
    );
  }
}
