import 'dart:io';

import 'package:flutter/material.dart';
import 'package:flutter_riverpod/flutter_riverpod.dart';
import 'package:image_picker/image_picker.dart';

import '../../../core/theme/app_colors.dart';
import '../../../core/constants/app_constants.dart';
import '../../../providers/app_providers.dart';
import '../../../services/image_service.dart';
import '../../../services/api_detection_service.dart';
import '../../../widgets/shared_widgets.dart';
import 'result_screen.dart';

/// Camera Screen untuk capture atau pick foto buah
class CameraScreen extends ConsumerStatefulWidget {
  const CameraScreen({super.key});

  @override
  ConsumerState<CameraScreen> createState() => _CameraScreenState();
}

class _CameraScreenState extends ConsumerState<CameraScreen> {
  XFile? _selectedImage;
  bool _isProcessing = false;
  String? _lastError; // Store last error for retry
  int _retryCount = 0; // Track retry attempts

  @override
  Widget build(BuildContext context) {
    final imageService = ref.watch(imageServiceProvider);

    return Scaffold(
      body: _selectedImage == null
          ? _buildCameraPreview(context, imageService)
          : _buildImagePreview(context),
    );
  }

  /// Build camera preview dengan UI overlay
  Widget _buildCameraPreview(BuildContext context, ImageService imageService) {
    return Stack(
      children: [
        // Camera preview atau placeholder
        Container(
          color: Colors.black,
          child: Center(
            child: Column(
              mainAxisAlignment: MainAxisAlignment.center,
              children: [
                // Placeholder camera icon
                Container(
                  width: 120,
                  height: 120,
                  decoration: BoxDecoration(
                    shape: BoxShape.circle,
                    color: AppColors.primary.withValues(alpha: 0.2),
                    border: Border.all(
                      color: AppColors.primary,
                      width: 2,
                    ),
                  ),
                  child: const Icon(
                    Icons.camera_alt,
                    size: 60,
                    color: AppColors.primary,
                  ),
                ),
                const SizedBox(height: AppConstants.spacing24),
                Text(
                  'Arahkan Kamera ke Buah',
                  style: Theme.of(context).textTheme.headlineSmall?.copyWith(
                        color: Colors.white,
                        fontWeight: FontWeight.w600,
                      ),
                ),
                const SizedBox(height: AppConstants.spacing8),
                Padding(
                  padding: const EdgeInsets.symmetric(
                    horizontal: AppConstants.spacing24,
                  ),
                  child: Text(
                    'Pastikan pencahayaan cukup dan permukaan buah terlihat dengan jelas',
                    style: Theme.of(context).textTheme.bodyMedium?.copyWith(
                          color: Colors.white70,
                        ),
                    textAlign: TextAlign.center,
                  ),
                ),
              ],
            ),
          ),
        ),

        // Overlay grid
        Positioned.fill(
          child: CustomPaint(
            painter: _GridPainter(),
          ),
        ),

        // Capture button di bawah
        Positioned(
          bottom: 32,
          left: 0,
          right: 0,
          child: Column(
            children: [
              Row(
                mainAxisAlignment: MainAxisAlignment.spaceEvenly,
                children: [
                  // Flash toggle
                  _ToggleButton(
                    icon: Icons.flash_on,
                    onPressed: () {
                      // TODO: Implement flash toggle
                    },
                  ),

                  // Capture button (main)
                  GestureDetector(
                    onTap: _isProcessing
                        ? null
                        : () {
                            _capturePhoto(context, imageService);
                          },
                    child: Container(
                      width: 80,
                      height: 80,
                      decoration: BoxDecoration(
                        shape: BoxShape.circle,
                        color: AppColors.primary,
                        boxShadow: [
                          BoxShadow(
                            color: AppColors.primary.withValues(alpha: 0.3),
                            blurRadius: 16,
                            spreadRadius: 2,
                          ),
                        ],
                      ),
                      child: const Icon(
                        Icons.camera,
                        color: Colors.white,
                        size: 36,
                      ),
                    ),
                  ),

                  // Gallery button
                  _ToggleButton(
                    icon: Icons.image,
                    onPressed: () {
                      _pickFromGallery(context, imageService);
                    },
                  ),
                ],
              ),
              const SizedBox(height: AppConstants.spacing16),
              Text(
                'Tekan tombol besar untuk mengambil foto',
                style: Theme.of(context).textTheme.bodySmall?.copyWith(
                      color: Colors.white60,
                    ),
              ),
            ],
          ),
        ),
      ],
    );
  }

