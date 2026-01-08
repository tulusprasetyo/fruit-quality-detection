import 'package:flutter/material.dart';
import 'package:flutter_riverpod/flutter_riverpod.dart';
import '../../../core/theme/app_colors.dart';
import '../../../core/constants/app_constants.dart';
import '../../../models/detection_result.dart';
import '../../../providers/app_providers.dart';
import '../../../widgets/shared_widgets.dart';

/// History Screen menampilkan daftar hasil deteksi sebelumnya
class HistoryScreen extends ConsumerStatefulWidget {
  const HistoryScreen({super.key});

  @override
  ConsumerState<HistoryScreen> createState() => _HistoryScreenState();
}

class _HistoryScreenState extends ConsumerState<HistoryScreen> {
  String _filterStatus = 'All';
  String _searchQuery = '';

  @override
  Widget build(BuildContext context) {
    final historyAsync = ref.watch(historyNotifierProvider);

    return Scaffold(
      body: Column(
        children: [
          // Filter dan search section
          _buildFilterSection(context),

          // History list
          Expanded(
            child: historyAsync.when(
              loading: () =>
                  const LoadingIndicator(message: 'Memuat riwayat...'),
              error: (error, stackTrace) => EmptyStateWidget(
                title: 'Terjadi Kesalahan',
                subtitle: error.toString(),
                icon: Icons.error_outline,
                actionText: 'Coba Lagi',
                onActionPressed: () {
                  // ignore: unused_result
                  ref.refresh(historyNotifierProvider);
                },
              ),
              data: (detections) => detections.isEmpty
                  ? EmptyStateWidget(
                      title: 'Belum Ada Riwayat',
                      subtitle: 'Mulai deteksi buah untuk melihat riwayat',
                      icon: Icons.history,
                      actionText: 'Mulai Deteksi',
                      onActionPressed: () {
                        ref.read(selectedTabProvider.notifier).state = 1;
                      },
                    )
                  : _buildHistoryList(context, detections),
            ),
          ),
        ],
      ),
    );
  }

  /// Build filter section dengan search dan filter dropdown
  Widget _buildFilterSection(BuildContext context) {
    return Container(
      color: AppColors.surface,
      padding: const EdgeInsets.all(AppConstants.spacing16),
      child: Column(
        children: [
          // Search bar
          TextField(
            decoration: InputDecoration(
              hintText: 'Cari jenis buah...',
              prefixIcon: const Icon(Icons.search),
              border: OutlineInputBorder(
                borderRadius: BorderRadius.circular(AppConstants.radiusMedium),
              ),
            ),
            onChanged: (value) {
              setState(() => _searchQuery = value);
            },
          ),
          const SizedBox(height: AppConstants.spacing12),

          // Filter chips
          SingleChildScrollView(
            scrollDirection: Axis.horizontal,
            child: Row(
              children: [
                _FilterChip(
                  label: 'Semua',
                  isSelected: _filterStatus == 'All',
                  onSelected: () {
                    setState(() => _filterStatus = 'All');
                  },
                ),
                const SizedBox(width: AppConstants.spacing8),
                _FilterChip(
                  label: 'Segar',
                  isSelected: _filterStatus == 'Fresh',
                  onSelected: () {
                    setState(() => _filterStatus = 'Fresh');
                  },
                ),
                const SizedBox(width: AppConstants.spacing8),
                _FilterChip(
                  label: 'Matang',
                  isSelected: _filterStatus == 'Ripe',
                  onSelected: () {
                    setState(() => _filterStatus = 'Ripe');
                  },
                ),
                const SizedBox(width: AppConstants.spacing8),
                _FilterChip(
                  label: 'Terlalu Matang',
                  isSelected: _filterStatus == 'Overripe',
                  onSelected: () {
                    setState(() => _filterStatus = 'Overripe');
                  },
                ),
                const SizedBox(width: AppConstants.spacing8),
                _FilterChip(
                  label: 'Rusak',
                  isSelected: _filterStatus == 'Defective',
                  onSelected: () {
                    setState(() => _filterStatus = 'Defective');
                  },
                ),
              ],
            ),
          ),
        ],
      ),
    );
  }

