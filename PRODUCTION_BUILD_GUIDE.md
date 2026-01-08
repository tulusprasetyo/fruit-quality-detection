# 🔧 PRODUCTION BUILD GUIDE - APK & AAB

**Step-by-step untuk build APK/AAB dengan base URL production.**

---

## ⚙️ Pre-Build Setup

### Step 1: Update Base URL

**File**: `lib/core/constants/app_constants.dart`

**Current Configuration:**

```dart
static const String apiBaseUrl = 'http://10.0.2.2:8000';
```

**Updated Configuration:**

```dart
static const String apiBaseUrl = 'https://fruit-quality-api.onrender.com';
```

**Quick Command (Windows PowerShell):**

```powershell
# Replace URL
(Get-Content lib/core/constants/app_constants.dart) -replace `
  "static const String apiBaseUrl = 'http://10.0.2.2:8000';", `
  "static const String apiBaseUrl = 'https://fruit-quality-api.onrender.com';" | `
  Set-Content lib/core/constants/app_constants.dart
```

**Verify Change:**

```bash
grep "apiBaseUrl = " lib/core/constants/app_constants.dart

# Should show:
# static const String apiBaseUrl = 'https://fruit-quality-api.onrender.com';
```

### Step 2: Clean Flutter Build

```bash
# Remove old build artifacts
flutter clean

# Get fresh dependencies
flutter pub get

# Verify no errors
flutter analyze

# Should show: No issues found!
```

### Step 3: Verify Configuration

```bash
# Run tests to ensure integration works
flutter test

# Expected: All tests pass ✅
```

---

## 📦 Build APK (For Testing/Demo)

### Purpose

- For manual testing on Android device
- For sharing/distributing to testers
- Testing before Play Store submission

### Build Command

```bash
# Navigate to project root
cd C:\flutter\project\roboflow

# Build release APK
flutter build apk --release

# This will take 2-5 minutes
```

### Expected Output

```
✓ Built build/app/outputs/flutter-apk/app-release.apk
✓ Size: ~45-55 MB
```

### Verify APK

```bash
# Check file exists and size
ls -la build/app/outputs/flutter-apk/app-release.apk

# Expected output example:
# -rw-r--r--  1 user  group  47842304 Jan  8 15:30 app-release.apk
```

### Install APK to Device

#### Option 1: Via adb (Requires USB Connected)

```bash
# List connected devices
adb devices

# Expected:
# List of attached devices
# <device-id>  device

# Install APK
adb install -r build/app/outputs/flutter-apk/app-release.apk

# Expected:
# Success
```

#### Option 2: Via Flutter

```bash
# Direct install to connected device
flutter install build/app/outputs/flutter-apk/app-release.apk

# Expected: App launches automatically after install
```

#### Option 3: Manual (File Manager)

```
1. Connect Android device
2. Copy app-release.apk to device storage
3. Open file manager on device
4. Tap APK to install
5. Grant permissions if prompted
```

### Test APK on Device

After installation:

```
☐ App launches without crash
☐ Camera screen loads
☐ Can take/pick photo
☐ Clicking "Analisis" shows loading spinner
☐ Backend responds (no timeout)
☐ Result screen shows:
   ☐ Fruit name (Banana, Apple, etc)
   ☐ Quality (Fresh or Rotten)
   ☐ Confidence % (0-100)
   ☐ Recommendation text
☐ Can analyze multiple images
```

---

## 📦 Build AAB (For Google Play Store)

### Purpose

- Required for Google Play Store submission
- Smaller download size (30-40MB)
- Play Store auto-generates APKs for each device configuration

### Build Command

```bash
# Navigate to project root
cd C:\flutter\project\roboflow

# Build release App Bundle
flutter build appbundle --release

# This will take 2-5 minutes
```

### Expected Output

```
✓ Built build/app/outputs/bundle/release/app-release.aab
✓ Size: ~30-40 MB (smaller than APK)
```

### Verify AAB

```bash
# Check file exists and size
ls -la build/app/outputs/bundle/release/app-release.aab

# Expected output example:
# -rw-r--r--  1 user  group  31457280 Jan  8 15:35 app-release.aab
```

---

## 🔐 Signing Configuration (Already Set Up)

Your Android build is configured to auto-sign with default keystore.

**Verify in**: `android/app/build.gradle.kts`

```kotlin
signingConfigs {
    release {
        // Already configured for debug signing
        // For production Play Store, you may want custom signing
    }
}
```

**For Production Play Store (Optional):**

If you need custom signing key:

```bash
# Generate keystore (one-time)
keytool -genkey -v -keystore fruit-release.jks \
  -keyalg RSA -keysize 2048 -validity 10000 \
  -alias fruit-release

# Then update android/key.properties with path to fruit-release.jks
```

---

## 📊 Build Size Comparison

```
Development APK:   ~60 MB (debug symbols)
Release APK:       ~45 MB (optimized)
Release AAB:       ~30 MB (Play Store optimized)
```

### Size Reduction Techniques

If you need smaller:

```bash
# 1. Enable ProGuard/R8 shrinking
# (Already enabled in flutter build)

