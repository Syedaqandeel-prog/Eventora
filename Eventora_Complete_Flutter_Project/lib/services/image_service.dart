import 'dart:io';

import 'package:image_picker/image_picker.dart';
import 'package:path/path.dart' as p;
import 'package:path_provider/path_provider.dart';

/// Picks an image from the gallery and copies it into the app's private
/// documents folder so it survives app restarts.
class ImageService {
  ImageService._();

  static final ImagePicker _picker = ImagePicker();

  /// Returns the stored file path, or null if the user cancelled / it failed.
  static Future<String?> pickFromGallery() async {
    try {
      final picked = await _picker.pickImage(
        source: ImageSource.gallery,
        maxWidth: 1600,
        imageQuality: 85,
      );
      if (picked == null) return null;
      final dir = await getApplicationDocumentsDirectory();
      final name = 'img_${DateTime.now().millisecondsSinceEpoch}${p.extension(picked.path)}';
      final saved = await File(picked.path).copy(p.join(dir.path, name));
      return saved.path;
    } catch (_) {
      return null;
    }
  }
}
