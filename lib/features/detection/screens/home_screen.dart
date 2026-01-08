import 'package:flutter/material.dart';
import 'package:flutter_riverpod/flutter_riverpod.dart';
import 'package:animations/animations.dart';

import '../../../core/theme/app_colors.dart';
import '../../../core/constants/app_constants.dart';
import '../../../models/detection_result.dart';
import '../../../providers/app_providers.dart';
import '../../../widgets/shared_widgets.dart';
import 'camera_screen.dart';
import 'history_screen.dart';
import 'settings_screen.dart';

/// Home Screen dengan Dashboard dan Bottom Navigation
class HomeScreen extends ConsumerWidget {
  const HomeScreen({super.key});

  @override
  Widget build(BuildContext context, WidgetRef ref) {
    final selectedTab = ref.watch(selectedTabProvider);

    return Scaffold(
      appBar: _buildAppBar(selectedTab),
      body: PageTransitionSwitcher(
        duration: const Duration(milliseconds: 400),
        transitionBuilder: (
          Widget child,
          Animation<double> animation,
          Animation<double> secondaryAnimation,
        ) {
          return FadeThroughTransition(
            animation: animation,
            secondaryAnimation: secondaryAnimation,
            child: child,
          );
        },
        child: _buildScreen(selectedTab, context, ref),
      ),
      bottomNavigationBar: _buildBottomNavigation(context, ref, selectedTab),
    );
  }

  /// Build AppBar berdasarkan tab yang dipilih
  PreferredSizeWidget _buildAppBar(int selectedTab) {
    late String title;
    late Color bgColor;

    switch (selectedTab) {
      case 0:
        title = 'Dashboard';
        bgColor = AppColors.primary;
        break;
      case 1:
        title = 'Deteksi Buah';
        bgColor = AppColors.primary;
        break;
      case 2:
        title = 'Riwayat';
        bgColor = AppColors.primary;
        break;
      case 3:
        title = 'Pengaturan';
        bgColor = AppColors.primary;
        break;
    }

    return PreferredSize(
      preferredSize: const Size.fromHeight(56),
      child: AppBar(
        title: Text(title),
        centerTitle: true,
        backgroundColor: bgColor,
        foregroundColor: Colors.white,
        elevation: 0,
      ),
    );
  }

  /// Build screen berdasarkan tab
  Widget _buildScreen(int selectedTab, BuildContext context, WidgetRef ref) {
    switch (selectedTab) {
      case 0:
        return const _DashboardTab();
      case 1:
        return const CameraScreen();
      case 2:
        return const HistoryScreen();
      case 3:
        return const SettingsScreen();
      default:
        return const _DashboardTab();
    }
  }

  /// Build Bottom Navigation Bar
  Widget _buildBottomNavigation(
    BuildContext context,
    WidgetRef ref,
    int selectedTab,
  ) {
    return Container(
      decoration: BoxDecoration(
        boxShadow: [
          BoxShadow(
            color: Colors.black.withOpacity(0.1),
            blurRadius: 8,
            offset: const Offset(0, -2),
          ),
        ],
      ),
      child: BottomNavigationBar(
        currentIndex: selectedTab,
        onTap: (index) {
          ref.read(selectedTabProvider.notifier).state = index;
        },
        items: const [
          BottomNavigationBarItem(
            icon: Icon(Icons.home),
            label: 'Home',
          ),
          BottomNavigationBarItem(
            icon: Icon(Icons.camera_alt),
            label: 'Deteksi',
          ),
          BottomNavigationBarItem(
            icon: Icon(Icons.history),
            label: 'Riwayat',
          ),
          BottomNavigationBarItem(
            icon: Icon(Icons.settings),
            label: 'Pengaturan',
          ),
        ],
      ),
    );
  }
}

/// Dashboard Tab - Main home screen
class _DashboardTab extends ConsumerWidget {
  const _DashboardTab();

  @override
  Widget build(BuildContext context, WidgetRef ref) {
    final historyAsync = ref.watch(historyNotifierProvider);
    final currentDetection = ref.watch(currentDetectionProvider);

    return SingleChildScrollView(
      padding: const EdgeInsets.all(AppConstants.spacing16),
      child: Column(
        crossAxisAlignment: CrossAxisAlignment.start,
        children: [
          // Welcome section
          _WelcomeCard(),
          const SizedBox(height: AppConstants.spacing24),

          // Quick stats
          _buildQuickStats(context, historyAsync),
          const SizedBox(height: AppConstants.spacing24),

          // Last detection result (if any)
          if (currentDetection != null) ...[
            Text(
              'Hasil Terakhir',
              style: Theme.of(context).textTheme.headlineSmall,
            ),
            const SizedBox(height: AppConstants.spacing12),
            _LastResultCard(detection: currentDetection),
            const SizedBox(height: AppConstants.spacing24),
          ],

          // CTA Button
          Center(
            child: CustomButton(
              label: 'Mulai Deteksi Sekarang',
              icon: Icons.camera_alt,
              width: double.infinity,
              height: 56,
              onPressed: () {
                ref.read(selectedTabProvider.notifier).state = 1;
              },
            ),
          ),
        ],
      ),
    );
  }

