import 'dart:io';
import 'package:image_picker/image_picker.dart';
import 'package:permission_handler/permission_handler.dart';
import 'package:image/image.dart' as img;

class ImageService {
  final ImagePicker _picker = ImagePicker();

  /// Take photo from camera
  Future<File?> takePhoto() async {
    // Check camera permission
    final cameraStatus = await Permission.camera.request();
    if (!cameraStatus.isGranted) {
      throw 'تم رفض إذن الكاميرا';
    }

    final XFile? photo = await _picker.pickImage(
      source: ImageSource.camera,
      imageQuality: 85,
      maxWidth: 1920,
      maxHeight: 1920,
    );

    if (photo == null) return null;
    return File(photo.path);
  }

  /// Pick image from gallery
  Future<File?> pickFromGallery() async {
    // Check gallery permission
    final photosStatus = await Permission.photos.request();
    if (!photosStatus.isGranted) {
      // In Android 13+, check storage permission
      final storageStatus = await Permission.storage.request();
      if (!storageStatus.isGranted) {
        throw 'تم رفض إذن الوصول للصور';
      }
    }

    final XFile? image = await _picker.pickImage(
      source: ImageSource.gallery,
      imageQuality: 85,
      maxWidth: 1920,
      maxHeight: 1920,
    );

    if (image == null) return null;
    return File(image.path);
  }

  /// Compress image
  Future<File> compressImage(File imageFile) async {
    // Read image
    final bytes = await imageFile.readAsBytes();
    img.Image? image = img.decodeImage(bytes);

    if (image == null) return imageFile;

    // Resize if too big
    if (image.width > 1920 || image.height > 1920) {
      image = img.copyResize(
        image,
        width: image.width > image.height ? 1920 : null,
        height: image.height > image.width ? 1920 : null,
      );
    }

    // Compress to 85%
    final compressedBytes = img.encodeJpg(image, quality: 85);

    // Save
    final compressedFile = File(imageFile.path)
      ..writeAsBytesSync(compressedBytes);

    return compressedFile;
  }

  /// Check file size
  Future<bool> isFileSizeValid(File file, {int maxSizeInMB = 10}) async {
    final bytes = await file.length();
    final maxBytes = maxSizeInMB * 1024 * 1024;
    return bytes <= maxBytes;
  }
}
