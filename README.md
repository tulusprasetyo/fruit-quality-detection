# 🍎 Fruit Quality Detection Mobile App

Aplikasi mobile Flutter untuk deteksi kualitas buah menggunakan teknologi AI/ML. Aplikasi ini fokus pada user interface yang intuitif, responsif, dan menyenangkan untuk digunakan.

## 🎯 Fitur Utama

- ✅ **Splash Screen** dengan animasi fade-in & slide-up
- ✅ **Dashboard** dengan statistik pemeriksaan real-time
- ✅ **Camera Integration** untuk capture foto buah
- ✅ **Gallery Picker** untuk memilih foto dari galeri
- ✅ **Detection Result Screen** dengan confidence visualization
- ✅ **History Management** dengan filter dan search
- ✅ **Settings & Preferences** (tema, bahasa, data management)
- ✅ **State Management** menggunakan Riverpod
- ✅ **Responsive Design** untuk berbagai ukuran layar
- ✅ **Micro-interactions** dan smooth animations

## 🛠️ Tech Stack

### Bahasa & Framework

- **Flutter** - Cross-platform mobile development
- **Dart** - Programming language

### State Management

- **flutter_riverpod** - Modern state management
- **riverpod_annotation** - Code generation support

### Camera & Image

- **camera** - Camera access & preview
- **image_picker** - Gallery & camera integration
- **cached_network_image** - Image caching

### Animasi & UI

- **animations** - Material motion animations
- **intl** - Localization & date formatting

### Lainnya

- **uuid** - Generate unique IDs
- **permission_handler** - Permission management

## 📁 Struktur Proyek

```
lib/
├── main.dart                          # Entry point aplikasi
├── app.dart                           # Root widget dengan Riverpod ProviderScope
│
├── core/
│   ├── theme/
│   │   ├── app_colors.dart           # Definisi warna (Steel Blue + Sand palette)
│   │   └── app_theme.dart            # Light/Dark theme configuration
│   └── constants/
│       └── app_constants.dart        # Konstanta global (spacing, radius, strings)
│
├── features/
│   └── detection/
│       ├── screens/
│       │   ├── splash_screen.dart     # Splash dengan animasi
│       │   ├── home_screen.dart       # Dashboard & bottom navigation
│       │   ├── camera_screen.dart     # Camera capture & gallery picker
│       │   ├── result_screen.dart     # Menampilkan hasil deteksi
│       │   ├── history_screen.dart    # Riwayat pemeriksaan
│       │   └── settings_screen.dart   # Pengaturan aplikasi
│       └── widgets/
│           └── (feature-specific widgets)
│
├── models/
│   └── detection_result.dart          # Model untuk hasil deteksi
│
├── services/
│   ├── image_service.dart             # Abstract & mock image handling
│   └── detection_service.dart         # Abstract & mock detection service
│
├── providers/
│   └── app_providers.dart             # Riverpod providers untuk state management
│
└── widgets/
    └── shared_widgets.dart            # Reusable UI components

test/
├── models/
│   └── detection_result_test.dart     # Model unit tests
├── screens/
│   └── home_screen_test.dart          # Widget tests untuk home screen
└── services/
    └── detection_service_test.dart    # Service layer tests

assets/
├── images/                            # Placeholder untuk images
└── icons/                             # Custom icons (jika ada)
```

## 🎨 Design System

### Color Palette (Clean-Professional)

- **Primary**: Steel Blue `#2B6CB0`
- **Accent**: Sand/Amber `#E6C07B`
- **Background**: White `#FFFFFF`
- **Surface**: Light Gray `#F5F5F5`
- **Text Primary**: Charcoal `#222222`

> ⚠️ Warna hijau dan ungu **dilarang** digunakan sebagai primary/accent sesuai requirement.

### Typography

- **Font Family**: Poppins (via Material Design 3)
- **Body Text**: Min 14sp
- **Spacing**: 8pt baseline grid (4, 8, 12, 16, 24, 32)
- **Border Radius**: 12-16px untuk card, 28-36px untuk CTA besar

### Accessibility

- Kontras minimal 4.5:1 untuk teks utama
- Tombol minimum 48x48 dp
- Touch targets yang cukup besar

## 🚀 Getting Started

### Prerequisites

- Flutter SDK 3.0+ (stable channel)
- Dart 3.0+
- Android SDK (untuk Android development)
- Xcode (untuk iOS development)

### Installation

1. **Clone project atau buka workspace yang ada**

   ```bash
   cd c:\flutter\project\roboflow
   ```