  /// Build quick stats section
  Widget _buildQuickStats(
    BuildContext context,
    AsyncValue<List<DetectionResult>> historyAsync,
  ) {
    return Column(
      crossAxisAlignment: CrossAxisAlignment.start,
      children: [
        Text(
          'Statistik Pemeriksaan',
          style: Theme.of(context).textTheme.headlineSmall,
        ),
        const SizedBox(height: AppConstants.spacing12),
        Row(
          children: [
            Expanded(
              child: _StatCard(
                label: 'Total Pemeriksaan',
                value: historyAsync.maybeWhen(
                  data: (data) => data.length.toString(),
                  orElse: () => '0',
                ),
                icon: Icons.check_circle,
              ),
            ),
            const SizedBox(width: AppConstants.spacing12),
            Expanded(
              child: _StatCard(
                label: 'Akurasi Rata-rata',
                value: _calculateAvgAccuracy(historyAsync),
                icon: Icons.trending_up,
              ),
            ),
          ],
        ),
      ],
    );
  }

  String _calculateAvgAccuracy(AsyncValue<List<DetectionResult>> historyAsync) {
    return historyAsync.maybeWhen(
      data: (data) {
        if (data.isEmpty) return '0%';
        final avg = data.fold<double>(0, (sum, item) => sum + item.confidence) /
            data.length;
        return '${(avg * 100).toStringAsFixed(0)}%';
      },
      orElse: () => '0%',
    );
  }
}

/// Welcome Card
class _WelcomeCard extends StatelessWidget {
  @override
  Widget build(BuildContext context) {
    return CustomCard(
      backgroundColor: AppColors.primary,
      padding: const EdgeInsets.all(AppConstants.spacing24),
      child: Column(
        crossAxisAlignment: CrossAxisAlignment.start,
        children: [
          Text(
            'Selamat Datang 👋',
            style: Theme.of(context).textTheme.headlineSmall?.copyWith(
                  color: Colors.white,
                  fontWeight: FontWeight.w700,
                ),
          ),
          const SizedBox(height: AppConstants.spacing8),
          Text(
            'Deteksi kualitas buah dengan cepat menggunakan teknologi AI',
            style: Theme.of(context).textTheme.bodyMedium?.copyWith(
                  color: Colors.white70,
                ),
          ),
        ],
      ),
    );
  }
}

/// Stat Card
class _StatCard extends StatelessWidget {
  final String label;
  final String value;
  final IconData icon;

  const _StatCard({
    required this.label,
    required this.value,
    required this.icon,
  });

  @override
  Widget build(BuildContext context) {
    return CustomCard(
      padding: const EdgeInsets.all(AppConstants.spacing16),
      child: Column(
        crossAxisAlignment: CrossAxisAlignment.start,
        children: [
          Icon(
            icon,
            color: AppColors.primary,
            size: 28,
          ),
          const SizedBox(height: AppConstants.spacing12),
          Text(
            value,
            style: Theme.of(context).textTheme.headlineMedium?.copyWith(
                  color: AppColors.primary,
                  fontWeight: FontWeight.w700,
                ),
          ),
          const SizedBox(height: AppConstants.spacing4),
          Text(
            label,
            style: Theme.of(context).textTheme.bodySmall,
          ),
        ],
      ),
    );
  }
}

/// Last Result Card
class _LastResultCard extends StatelessWidget {
  final DetectionResult detection;

  const _LastResultCard({required this.detection});

  @override
  Widget build(BuildContext context) {
    return CustomCard(
      onTap: () {
        // Navigate to result detail
      },
      child: Row(
        children: [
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
            ),
          ),
          const SizedBox(width: AppConstants.spacing16),
          Expanded(
            child: Column(
              crossAxisAlignment: CrossAxisAlignment.start,
              children: [
                Text(
                  detection.fruitName,
                  style: Theme.of(context).textTheme.titleLarge,
                ),
                const SizedBox(height: AppConstants.spacing4),
                StatusBadge(status: detection.status),
                const SizedBox(height: AppConstants.spacing8),
                Text(
                  detection.formattedDate,
                  style: Theme.of(context).textTheme.bodySmall,
                ),
              ],
            ),
          ),
          Icon(
            Icons.arrow_forward_ios,
            color: AppColors.textTertiary,
            size: 16,
          ),
        ],
      ),
    );
  }
}
