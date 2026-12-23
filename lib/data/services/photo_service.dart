import 'dart:io';

import 'package:image_picker/image_picker.dart';
import 'package:path/path.dart' as p;
import 'package:path_provider/path_provider.dart';

import '../../core/errors/shelter_exception.dart';

/// Lets the user take or choose a photo, and keeps a copy inside the app.
/// The database stores only the path of that copy.
class PhotoService {
  const PhotoService();

  /// Returns the path of the saved photo, or null if the user cancelled.
  Future<String?> pick(ImageSource source) async {
    try {
      // A smaller photo loads faster and takes less space.
      final photo = await ImagePicker().pickImage(source: source, maxWidth: 1080, imageQuality: 80);
      if (photo == null) return null;

      final appFolder = await getApplicationDocumentsDirectory();
      final photos = await Directory(p.join(appFolder.path, 'photos')).create(recursive: true);
      final name = '${DateTime.now().microsecondsSinceEpoch}${p.extension(photo.path)}';
      final copy = await File(photo.path).copy(p.join(photos.path, name));
      return copy.path;
    } catch (_) {
      throw const ShelterException('Could not open the photo. Check the camera or gallery permission.');
    }
  }
}