  /// Build history list
  Widget _buildHistoryList(
    BuildContext context,
    List<DetectionResult> detections,
  ) {
    // Filter berdasarkan status dan search query
    final filtered = detections.where((d) {
      final statusMatch = _filterStatus == 'All' || d.status == _filterStatus;
      final searchMatch = d.fruitName.toLowerCase().contains(
            _searchQuery.toLowerCase(),
          );
      return statusMatch && searchMatch;
    }).toList();

    if (filtered.isEmpty) {
      return EmptyStateWidget(
        title: 'Tidak Ada Hasil',
        subtitle: 'Coba ubah filter atau cari dengan istilah yang berbeda',
        icon: Icons.search_off,
      );
    }

    return ListView.builder(
      padding: const EdgeInsets.all(AppConstants.spacing16),
      itemCount: filtered.length,
      itemBuilder: (context, index) {
        final detection = filtered[index];
        return Padding(
          padding: const EdgeInsets.only(bottom: AppConstants.spacing12),
          child: _HistoryItem(
            detection: detection,
            onTap: () {
              // Navigate to result detail atau bottom sheet
              _showDetailBottomSheet(context, detection);
            },
            onDelete: () {
              _showDeleteConfirmation(context, detection);
            },
          ),
        );
      },
    );
  }

  /// Show detail bottom sheet untuk history item
  void _showDetailBottomSheet(BuildContext context, DetectionResult detection) {
    showModalBottomSheet(
      context: context,
      shape: const RoundedRectangleBorder(
        borderRadius: BorderRadius.vertical(
          top: Radius.circular(AppConstants.radiusLarge),
        ),
      ),
      builder: (context) => _HistoryDetailBottomSheet(detection: detection),
    );
  }

  /// Show delete confirmation dialog
  void _showDeleteConfirmation(
    BuildContext context,
    DetectionResult detection,
  ) {
    showDialog(
      context: context,
      builder: (context) => AlertDialog(
        title: const Text('Hapus Hasil'),
        content: Text(
          'Apakah Anda yakin ingin menghapus hasil deteksi ${detection.fruitName}?',
        ),
        actions: [
          TextButton(
            onPressed: () => Navigator.pop(context),
            child: const Text('Batal'),
          ),
          TextButton(
            onPressed: () {
              ref
                  .read(historyNotifierProvider.notifier)
                  .deleteDetection(detection.id);
              Navigator.pop(context);
              ScaffoldMessenger.of(context).showSnackBar(
                const SnackBar(
                  content: Text('✓ Hasil dihapus'),
                  backgroundColor: AppColors.success,
                ),
              );
            },
            child: const Text(
              'Hapus',
              style: TextStyle(color: AppColors.error),
            ),
          ),
        ],
      ),
    );
  }
}

/// History Item widget
class _HistoryItem extends StatelessWidget {
  final DetectionResult detection;
  final VoidCallback onTap;
  final VoidCallback onDelete;

  const _HistoryItem({
    required this.detection,
    required this.onTap,
    required this.onDelete,
  });

