import 'package:flutter/material.dart';
import 'package:flutter_riverpod/flutter_riverpod.dart';

import '../../../core/theme/app_colors.dart';
import '../../../core/constants/app_constants.dart';
import '../../../models/detection_result.dart';
import '../../../models/prediction_result.dart';
import '../../../providers/app_providers.dart';
import '../../../widgets/shared_widgets.dart';

/// Result Screen menampilkan hasil deteksi dengan detail lengkap
/// Support kedua DetectionResult (local) dan PredictionResult (dari API)
class ResultScreen extends ConsumerStatefulWidget {
  final DetectionResult? detection; // Local mock result
  final PredictionResult? predictionResult; // API result

  const ResultScreen({
    super.key,
    this.detection,
    this.predictionResult,
  });

  @override
  ConsumerState<ResultScreen> createState() => _ResultScreenState();
}

class _ResultScreenState extends ConsumerState<ResultScreen>
    with SingleTickerProviderStateMixin {
  late AnimationController _animationController;
  late Animation<double> _scaleAnimation;

  @override
  void initState() {
    super.initState();

    _animationController = AnimationController(
      duration: const Duration(milliseconds: 600),
      vsync: this,
    );

    _scaleAnimation = Tween<double>(begin: 0.8, end: 1).animate(
      CurvedAnimation(parent: _animationController, curve: Curves.easeOut),
    );

    _animationController.forward();

    // Jika menggunakan local detection result, simpan ke history
    if (widget.detection != null) {
      Future.microtask(
        () =>
            ref.read(detectionServiceProvider).saveDetection(widget.detection!),
      );
    }
  }

  @override
  void dispose() {
    _animationController.dispose();
    super.dispose();
  }

  @override
  Widget build(BuildContext context) {
    // Determine which result to display
    final isApiResult = widget.predictionResult != null;
    final fruitName = isApiResult
        ? widget.predictionResult!.fruit
        : widget.detection!.fruitName;
    final quality = isApiResult
        ? widget.predictionResult!.quality
        : widget.detection!.status;
    final confidence = isApiResult
        ? widget.predictionResult!.confidence / 100.0
        : widget.detection!.confidence;
    final recommendation = isApiResult
        ? widget.predictionResult!.recommendation
        : widget.detection!.statusRecommendation;

    return Scaffold(
      appBar: AppBar(
        title: const Text('Hasil Deteksi'),
        centerTitle: true,
        backgroundColor: AppColors.primary,
        foregroundColor: Colors.white,
        elevation: 0,
      ),
      body: SingleChildScrollView(
        padding: const EdgeInsets.all(AppConstants.spacing16),
        child: Column(
          crossAxisAlignment: CrossAxisAlignment.start,
          children: [
            // Main result card dengan animasi
            _buildMainResultCard(context, fruitName, quality, confidence),
            const SizedBox(height: AppConstants.spacing32),

            // Recommendation section
            _buildRecommendationCard(context, quality, recommendation),
            const SizedBox(height: AppConstants.spacing24),

            // Details section
            _buildDetailsCard(context, fruitName, quality, confidence),
            const SizedBox(height: AppConstants.spacing24),

            // Action buttons
            _buildActionButtons(context),
            const SizedBox(height: AppConstants.spacing32),
          ],
        ),
      ),
    );
  }

  /// Build main result card dengan animasi scale
  Widget _buildMainResultCard(
    BuildContext context,
    String fruitName,
    String quality,
    double confidence,
  ) {
    return ScaleTransition(
      scale: _scaleAnimation,
      child: Center(
        child: CustomCard(
          padding: const EdgeInsets.all(AppConstants.spacing24),
          elevation: 4,
          child: Column(
            children: [
              // Fruit icon / emoji
              Container(
                width: 100,
                height: 100,
                decoration: BoxDecoration(
                  shape: BoxShape.circle,
                  color: _getStatusBackgroundColor(quality).withOpacity(0.1),
                ),
                child: Icon(
                  _getStatusIcon(quality),
                  size: 56,
                  color: _getStatusColor(quality),
                ),
              ),
              const SizedBox(height: AppConstants.spacing24),

              // Fruit name
              Text(
                fruitName,
                style: Theme.of(context).textTheme.displaySmall?.copyWith(
                      color: AppColors.primary,
                      fontWeight: FontWeight.w700,
                    ),
                textAlign: TextAlign.center,
              ),
              const SizedBox(height: AppConstants.spacing12),

              // Status badge
              StatusBadge(status: quality),
              const SizedBox(height: AppConstants.spacing24),

              // Confidence indicator
              ConfidenceIndicator(
                confidence: confidence,
                label: 'Tingkat Akurasi',
              ),
            ],
          ),
        ),
      ),
    );
  }

  /// Build recommendation card
  Widget _buildRecommendationCard(
    BuildContext context,
    String quality,
    String recommendation,
  ) {
    return CustomCard(
      backgroundColor: _getStatusBackgroundColor(quality).withOpacity(0.1),
      padding: const EdgeInsets.all(AppConstants.spacing16),
      child: Column(
        crossAxisAlignment: CrossAxisAlignment.start,
        children: [
          Row(
            children: [
              Icon(Icons.lightbulb, color: _getStatusColor(quality), size: 24),
              const SizedBox(width: AppConstants.spacing12),
              Text(
                'Rekomendasi',
                style: Theme.of(context).textTheme.titleMedium?.copyWith(
                      color: _getStatusColor(quality),
                      fontWeight: FontWeight.w600,
                    ),
              ),
            ],
          ),
          const SizedBox(height: AppConstants.spacing12),
          Text(
            recommendation,
            style: Theme.of(context).textTheme.bodyMedium?.copyWith(
                  color: AppColors.textSecondary,
                  height: 1.6,
                ),
          ),
        ],
      ),
    );
  }

  /// Build details card
  Widget _buildDetailsCard(
    BuildContext context,
    String fruitName,
    String quality,
    double confidence,
  ) {
    return CustomCard(
      child: Column(
        crossAxisAlignment: CrossAxisAlignment.start,
        children: [
          Text(
            'Detail Analisis',
            style: Theme.of(
              context,
            ).textTheme.titleMedium?.copyWith(fontWeight: FontWeight.w600),
          ),
          const SizedBox(height: AppConstants.spacing16),

          // Detail rows
          _DetailRow(label: 'Jenis Buah', value: fruitName),
          const SizedBox(height: AppConstants.spacing12),

          _DetailRow(label: 'Status Kualitas', value: quality),
          const SizedBox(height: AppConstants.spacing12),

          _DetailRow(
            label: 'Akurasi',
            value: '${(confidence * 100).toStringAsFixed(1)}%',
          ),
          const SizedBox(height: AppConstants.spacing12),

          _DetailRow(
            label: 'Waktu Analisis',
            value: DateTime.now().toString().substring(0, 19),
          ),
        ],
      ),
    );
  }

  /// Build action buttons
  Widget _buildActionButtons(BuildContext context) {
    return Column(
      children: [
        // Save button
        CustomButton(
          label: 'Simpan ke Riwayat',
          icon: Icons.bookmark,
          width: double.infinity,
          onPressed: () {
            ScaffoldMessenger.of(context).showSnackBar(
              const SnackBar(
                content: Text('✓ Hasil disimpan ke riwayat'),
                backgroundColor: AppColors.success,
              ),
            );
          },
        ),
        const SizedBox(height: AppConstants.spacing12),

        // Share button
        CustomButton(
          label: 'Bagikan Hasil',
          icon: Icons.share,
          type: ButtonType.secondary,
          width: double.infinity,
          onPressed: () {
            // TODO: Implement share functionality
            ScaffoldMessenger.of(context).showSnackBar(
              const SnackBar(
                content: Text('Share functionality - coming soon'),
              ),
            );
          },
        ),
        const SizedBox(height: AppConstants.spacing12),

        // Re-check button
        CustomButton(
          label: 'Analisis Lagi',
          icon: Icons.refresh,
          type: ButtonType.text,
          width: double.infinity,
          onPressed: () {
            Navigator.pop(context);
          },
        ),
      ],
    );
  }

  /// Helper untuk mendapatkan status color
  Color _getStatusColor(String status) {
    switch (status) {
      case 'Fresh':
        return AppColors.fresh;
      case 'Ripe':
        return AppColors.ripe;
      case 'Overripe':
        return AppColors.overripe;
      case 'Defective':
        return AppColors.defective;
      default:
        return AppColors.primary;
    }
  }

  /// Helper untuk mendapatkan background color
  Color _getStatusBackgroundColor(String status) {
    switch (status) {
      case 'Fresh':
        return AppColors.fresh;
      case 'Ripe':
        return AppColors.ripe;
      case 'Overripe':
        return AppColors.overripe;
      case 'Defective':
        return AppColors.defective;
      default:
        return AppColors.primary;
    }
  }

  /// Helper untuk mendapatkan status icon
  IconData _getStatusIcon(String status) {
    switch (status) {
      case 'Fresh':
        return Icons.thumb_up;
      case 'Ripe':
        return Icons.star;
      case 'Overripe':
        return Icons.warning;
      case 'Defective':
        return Icons.close;
      default:
        return Icons.help;
    }
  }
}

/// Detail Row widget
class _DetailRow extends StatelessWidget {
  final String label;
  final String value;

  const _DetailRow({required this.label, required this.value});

  @override
  Widget build(BuildContext context) {
    return Row(
      mainAxisAlignment: MainAxisAlignment.spaceBetween,
      children: [
        Text(
          label,
          style: Theme.of(
            context,
          ).textTheme.bodyMedium?.copyWith(color: AppColors.textSecondary),
        ),
        Text(
          value,
          style: Theme.of(context).textTheme.bodyMedium?.copyWith(
                fontWeight: FontWeight.w600,
                color: AppColors.textPrimary,
              ),
        ),
      ],
    );
  }
}
