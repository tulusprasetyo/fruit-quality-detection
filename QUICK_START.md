# 🚀 Quick Start Guide

## Instalasi & Setup (5 menit)

### Step 1: Get Dependencies

```bash
flutter pub get
```

### Step 2: Run the App

```bash
flutter runflutter run
Launching lib\main.dart on sdk gphone64 x86 64 in debug mode...
lib/features/detection/screens/camera_screen.dart:311:50: Error: The argument type 'void Function()?' can't be assigned to the parameter type 'void Function()'.
                        onPressed: _isProcessing ? null : () => _retakePhoto(),
                                                 ^
lib/features/detection/screens/camera_screen.dart:320:29: Error: The argument type 'void Function()?' can't be assigned to the parameter type 'void Function()'.
                            ? null
                            ^
Target kernel_snapshot_program failed: Exception


FAILURE: Build failed with an exception.

* What went wrong:
Execution failed for task ':app:compileFlutterBuildDebug'.
> Process 'command 'C:\flutter\flutter\bin\flutter.bat'' finished with non-zero exit value 1

* Try:
> Run with --stacktrace option to get the stack trace.
> Run with --info or --debug option to get more log output.
> Run with --scan to get full insights.
> Get more help at https://help.gradle.org.

BUILD FAILED in 4s
Running Gradle task 'assembleDebug'...                              5.3s
Error: Gradle task assembleDebug failed with exit code 1
```

Atau dengan device spesifik:

```bash
flutter run -d chrome      # Web preview
flutter run -d emulator    # Android emulator
flutter run -d iphone      # iOS simulator
```

### Step 3: Explore the App

1. **Splash Screen** → Auto-transitions ke Home (3 detik)
2. **Home Screen** → Dashboard dengan statistik
3. **Bottom Navigation** → Tap untuk navigate antara screens:
   - 🏠 **Home** - Dashboard
   - 📷 **Detect** - Camera/Gallery picker
   - 📋 **History** - Riwayat hasil
   - ⚙️ **Settings** - Preferences

## 📱 Screen Walkthrough

### Home Screen

- Welcome card dengan greeting
- Statistik: Total pemeriksaan, Akurasi rata-rata
- Last result (jika ada)
- CTA button: "Mulai Deteksi Sekarang"

### Camera Screen

- Camera preview dengan grid overlay
- Floating action buttons:
  - ⚡ Flash toggle
  - 🔴 Capture button (tengah)
  - 🖼️ Gallery picker
- Image review setelah capture
- "Analyze" untuk menjalankan detection

### Result Screen

- Fruit name & status badge
- Confidence score dengan progress bar
- Rekomendasi berdasarkan status
- Detail analisis
- Action buttons:
  - Save to history
  - Share result
  - Re-analyze

### History Screen

- List hasil deteksi sebelumnya
- Search bar untuk pencarian
- Filter chips: All, Fresh, Ripe, Overripe, Defective
- Tap item untuk detail modal
- Swipe/delete untuk menghapus

### Settings Screen

- Dark mode toggle
- Language selection (ID/EN)
- Model & API info
- Permission management
- Data management: Clear history, Clear cache
- About: Privacy, Terms, Contact

## 🎨 UI Features

### Custom Components

```dart
// Button
CustomButton(
  label: 'Click Me',
  type: ButtonType.primary,  // atau secondary, text
  onPressed: () => {},
)

// Card dengan shadow
CustomCard(
  child: YourWidget(),
  onTap: () => {},
)

// Confidence indicator
ConfidenceIndicator(
  confidence: 0.92,
  label: 'Confidence',
)

// Status badge
StatusBadge(status: 'Fresh')

// Loading indicator
LoadingIndicator(message: 'Processing...')
```

### Colors

```dart
AppColors.primary        // Steel Blue
AppColors.accent         // Sand/Amber
AppColors.success        // Green (status only)
AppColors.warning        // Orange
AppColors.error          // Red
AppColors.fresh          // Status fresh
AppColors.ripe           // Status ripe
AppColors.overripe       // Status overripe
AppColors.defective      // Status defective
```

### Spacing (8pt grid)

```dart
AppConstants.spacing4    // 4px
AppConstants.spacing8    // 8px
AppConstants.spacing12   // 12px
AppConstants.spacing16   // 16px
AppConstants.spacing24   // 24px
AppConstants.spacing32   // 32px
```

