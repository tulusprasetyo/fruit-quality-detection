// App-wide constants
class AppConstants {
  AppConstants._(); // Prevent instantiation

  // Spacing
  static const double spacing4 = 4.0;
  static const double spacing8 = 8.0;
  static const double spacing12 = 12.0;
  static const double spacing16 = 16.0;
  static const double spacing24 = 24.0;
  static const double spacing32 = 32.0;

  // Border Radius
  static const double radiusSmall = 8.0;
  static const double radiusMedium = 12.0;
  static const double radiusLarge = 16.0;
  static const double radiusXL = 28.0;

  // Icon Sizes
  static const double iconSmall = 16.0;
  static const double iconMedium = 24.0;
  static const double iconLarge = 32.0;
  static const double iconXL = 48.0;

  // Button Sizes
  static const double buttonHeightSmall = 40.0;
  static const double buttonHeightMedium = 48.0;
  static const double buttonHeightLarge = 56.0;

  // Animation Durations
  static const Duration durationShort = Duration(milliseconds: 200);
  static const Duration durationMedium = Duration(milliseconds: 400);
  static const Duration durationLong = Duration(milliseconds: 600);

  // Strings
  static const String appTitle = 'Fruit Quality Detection';
  static const String appTagline =
      'Deteksi kualitas buah dengan mudah dan cepat';

  // Fruit Types
  static const List<String> fruitTypes = [
    'Apel',
    'Pisang',
    'Jeruk',
    'Mangga',
    'Strawberry',
    'Tomat',
    'Anggur',
    'Buah Lainnya',
  ];

  // Detection Status
  static const String statusFresh = 'Segar';
  static const String statusRipe = 'Matang';
  static const String statusOverripe = 'Terlalu Matang';
  static const String statusDefective = 'Rusak';

  // API Configuration
  // Local: http://127.0.0.1:8000
  // Android Emulator: http://10.0.2.2:8000
  static const String apiBaseUrl = 'http://10.0.2.2:8000';
  static const String apiDetectEndpoint = '/api/detect';

  // Image Optimization
  static const int imageQuality = 70;           // 70% quality (reduces size ~50%)
  static const int imageMaxWidth = 1024;        // Max width in pixels
  static const int imageMaxHeight = 1024;       // Max height in pixels

  // Request Timeouts (Extended for Roboflow inference)
  static const Duration requestTimeout = Duration(seconds: 90);  // 90s for inference
}