  /// Build image preview screen setelah capture/pick
  Widget _buildImagePreview(BuildContext context) {
    return Stack(
      children: [
        // Image preview
        Container(
          color: Colors.black,
          child: Center(
            child: Image.file(
              File(_selectedImage!.path),
              fit: BoxFit.cover,
            ),
          ),
        ),

        // Top action buttons (disabled during processing)
        Positioned(
          top: 16,
          left: 16,
          right: 16,
          child: Row(
            mainAxisAlignment: MainAxisAlignment.spaceBetween,
            children: [
              FloatingActionButton(
                mini: true,
                backgroundColor: Colors.white.withValues(alpha: 0.9),
                onPressed: _isProcessing ? null : () => _retakePhoto(),
                disabledElevation: 0,
                child: const Icon(
                  Icons.close,
                  color: AppColors.primary,
                ),
              ),
              FloatingActionButton(
                mini: true,
                backgroundColor: Colors.white.withValues(alpha: 0.9),
                onPressed: () {
                  // TODO: Zoom functionality
                },
                disabledElevation: 0,
                child: const Icon(
                  Icons.zoom_in,
                  color: AppColors.primary,
                ),
              ),
            ],
          ),
        ),

        // Processing overlay
        if (_isProcessing)
          Positioned.fill(
            child: Container(
              color: Colors.black.withValues(alpha: 0.54),
              child: Center(
                child: Column(
                  mainAxisAlignment: MainAxisAlignment.center,
                  children: [
                    const CircularProgressIndicator(
                      valueColor: AlwaysStoppedAnimation<Color>(
                        AppColors.primary,
                      ),
                    ),
                    const SizedBox(height: AppConstants.spacing24),
                    Text(
                      'Menganalisis Gambar',
                      style: Theme.of(context).textTheme.titleMedium?.copyWith(
                            color: Colors.white,
                            fontWeight: FontWeight.w600,
                          ),
                    ),
                    const SizedBox(height: AppConstants.spacing8),
                    Text(
                      'Harap tunggu... (±30-60 detik)',
                      style: Theme.of(context).textTheme.bodySmall?.copyWith(
                            color: Colors.white70,
                          ),
                    ),
                  ],
                ),
              ),
            ),
          ),

        // Bottom buttons
        Positioned(
          bottom: 32,
          left: 0,
          right: 0,
          child: Padding(
            padding: const EdgeInsets.symmetric(
              horizontal: AppConstants.spacing16,
            ),
            child: Column(
              children: [
                // Error message display (if any)
                if (_lastError != null && !_isProcessing)
                  Padding(
                    padding: const EdgeInsets.only(
                      bottom: AppConstants.spacing16,
                    ),
                    child: Container(
                      padding: const EdgeInsets.all(AppConstants.spacing12),
                      decoration: BoxDecoration(
                        color: AppColors.error.withValues(alpha: 0.1),
                        border: Border.all(color: AppColors.error),
                        borderRadius:
                            BorderRadius.circular(AppConstants.radiusMedium),
                      ),
                      child: Row(
                        children: [
                          const Icon(
                            Icons.warning_amber_rounded,
                            color: AppColors.error,
                            size: 20,
                          ),
                          const SizedBox(width: AppConstants.spacing8),
                          Expanded(
                            child: Text(
                              'Percobaan: $_retryCount',
                              style: Theme.of(context)
                                  .textTheme
                                  .bodySmall
                                  ?.copyWith(
                                    color: AppColors.error,
                                  ),
                            ),
                          ),
                        ],
                      ),
                    ),
                  ),
                // Action buttons
                Row(
                  children: [
                    Expanded(
                      child: CustomButton(
                        label: 'Ambil Ulang',
                        type: ButtonType.secondary,
                        onPressed: _isProcessing ? () {} : () => _retakePhoto(),
                      ),
                    ),
                    const SizedBox(width: AppConstants.spacing12),
                    Expanded(
                      child: CustomButton(
                        label: 'Analisis',
                        isLoading: _isProcessing,
                        onPressed: _isProcessing
                            ? () {}
                            : () {
                                _analyzeImage();
                              },
                      ),
                    ),
                  ],
                ),
              ],
            ),
          ),
        ),
      ],
    );
  }

