import 'package:flutter/material.dart';
import 'package:flutter_riverpod/flutter_riverpod.dart';
import '../../../core/theme/app_colors.dart';
import '../../../core/constants/app_constants.dart';
import '../../../providers/app_providers.dart';
import '../../../widgets/shared_widgets.dart';

/// Settings Screen untuk pengaturan app dan info
class SettingsScreen extends ConsumerWidget {
  const SettingsScreen({super.key});

  @override
  Widget build(BuildContext context, WidgetRef ref) {
    final isDarkMode = ref.watch(themeModeProvider);
    final selectedLanguage = ref.watch(languageProvider);

    return Scaffold(
      body: SingleChildScrollView(
        child: Column(
          children: [
            // Theme section
            _SettingSection(
              title: 'Tampilan',
              children: [
                _SettingTile(
                  icon: Icons.brightness_4,
                  title: 'Mode Gelap',
                  trailing: Switch(
                    value: isDarkMode == AppThemeMode.dark,
                    onChanged: (value) {
                      ref.read(themeModeProvider.notifier).state =
                          value ? AppThemeMode.dark : AppThemeMode.light;
                    },
                  ),
                ),
              ],
            ),

            // Language section
            _SettingSection(
              title: 'Bahasa',
              children: [
                _SettingTile(
                  icon: Icons.language,
                  title: 'Bahasa Aplikasi',
                  subtitle: selectedLanguage == 'id' ? 'Indonesia' : 'English',
                  onTap: () {
                    _showLanguageDialog(context, ref, selectedLanguage);
                  },
                ),
              ],
            ),

            // Model & API section
            _SettingSection(
              title: 'Model & API',
              children: [
                _SettingTile(
                  icon: Icons.android,
                  title: 'Model Deteksi',
                  subtitle: 'YOLOv8 (Mock) - Coming Soon',
                  onTap: () {
                    ScaffoldMessenger.of(context).showSnackBar(
                      const SnackBar(
                        content: Text('Integrasi model akan tersedia segera'),
                      ),
                    );
                  },
                ),
                _SettingTile(
                  icon: Icons.cloud,
                  title: 'API Endpoint',
                  subtitle: 'https://api.example.com/v1',
                ),
              ],
            ),

            // Permissions section
            _SettingSection(
              title: 'Izin Akses',
              children: [
                _SettingTile(
                  icon: Icons.camera_alt,
                  title: 'Kamera',
                  subtitle: 'Diperlukan untuk mengambil foto',
                  onTap: () {
                    // TODO: Open app settings untuk permissions
                  },
                ),
                _SettingTile(
                  icon: Icons.image,
                  title: 'Galeri',
                  subtitle: 'Diperlukan untuk memilih foto',
                  onTap: () {
                    // TODO: Open app settings untuk permissions
                  },
                ),
              ],
            ),

            // Data section
            _SettingSection(
              title: 'Data',
              children: [
                _SettingTile(
                  icon: Icons.storage,
                  title: 'Hapus Semua Riwayat',
                  subtitle: 'Hapus semua hasil deteksi yang tersimpan',
                  trailing: const Icon(Icons.delete, color: AppColors.error),
                  onTap: () {
                    _showClearHistoryDialog(context, ref);
                  },
                ),
                _SettingTile(
                  icon: Icons.storage,
                  title: 'Hapus Cache',
                  subtitle: 'Bersihkan file cache aplikasi',
                  trailing: const Icon(Icons.delete, color: AppColors.error),
                  onTap: () {
                    ScaffoldMessenger.of(context).showSnackBar(
                      const SnackBar(
                        content: Text('Cache dibersihkan'),
                      ),
                    );
                  },
                ),
              ],
            ),

            // About section
            _SettingSection(
              title: 'Tentang',
              children: [
                _SettingTile(
                  icon: Icons.info,
                  title: 'Versi Aplikasi',
                  subtitle: '1.0.0',
                ),
                _SettingTile(
                  icon: Icons.article,
                  title: 'Kebijakan Privasi',
                  onTap: () {
                    _showPrivacyDialog(context);
                  },
                ),
                _SettingTile(
                  icon: Icons.description,
                  title: 'Syarat & Ketentuan',
                  onTap: () {
                    _showTermsDialog(context);
                  },
                ),
                _SettingTile(
                  icon: Icons.feedback,
                  title: 'Hubungi Kami',
                  subtitle: 'support@example.com',
                  onTap: () {
                    // TODO: Open email atau support page
                  },
                ),
              ],
            ),

            const SizedBox(height: AppConstants.spacing32),
          ],
        ),
      ),
    );
  }