2. **Update pubspec.yaml dependencies**

   ```bash
   flutter pub get
   ```

3. **Generate code** (untuk Riverpod & build_runner)

   ```bash
   flutter pub run build_runner build
   ```

4. **Run aplikasi**

   ```bash
   flutter run
   ```

   Atau dengan device tertentu:

   ```bash
   flutter run -d chrome  # Web
   flutter run -d emulator-5554  # Android emulator
   ```

## 📱 Struktur Layar & Navigasi

### 1. Splash Screen (3 detik)

- Fade-in + slide-up animation
- Logo sederhana dengan icon buah
- Auto-navigate ke Home Screen

### 2. Home Screen (Dashboard)

```
┌─────────────────────┐
│  Dashboard          │  ← AppBar
├─────────────────────┤
│ [Welcome Card]      │
│                     │
│ Statistik:          │
│ [Total] [Akurasi]   │
│                     │
│ Hasil Terakhir:     │
│ [Detection Card]    │
│                     │
│ [Mulai Deteksi]     │
└─────────────────────┘
│ 🏠 Deteksi 📋 ⚙️   │  ← Bottom Navigation
```

### 3. Camera Screen

```
┌──────────────────────┐
│  Deteksi Buah        │  ← AppBar
├──────────────────────┤
│   📷 Camera Preview  │
│   (dengan grid       │
│    & circle overlay) │
│                      │
│  [⚡] [●] [🖼️]      │  ← Controls
│                      │
│  "Arahkan ke buah"   │
└──────────────────────┘
```

### 4. Result Screen

```
┌────────────────────┐
│ Hasil Deteksi      │  ← AppBar
├────────────────────┤
│   🎯 Icon          │
│   Nama Buah        │
│   [Status Badge]   │
│                    │
│   Confidence: 92%  │
│   ████████░░░░     │
│                    │
│ 💡 Rekomendasi     │
│ "Siap untuk..."    │
│                    │
│ 📋 Detail Analisis │
│                    │
│ [Simpan] [Bagikan] │
│ [Analisis Lagi]    │
└────────────────────┘
```

### 5. History Screen

```
┌──────────────────────┐
│ Riwayat              │  ← AppBar
├──────────────────────┤
│ [Search bar]         │
│ [Semua][Segar]...    │  ← Filter chips
├──────────────────────┤
│ [Item 1 - Card]      │
│ [Item 2 - Card]      │
│ [Item 3 - Card]      │
│                      │
│ ← Swipe untuk delete │
└──────────────────────┘
```

### 6. Settings Screen

```
┌──────────────────────┐
│ Pengaturan           │  ← AppBar
├──────────────────────┤
│ 🎨 Tampilan          │
│   [Dark Mode ◯]     │
│ 🌐 Bahasa            │
│   [Indonesia ▶]      │
│ 🤖 Model & API       │
│   [Model Info]       │
│ 📸 Izin Akses        │
│   [Kamera][Galeri]   │
│ 💾 Data              │
│   [Clear History]    │
│ ℹ️ Tentang           │
│   [Privacy][Terms]   │
└──────────────────────┘
```

## 🔌 Service Integration Hooks

### ImageService (Abstraction)

```dart
abstract class ImageService {
  Future<XFile?> capturePhoto();     // Capture dari camera
  Future<XFile?> pickImage();        // Pick dari gallery
  Future<Uint8List?> getImageBytes(String filePath);
  Future<bool> requestCameraPermission();
  Future<bool> hasCameraPermission();
}
```

**Saat ini**: `MockImageService` yang menggunakan `image_picker` package.

**Untuk integrasi nanti**:

```dart
class CameraServiceImpl implements ImageService {
  final CameraController _controller;
  // ... implementasi real camera dengan Camera package
}
```

### DetectionService (Abstraction)

```dart
abstract class DetectionService {
  Future<DetectionResult> detectFruit(Uint8List imageBytes);
  Future<List<DetectionResult>> getHistory();
  Future<void> saveDetection(DetectionResult result);
  Future<void> deleteDetection(String id);
  Future<void> clearHistory();
}
```

**Saat ini**: `MockDetectionService` yang return hardcoded results.

**Untuk integrasi nanti**:

```dart
class RealDetectionService implements DetectionService {
  // Panggil ML model (TFLite, ONNX, atau HTTP endpoint)
  // Return hasil real detection
}
```

## 🧪 Testing

### Unit Tests