  /// Show error snackbar
  void _showErrorSnackBar(BuildContext context, String message) {
    if (!mounted) return;
    ScaffoldMessenger.of(context).showSnackBar(
      SnackBar(
        content: Text(message),
        backgroundColor: AppColors.error,
        duration: const Duration(seconds: 3),
      ),
    );
  }

  /// Capture photo dari camera
  Future<void> _capturePhoto(
    BuildContext context,
    ImageService imageService,
  ) async {
    try {
      final image = await imageService.capturePhoto();
      if (image != null && mounted) {
        setState(() {
          _selectedImage = image;
        });
      }
    } catch (e) {
      if (mounted && context.mounted) {
        _showErrorSnackBar(context, 'Gagal mengambil foto: $e');
      }
    }
  }

  /// Pick image dari gallery
  Future<void> _pickFromGallery(
    BuildContext context,
    ImageService imageService,
  ) async {
    try {
      final image = await imageService.pickImage();
      if (image != null && mounted) {
        setState(() {
          _selectedImage = image;
        });
      }
    } catch (e) {
      if (mounted && context.mounted) {
        _showErrorSnackBar(context, 'Gagal memilih gambar: $e');
      }
    }
  }

  /// Analyze selected image
  /// Mengirim ke backend FastAPI untuk deteksi
  /// Supports retry on timeout/server errors
  Future<void> _analyzeImage() async {
    if (_selectedImage == null) return;

    if (!mounted) return;
    final context = this.context;

    setState(() {
      _isProcessing = true;
      _lastError = null;
    });

    try {
      final apiService = ref.read(apiDetectionServiceProvider);
      final imageFile = File(_selectedImage!.path);

      // Call API detection service
      final predictionResult = await apiService.detectFromFile(imageFile);

      // Save ke history menggunakan mock service
      ref.read(currentDetectionProvider.notifier).state = null;

      if (mounted && context.mounted) {
        // Reset retry count on success
        _retryCount = 0;

        // Navigate ke result screen dengan prediction result
        Navigator.of(context).push(
          MaterialPageRoute(
            builder: (context) =>
                ResultScreen(predictionResult: predictionResult),
          ),
        );
      }
    } catch (e) {
      if (mounted && context.mounted) {
        final errorMsg = e.toString();
        setState(() {
          _lastError = errorMsg;
          _retryCount++;
        });

        // Show error with retry options
        _showErrorDialog(context, errorMsg);
      }
    } finally {
      if (mounted) {
        setState(() => _isProcessing = false);
      }
    }
  }

  /// Show error dialog dengan retry button
  void _showErrorDialog(BuildContext context, String error) {
    if (!mounted || !context.mounted) return;
    final isRetryable = ApiDetectionService.isRetryable(Exception(error));
    final errorMsg = _formatErrorMessage(error);

    showDialog(
      context: context,
      barrierDismissible: false,
      builder: (context) => AlertDialog(
        title: const Text('Analisis Gagal'),
        content: Column(
          mainAxisSize: MainAxisSize.min,
          crossAxisAlignment: CrossAxisAlignment.start,
          children: [
            Text(errorMsg),
            if (_retryCount > 0)
              Padding(
                padding: const EdgeInsets.only(top: 8.0),
                child: Text(
                  'Percobaan: $_retryCount',
                  style: Theme.of(context).textTheme.bodySmall?.copyWith(
                        color: Colors.grey,
                      ),
                ),
              ),
          ],
        ),
        actions: [
          TextButton(
            onPressed: () => Navigator.pop(context),
            child: const Text('Batal'),
          ),
          if (isRetryable)
            ElevatedButton(
              onPressed: () {
                Navigator.pop(context);
                _analyzeImage(); // Retry
              },
              child: const Text('Coba Lagi'),
            ),
        ],
      ),
    );
  }