  /// Show language selection dialog
  void _showLanguageDialog(
    BuildContext context,
    WidgetRef ref,
    String currentLanguage,
  ) {
    showDialog(
      context: context,
      builder: (context) => AlertDialog(
        title: const Text('Pilih Bahasa'),
        content: Column(
          mainAxisSize: MainAxisSize.min,
          children: [
            RadioListTile<String>(
              title: const Text('Indonesia'),
              value: 'id',
              groupValue: currentLanguage,
              onChanged: (value) {
                if (value != null) {
                  ref.read(languageProvider.notifier).state = value;
                  Navigator.pop(context);
                }
              },
            ),
            RadioListTile<String>(
              title: const Text('English'),
              value: 'en',
              groupValue: currentLanguage,
              onChanged: (value) {
                if (value != null) {
                  ref.read(languageProvider.notifier).state = value;
                  Navigator.pop(context);
                }
              },
            ),
          ],
        ),
        actions: [
          TextButton(
            onPressed: () => Navigator.pop(context),
            child: const Text('Batal'),
          ),
        ],
      ),
    );
  }

  /// Show clear history confirmation
  void _showClearHistoryDialog(BuildContext context, WidgetRef ref) {
    showDialog(
      context: context,
      builder: (context) => AlertDialog(
        title: const Text('Hapus Semua Riwayat?'),
        content: const Text(
          'Tindakan ini tidak dapat dibatalkan. Semua hasil deteksi akan dihapus.',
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
                  .clearHistory()
                  .then((_) {
                Navigator.pop(context);
                ScaffoldMessenger.of(context).showSnackBar(
                  const SnackBar(
                    content: Text('✓ Riwayat telah dihapus'),
                    backgroundColor: AppColors.success,
                  ),
                );
              });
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

  /// Show privacy policy dialog
  void _showPrivacyDialog(BuildContext context) {
    showDialog(
      context: context,
      builder: (context) => AlertDialog(
        title: const Text('Kebijakan Privasi'),
        content: const SingleChildScrollView(
          child: Column(
            crossAxisAlignment: CrossAxisAlignment.start,
            children: [
              Text(
                'Aplikasi Deteksi Kualitas Buah menghormati privasi pengguna.',
              ),
              SizedBox(height: 12),
              Text(
                'Data yang dikumpulkan:',
                style: TextStyle(fontWeight: FontWeight.w600),
              ),
              SizedBox(height: 8),
              Text('• Foto buah yang Anda upload'),
              Text('• Hasil deteksi dan riwayat'),
              Text('• Informasi perangkat dasar'),
              SizedBox(height: 12),
              Text(
                'Penggunaan data:',
                style: TextStyle(fontWeight: FontWeight.w600),
              ),
              SizedBox(height: 8),
              Text(
                '• Data hanya digunakan untuk meningkatkan akurasi model\n'
                '• Tidak ada data yang dibagikan ke pihak ketiga\n'
                '• Data dapat dihapus kapan saja',
              ),
            ],
          ),
        ),
        actions: [
          TextButton(
            onPressed: () => Navigator.pop(context),
            child: const Text('Tutup'),
          ),
        ],
      ),
    );
  }

  /// Show terms & conditions dialog
  void _showTermsDialog(BuildContext context) {
    showDialog(
      context: context,
      builder: (context) => AlertDialog(
        title: const Text('Syarat & Ketentuan'),
        content: const SingleChildScrollView(
          child: Column(
            crossAxisAlignment: CrossAxisAlignment.start,
            children: [
              Text(
                '1. Penggunaan Aplikasi',
                style: TextStyle(fontWeight: FontWeight.w600),
              ),
              SizedBox(height: 8),
              Text(
                'Aplikasi ini disediakan "sebagaimana adanya" untuk tujuan deteksi kualitas buah.',
              ),
              SizedBox(height: 12),
              Text(
                '2. Keterbatasan Tanggung Jawab',
                style: TextStyle(fontWeight: FontWeight.w600),
              ),
              SizedBox(height: 8),
              Text(
                'Hasil deteksi bersifat referensi dan harus diverifikasi secara manual.',
              ),
              SizedBox(height: 12),
              Text(
                '3. Lisensi',
                style: TextStyle(fontWeight: FontWeight.w600),
              ),
              SizedBox(height: 8),
              Text(
                'Aplikasi ini dilindungi oleh hak cipta. Penggunaan diizinkan untuk tujuan personal saja.',
              ),
            ],
          ),
        ),
        actions: [
          TextButton(
            onPressed: () => Navigator.pop(context),
            child: const Text('Tutup'),
          ),
        ],
      ),
    );
  }
}

/// Settings section widget
class _SettingSection extends StatelessWidget {
  final String title;
  final List<Widget> children;

  const _SettingSection({
    required this.title,
    required this.children,
  });

  @override
  Widget build(BuildContext context) {
    return Column(
      crossAxisAlignment: CrossAxisAlignment.start,
      children: [
        Padding(
          padding: const EdgeInsets.fromLTRB(
            AppConstants.spacing16,
            AppConstants.spacing24,
            AppConstants.spacing16,
            AppConstants.spacing12,
          ),
          child: Text(
            title,
            style: Theme.of(context).textTheme.titleMedium?.copyWith(
                  color: AppColors.primary,
                  fontWeight: FontWeight.w600,
                ),
          ),
        ),
        CustomCard(
          padding: EdgeInsets.zero,
          child: Column(
            children: children,
          ),
        ),
      ],
    );
  }
}

/// Settings tile widget
class _SettingTile extends StatelessWidget {
  final IconData icon;
  final String title;
  final String? subtitle;
  final Widget? trailing;
  final VoidCallback? onTap;

  const _SettingTile({
    required this.icon,
    required this.title,
    this.subtitle,
    this.trailing,
    this.onTap,
  });

  @override
  Widget build(BuildContext context) {
    return InkWell(
      onTap: onTap,
      child: Padding(
        padding: const EdgeInsets.symmetric(
          horizontal: AppConstants.spacing16,
          vertical: AppConstants.spacing12,
        ),
        child: Row(
          children: [
            Icon(
              icon,
              color: AppColors.primary,
              size: 24,
            ),
            const SizedBox(width: AppConstants.spacing16),
            Expanded(
              child: Column(
                crossAxisAlignment: CrossAxisAlignment.start,
                children: [
                  Text(
                    title,
                    style: Theme.of(context).textTheme.bodyLarge?.copyWith(
                          fontWeight: FontWeight.w500,
                        ),
                  ),
                  if (subtitle != null) ...[
                    const SizedBox(height: 4),
                    Text(
                      subtitle!,
                      style: Theme.of(context).textTheme.bodySmall?.copyWith(
                            color: AppColors.textTertiary,
                          ),
                    ),
                  ],
                ],
              ),
            ),
            if (trailing != null)
              trailing!
            else if (onTap != null)
              const Icon(
                Icons.arrow_forward_ios,
                size: 16,
                color: AppColors.textTertiary,
              ),
          ],
        ),
      ),
    );
  }
}
