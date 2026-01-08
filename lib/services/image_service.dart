import 'dart:typed_data';
import 'package:image_picker/image_picker.dart';
import '../core/constants/app_constants.dart';

/// Abstract service untuk camera dan image operations
abstract class ImageService {
  /// Capture foto dari camera
  Future<XFile?> capturePhoto();

  /// Pick image dari gallery
  Future<XFile?> pickImage();

  /// Get image dari file path
  Future<Uint8List?> getImageBytes(String filePath);

  /// Request camera permission
  Future<bool> requestCameraPermission();

  /// Check camera permission status
  Future<bool> hasCameraPermission();

  /// Dispose resources
  void dispose();
}

/// Mock implementation dari ImageService untuk testing
class MockImageService implements ImageService {
  final ImagePicker _imagePicker = ImagePicker();

  @override
  Future<XFile?> capturePhoto() async {
    // Menggunakan image_picker dengan source camera + compression
    // Reduces image size ~50% yang mempercepat upload
    try {
      final photo = await _imagePicker.pickImage(
        source: ImageSource.camera,
        imageQuality: AppConstants.imageQuality, // 70% = smaller file size
        maxWidth: AppConstants.imageMaxWidth.toDouble(), // Limit to 1024px
        maxHeight: AppConstants.imageMaxHeight.toDouble(), // Limit to 1024px
      );
      return photo;
    } catch (e) {
      // Log error: Error capturing photo
      return null;
    }
  }

  @override
  Future<XFile?> pickImage() async {
    try {
      final image = await _imagePicker.pickImage(
        source: ImageSource.gallery,
        imageQuality: AppConstants.imageQuality, // 70% = smaller file size
        maxWidth: AppConstants.imageMaxWidth.toDouble(), // Limit to 1024px
        maxHeight: AppConstants.imageMaxHeight.toDouble(), // Limit to 1024px
      );
      return image;
    } catch (e) {
      // Log error: Error picking image
      return null;
    }
  }

  @override
  Future<Uint8List?> getImageBytes(String filePath) async {
    try {
      final file = XFile(filePath);
      return await file.readAsBytes();
    } catch (e) {
      // Log error: Error reading image bytes
      return null;
    }
  }

  @override
  Future<bool> requestCameraPermission() async {
    // TODO: Integrate dengan permission_handler package
    // Untuk saat ini, return true sebagai mock
    return true;
  }

  @override
  Future<bool> hasCameraPermission() async {
    // TODO: Check dengan permission_handler package
    // Untuk saat ini, return true sebagai mock
    return true;
  }

  @override
  void dispose() {
    // Cleanup jika diperlukan
  }
}