## 🧪 Testing

### Run Unit Tests

```bash
flutter test test/models/detection_result_test.dart
flutter test test/services/detection_service_test.dart
```

### Run Widget Tests

```bash
flutter test test/screens/home_screen_test.dart
```

### Run All Tests

```bash
flutter test
```

### Test Coverage

```bash
flutter test --coverage
```

## 🔄 State Management (Riverpod)

### Watch Provider

```dart
final data = ref.watch(myProvider);

data.when(
  data: (value) => Text('$value'),
  loading: () => LoadingIndicator(),
  error: (err, st) => Text('Error: $err'),
)
```

### Read Provider (one-time)

```dart
final value = ref.read(myProvider);
```

### Update State

```dart
ref.read(selectedTabProvider.notifier).state = 1;
```

### Invalidate & Refresh

```dart
ref.refresh(myProvider);
ref.invalidate(myProvider);
```

## 🔌 Integration Points

### For ML Model Integration

Edit `lib/providers/app_providers.dart`:

```dart
final detectionServiceProvider = Provider<DetectionService>((ref) {
  return TFLiteDetectionService();  // Replace MockDetectionService
  // or
  return ApiDetectionService(baseUrl: 'https://your-api.com');
});
```

See [IMPLEMENTATION_GUIDE.md](IMPLEMENTATION_GUIDE.md) untuk detail lengkap.

### For Real Camera

Edit `lib/providers/app_providers.dart`:

```dart
final imageServiceProvider = Provider<ImageService>((ref) {
  return CameraImageService();  // Replace MockImageService
});
```

## 📁 File Structure Quick Reference

```
lib/
├── main.dart                    # Entry point
├── app.dart                     # Root widget
├── core/theme/                  # Colors & theme
├── features/detection/          # Feature screens
├── models/                      # Data models
├── services/                    # Abstract services
├── providers/                   # Riverpod providers
└── widgets/                     # Shared components

test/
├── models/                      # Model tests
├── screens/                     # Widget tests
└── services/                    # Service tests
```

## 🛠️ Debugging Tips

### Enable console logs

```dart
debugPrint('My debug message');
```

### Use Flutter DevTools

```bash
flutter pub global activate devtools
devtools
```

### Check widget tree

```bash
flutter run --profile  # Better performance for debugging
```

### Performance profiling

```bash
flutter run --profile
# Then open DevTools → Performance tab
```

## 📋 Common Tasks

### Change Primary Color

Edit `lib/core/theme/app_colors.dart`:

```dart
static const Color primary = Color(0xFF2B6CB0);  // Change this
```

### Add New Screen

1. Create `lib/features/detection/screens/my_screen.dart`
2. Add route in `lib/app.dart`:
   ```dart
   routes: {
     '/my-route': (context) => const MyScreen(),
   }
   ```
3. Navigate:
   ```dart
   Navigator.pushNamed(context, '/my-route');
   ```

### Add New Provider

1. Add di `lib/providers/app_providers.dart`
2. Use dalam widget:
   ```dart
   final value = ref.watch(myNewProvider);
   ```

### Add Unit Test

1. Create file di `test/` folder
2. Run: `flutter test test/my_test.dart`

## ⚠️ Common Issues

### "Cannot find package"

```bash
flutter clean
flutter pub get
flutter pub cache repair
```

### "Image not showing"

Check `pubspec.yaml` assets section:

```yaml
flutter:
  assets:
    - assets/images/
```

### "Provider not found"

Make sure to wrap app dengan `ProviderScope`:

```dart
ProviderScope(
  child: FruitQualityApp(),
)
```

## 📚 Documentation

- [README.md](README.md) - Full documentation
- [STYLE_GUIDE.md](STYLE_GUIDE.md) - Code standards
- [IMPLEMENTATION_GUIDE.md](IMPLEMENTATION_GUIDE.md) - ML integration

## 🚀 Next Steps

1. ✅ Explore the UI/UX
2. ✅ Run the tests
3. 🔄 Integrate ML model (see IMPLEMENTATION_GUIDE.md)
4. 🔄 Connect to backend API
5. 🔄 Add real camera functionality
6. 🔄 Deploy to Play Store / App Store

---

**Stuck?** Check the files, follow the code patterns, and refer to the documentation!