# 2. Remove unused dependencies
# Check: flutter pub deps

# 3. Use --split-per-abi for APK
flutter build apk --release --split-per-abi

# Creates separate APK for each architecture:
# - app-arm64-v8a-release.apk  (~30 MB)
# - app-armeabi-v7a-release.apk (~28 MB)
```

---

## 🧪 Pre-Build Checklist

```
Code Quality:
☐ flutter analyze shows no errors
☐ flutter test all tests pass
☐ No console warnings or errors

Configuration:
☐ apiBaseUrl = 'https://fruit-quality-api.onrender.com'
☐ No localhost or 10.0.2.2 remaining
☐ pubspec.yaml version updated (if needed)
☐ assets are properly configured

Preparation:
☐ flutter clean completed
☐ flutter pub get successful
☐ No pending changes in lib/
☐ Enough disk space (5+ GB free)

Backend:
☐ Render backend deployed
☐ /api/health responding
☐ /docs accessible
☐ Inference working
```

---

## ⚠️ Build Troubleshooting

### Build Fails: "Platform exception: CERT_VALIDITY_PERIOD_TOO_LONG"

```bash
# Solution: Delete keystore and let Flutter regenerate
rm -r ~/.android/debug.keystore
flutter clean
flutter build apk --release
```

### Build Fails: "No Android SDK"

```bash
# Verify Android SDK
flutter doctor -v

# If missing:
flutter config --android-sdk /path/to/android/sdk

# Or download via Android Studio
# Tools → SDK Manager
```

### Build Fails: "Out of memory"

```bash
# Increase heap size
set JAVA_OPTS=-Xmx4g
flutter build apk --release

# Or for Linux/Mac:
export JAVA_OPTS=-Xmx4g
flutter build apk --release
```

### Build Fails: "Gradle sync failed"

```bash
# Clean Gradle cache
cd android && ./gradlew clean && cd ..
flutter clean
flutter pub get
flutter build apk --release
```

---

## 📋 Build Commands Reference

```bash
# Quick build (debug)
flutter build apk

# Release APK (for testing)
flutter build apk --release

# Release AAB (for Play Store)
flutter build appbundle --release

# Split APK per architecture (smaller files)
flutter build apk --release --split-per-abi

# Verbose output (for debugging)
flutter build apk --release -v

# Specific build flavor (if using)
flutter build apk --release -t lib/main.dart --flavor production

# List available build options
flutter build apk --help
```

---

## 🚀 Post-Build Steps

### After APK Build

```bash
# 1. Verify APK integrity
java -jar zipverify.jar build/app/outputs/flutter-apk/app-release.apk

# 2. Check APK contents
unzip -l build/app/outputs/flutter-apk/app-release.apk | head -20

# 3. Install to device
adb install -r build/app/outputs/flutter-apk/app-release.apk

# 4. Verify app launches
adb shell am start -n com.example.roboflow/com.example.roboflow.MainActivity
```

### After AAB Build

```bash
# 1. Check AAB metadata
zipinfo build/app/outputs/bundle/release/app-release.aab

# 2. Test AAB locally using bundletool (optional)
# Download bundletool from Google

bundletool build-apks \
  --bundle=build/app/outputs/bundle/release/app-release.aab \
  --output=app.apks \
  --ks=debug.keystore \
  --ks-pass=pass:android \
  --ks-key-alias=androiddebugkey \
  --key-pass=pass:android

# 3. Install test APKs
bundletool install-apks --apks=app.apks
```

---

## ✅ Build Success Checklist

```
After APK Build:
☐ app-release.apk exists (45-55 MB)
☐ File is valid (not empty)
☐ Can be installed via adb
☐ App launches without crash
☐ Connects to production backend
☐ Can analyze image successfully

After AAB Build:
☐ app-release.aab exists (30-40 MB)
☐ File is valid (not empty)
☐ Ready for Play Store upload
☐ Metadata correct
```

---

## 📦 Files Ready for Distribution

```
APK (Manual Install):
Location: build/app/outputs/flutter-apk/app-release.apk
Use Case: Testing, demo, direct install to devices
Share: Via email, cloud drive, etc.

AAB (Play Store):
Location: build/app/outputs/bundle/release/app-release.aab
Use Case: Google Play Store submission
Upload: Via Play Console
```

---

## 🎯 Next Steps

```
1. ✅ Update Flutter configuration
2. ✅ Run flutter clean
3. ✅ Build APK: flutter build apk --release
4. ✅ Build AAB: flutter build appbundle --release
5. ⏭️ Test APK on real device
6. ⏭️ Upload AAB to Play Store
7. ⏭️ Wait for review
8. ⏭️ Launch!
```

---

**Status**: READY FOR BUILD ✅

Last Updated: January 8, 2026