  @override
  Widget build(BuildContext context) {
    return CustomCard(
      onTap: onTap,
      child: Row(
        children: [
          // Thumbnail / icon
          Container(
            width: 80,
            height: 80,
            decoration: BoxDecoration(
              color: AppColors.surface,
              borderRadius: BorderRadius.circular(AppConstants.radiusMedium),
            ),
            child: Icon(
              Icons.image_not_supported,
              color: AppColors.textTertiary,
              size: 32,
            ),
          ),
          const SizedBox(width: AppConstants.spacing12),

          // Info
          Expanded(
            child: Column(
              crossAxisAlignment: CrossAxisAlignment.start,
              children: [
                Text(
                  detection.fruitName,
                  style: Theme.of(context).textTheme.titleMedium?.copyWith(
                        fontWeight: FontWeight.w600,
                      ),
                ),
                const SizedBox(height: AppConstants.spacing4),
                StatusBadge(status: detection.status),
                const SizedBox(height: AppConstants.spacing8),
                Row(
                  children: [
                    Icon(
                      Icons.schedule,
                      size: 14,
                      color: AppColors.textTertiary,
                    ),
                    const SizedBox(width: 4),
                    Text(
                      detection.formattedDate,
                      style: Theme.of(context).textTheme.bodySmall,
                    ),
                    const Spacer(),
                    Text(
                      detection.confidencePercentage,
                      style: Theme.of(context).textTheme.bodySmall?.copyWith(
                            fontWeight: FontWeight.w600,
                            color: AppColors.primary,
                          ),
                    ),
                  ],
                ),
              ],
            ),
          ),

          // Delete button
          PopupMenuButton(
            itemBuilder: (context) => [
              PopupMenuItem(onTap: onDelete, child: const Text('Hapus')),
            ],
            icon: const Icon(Icons.more_vert),
          ),
        ],
      ),
    );
  }
}

/// Filter chip widget
class _FilterChip extends StatelessWidget {
  final String label;
  final bool isSelected;
  final VoidCallback onSelected;

  const _FilterChip({
    required this.label,
    required this.isSelected,
    required this.onSelected,
  });

  @override
  Widget build(BuildContext context) {
    return FilterChip(
      label: Text(label),
      selected: isSelected,
      onSelected: (_) => onSelected(),
      selectedColor: AppColors.primary,
      labelStyle: TextStyle(
        color: isSelected ? Colors.white : AppColors.textSecondary,
        fontWeight: FontWeight.w500,
      ),
      backgroundColor: AppColors.surface,
      side: isSelected
          ? BorderSide.none
          : BorderSide(color: AppColors.textTertiary.withValues(alpha: 0.3)),
    );
  }
}

/// History detail bottom sheet
class _HistoryDetailBottomSheet extends StatelessWidget {
  final DetectionResult detection;

  const _HistoryDetailBottomSheet({required this.detection});

  @override
  Widget build(BuildContext context) {
    return Padding(
      padding: const EdgeInsets.all(AppConstants.spacing24),
      child: Column(
        crossAxisAlignment: CrossAxisAlignment.start,
        mainAxisSize: MainAxisSize.min,
        children: [
          // Header
          Center(
            child: Container(
              width: 40,
              height: 4,
              decoration: BoxDecoration(
                color: AppColors.textTertiary,
                borderRadius: BorderRadius.circular(2),
              ),
            ),
          ),
          const SizedBox(height: AppConstants.spacing24),

          // Fruit name
          Text(
            detection.fruitName,
            style: Theme.of(
              context,
            ).textTheme.headlineSmall?.copyWith(fontWeight: FontWeight.w700),
          ),
          const SizedBox(height: AppConstants.spacing8),

          // Status
          StatusBadge(status: detection.status),
          const SizedBox(height: AppConstants.spacing24),

          // Details
          ConfidenceIndicator(
            confidence: detection.confidence,
            label: 'Tingkat Akurasi',
          ),
          const SizedBox(height: AppConstants.spacing24),

          // Recommendation
          if (detection.recommendation != null) ...[
            Text(
              'Rekomendasi',
              style: Theme.of(
                context,
              ).textTheme.titleMedium?.copyWith(fontWeight: FontWeight.w600),
            ),
            const SizedBox(height: AppConstants.spacing8),
            Text(
              detection.recommendation!,
              style: Theme.of(context).textTheme.bodyMedium,
            ),
            const SizedBox(height: AppConstants.spacing24),
          ],

          // Timestamp
          Text(
            'Waktu: ${detection.formattedDate}',
            style: Theme.of(
              context,
            ).textTheme.bodySmall?.copyWith(color: AppColors.textTertiary),
          ),

          const SizedBox(height: AppConstants.spacing24),

          // Close button
          SizedBox(
            width: double.infinity,
            child: ElevatedButton(
              onPressed: () => Navigator.pop(context),
              child: const Text('Tutup'),
            ),
          ),
        ],
      ),
    );
  }
}