  /// Format error message untuk tampilan user-friendly
  String _formatErrorMessage(String error) {
    // Timeout errors (504)
    if (error.contains('melebihi batas waktu') ||
        error.contains('timeout') ||
        error.contains('Timeout')) {
      return 'Analisis melebihi batas waktu (timeout).\n\n'
          'Silakan coba lagi atau gunakan:\n'
          '• Jaringan yang lebih cepat\n'
          '• Gambar dengan resolusi lebih rendah\n'
          '• Pencahayaan yang lebih baik';
    }

    // Server errors (502)
    if (error.contains('Server inference sedang bermasalah') ||
        error.contains('Server error (502)')) {
      return 'Server inference sedang bermasalah.\n\n'
          'Silakan coba lagi nanti.';
    }

    // Network errors
    if (error.contains('Gagal terhubung') ||
        error.contains('Network error') ||
        error.contains('SocketException')) {
      return 'Tidak dapat terhubung ke server.\n\n'
          'Pastikan:\n'
          '• Server backend sedang berjalan (http://10.0.2.2:8000)\n'
          '• Koneksi internet stabil\n'
          '• IP/hostname benar';
    }

    // Validation errors (422, 400)
    if (error.contains('Format file tidak valid') ||
        error.contains('terlalu besar')) {
      return 'File tidak valid.\n\n'
          'Gunakan file gambar (JPG, PNG) dengan ukuran ≤5MB.';
    }

    return error.replaceFirst('Exception: ', '');
  }

  /// Retake photo
  void _retakePhoto() {
    setState(() {
      _selectedImage = null;
      _lastError = null;
      _retryCount = 0;
    });
  }
}

/// Toggle button untuk camera controls
class _ToggleButton extends StatelessWidget {
  final IconData icon;
  final VoidCallback? onPressed;

  const _ToggleButton({
    required this.icon,
    this.onPressed,
  });

  @override
  Widget build(BuildContext context) {
    return FloatingActionButton(
      mini: true,
      backgroundColor: Colors.white.withValues(alpha: 0.8),
      foregroundColor: AppColors.primary,
      onPressed: onPressed,
      child: Icon(icon),
    );
  }
}

/// Grid painter untuk camera overlay
class _GridPainter extends CustomPainter {
  @override
  void paint(Canvas canvas, Size size) {
    final paint = Paint()
      ..color = Colors.white.withValues(alpha: 0.2)
      ..strokeWidth = 1;

    const divisions = 3;
    final width = size.width;
    final height = size.height;

    // Vertical lines
    for (int i = 1; i < divisions; i++) {
      final x = width * i / divisions;
      canvas.drawLine(Offset(x, 0), Offset(x, height), paint);
    }

    // Horizontal lines
    for (int i = 1; i < divisions; i++) {
      final y = height * i / divisions;
      canvas.drawLine(Offset(0, y), Offset(width, y), paint);
    }

    // Circle in center
    final centerPaint = Paint()
      ..color = AppColors.primary.withValues(alpha: 0.2)
      ..style = PaintingStyle.stroke
      ..strokeWidth = 2;

    final centerX = width / 2;
    final centerY = height / 2;
    final radius = 100.0;

    canvas.drawCircle(Offset(centerX, centerY), radius, centerPaint);
  }

  @override
  bool shouldRepaint(_GridPainter oldDelegate) => false;
}