```bash
# Run semua unit tests
flutter test

# Run test file spesifik
flutter test test/models/detection_result_test.dart
flutter test test/services/detection_service_test.dart
```

### Widget Tests

```bash
# Run widget tests
flutter test test/screens/home_screen_test.dart
```

### Test Coverage

```bash
# Generate coverage report
flutter test --coverage
```

### Tests yang Tersedia

1. **detection_result_test.dart**

   - Model creation & validation
   - JSON serialization/deserialization
   - CopyWith & formatting methods

2. **detection_service_test.dart**

   - Mock detection hasil
   - History management (save, delete, clear)
   - Data ordering

3. **home_screen_test.dart**
   - Bottom navigation tap behavior
   - Screen transitions
   - AppBar title changes

## 🎬 Demo / Screenshots

### Alur Penggunaan

1. **Splash** (3s) → Auto transition
2. **Home/Dashboard** → User lihat statistik
3. **Tap Camera icon** → Masuk ke Camera Screen
4. **Capture/Pick photo** → Review image
5. **Tap Analyze** → Loading animation → Result Screen
6. **View result** → Save/Share/Re-analyze
7. **Tap History** → Lihat semua hasil sebelumnya

## 📝 Kode Snippets & Best Practices

### Menggunakan Riverpod Provider

```dart
// Dalam widget, gunakan ref untuk watch/read providers
final historyAsync = ref.watch(historyNotifierProvider);
final detectionService = ref.read(detectionServiceService);

historyAsync.when(
  data: (data) => Text('${data.length} results'),
  loading: () => LoadingIndicator(),
  error: (err, stack) => Text('Error: $err'),
)
```

### Animasi dengan Animations package

```dart
PageTransitionSwitcher(
  transitionBuilder: (child, animation) {
    return FadeThroughTransition(
      animation: animation,
      child: child,
    );
  },
  child: _buildScreen(),
)
```

### Custom Shared Widgets

```dart
// Confidence indicator
ConfidenceIndicator(
  confidence: 0.92,
  label: 'Akurasi Prediksi',
)

// Status badge
StatusBadge(status: 'Fresh')

// Custom card
CustomCard(
  child: YourChild(),
  onTap: () => {},
)
```

## 🔐 Security & Privacy Considerations

- ✅ No API keys hardcoded
- ✅ Placeholder untuk API endpoint
- ✅ Local data storage (history) dapat dihapus user
- ✅ Permission handling untuk camera & gallery
- ⚠️ TODO: Implement proper error handling & logging

## 🚧 Known Limitations & TODOs

### Current Implementation

- ✅ UI/UX complete dengan mock data
- ✅ State management setup
- ✅ Riverpod providers
- ✅ Navigation & routing
- ✅ Basic animations

### TODO (untuk fase berikutnya)

- [ ] Integrate real ML model (TFLite, ONNX, atau API call)
- [ ] Implement real camera functionality dengan permission handling
- [ ] Local database (Hive/SQLite) untuk persistent history
- [ ] Upload results ke backend API
- [ ] Push notifications untuk important results
- [ ] Real-time monitoring dashboard
- [ ] Multi-language support (i18n)
- [ ] Offline mode support
- [ ] Unit/integration tests completion
- [ ] CI/CD pipeline

## 📚 References & Documentation

- [Flutter Documentation](https://flutter.dev)
- [Riverpod Documentation](https://riverpod.dev)
- [Material Design 3](https://material.io/blog/material-3)
- [Camera Package](https://pub.dev/packages/camera)
- [Image Picker](https://pub.dev/packages/image_picker)

## 🤝 Contributing

Untuk development lebih lanjut:

1. Follow code style yang sudah ada
2. Tambahkan unit tests untuk fitur baru
3. Update dokumentasi
4. Submit pull request

## 📄 License

Private project - All rights reserved

## 📧 Support

Untuk pertanyaan atau issues, silakan hubungi tim development.

---

**Last Updated**: January 2026
**Version**: 1.0.0
**Status**: MVP - UI/UX Complete, Ready for Model Integration

A new Flutter project.

## Getting Started

This project is a starting point for a Flutter application.

A few resources to get you started if this is your first Flutter project:

- [Lab: Write your first Flutter app](https://docs.flutter.dev/get-started/codelab)
- [Cookbook: Useful Flutter samples](https://docs.flutter.dev/cookbook)

For help getting started with Flutter development, view the
[online documentation](https://docs.flutter.dev/), which offers tutorials,
samples, guidance on mobile development, and a full API reference.
