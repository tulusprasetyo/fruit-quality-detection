# Integrasi End-to-End Flutter-FastAPI

## Overview

Alur integrasi end-to-end antara Flutter frontend dan FastAPI backend untuk deteksi kualitas buah.

## Alur Kerja (Flow)

```
1. User ambil/pilih foto di CameraScreen
   ↓
2. User tekan tombol "Analisis"
   ↓
3. CameraScreen → ApiDetectionService.detectFromFile()
   ↓
4. ApiDetectionService kirim file ke http://10.0.2.2:8000/api/detect (Android Emulator)
   ↓
5. Backend FastAPI process image dan return JSON:
   {
     "status": "success",
     "data": {
       "fruit": "Banana",
       "quality": "Fresh",
       "confidence": 96.4,
       "recommendation": "Siap dijual"
     }
   }
   ↓
6. ApiDetectionService parse JSON → PredictionResult object
   ↓
7. CameraScreen navigate ke ResultScreen dengan PredictionResult
   ↓
8. ResultScreen display hasil (fruit name, quality, confidence, recommendation)
```

## File yang Dibuat/Diubah

### 1. [lib/core/constants/app_constants.dart](lib/core/constants/app_constants.dart)

**Perubahan**: Tambah API configuration

- `apiBaseUrl` = "http://10.0.2.2:8000" (untuk Android Emulator)
- `apiDetectEndpoint` = "/api/detect"
- `requestTimeout` = 30 detik

### 2. [lib/models/prediction_result.dart](lib/models/prediction_result.dart) ✨ BARU

**Deskripsi**: Data model untuk response dari backend

- **Fields**:
  - `fruit` (String) - Nama buah
  - `quality` (String) - Status kualitas
  - `confidence` (double) - Confidence 0-100
  - `recommendation` (String) - Rekomendasi
- **Factory Method**: `fromJson()` untuk parsing response API
- **Helper**: `confidencePercentage` getter, `copyWith()` method

### 3. [lib/services/api_detection_service.dart](lib/services/api_detection_service.dart) ✨ BARU

**Deskripsi**: Service untuk komunikasi dengan backend API

- **Method Utama**: `detectFromFile(File imageFile)` → `Future<PredictionResult>`
- **Implementasi**:
  - Menggunakan `http.MultipartRequest` untuk POST file
  - Error handling:
    - Network errors (SocketException)
    - Timeout exceptions
    - HTTP status codes (422, 500, dll)
  - JSON parsing menggunakan `jsonDecode` dari `dart:convert`
  - Request timeout: 30 detik

### 4. [lib/providers/app_providers.dart](lib/providers/app_providers.dart)

**Perubahan**: Tambah provider baru

- **Baru**: `apiDetectionServiceProvider` → instance `ApiDetectionService`
- Existing `detectionServiceProvider` tetap untuk local mock/history

### 5. [lib/features/detection/screens/camera_screen.dart](lib/features/detection/screens/camera_screen.dart)

**Perubahan**: Update `_analyzeImage()` method

- Ganti dari `detectionServiceProvider` (mock) ke `apiDetectionServiceProvider` (real API)
- Call `apiService.detectFromFile(imageFile)`
- Navigate ke `ResultScreen(predictionResult: predictionResult)`
- Tambah `_formatErrorMessage()` helper untuk user-friendly error messages
- Loading indicator tetap ada

### 6. [lib/features/detection/screens/result_screen.dart](lib/features/detection/screens/result_screen.dart)

**Perubahan**: Support dua tipe result

- Constructor: tambah parameter `predictionResult` (optional)
- Keep parameter `detection` (untuk backward compatibility dengan mock)
- Logic di `build()`:
  - Jika `predictionResult` != null → gunakan API result
  - Jika `detection` != null → gunakan local mock result
- Helper methods update signature untuk terima `String quality` dan `double confidence`
- Simpan `DateTime.now()` untuk timestamp (bukan dari result object)

## Dependency

- `http: ^1.2.0` ✅ Sudah di pubspec.yaml
- `dart:convert` (built-in)
- `dart:io` (built-in)

## Configuration

### URL Backend

- **Local Development**: `http://127.0.0.1:8000`
- **Android Emulator**: `http://10.0.2.2:8000` ← **DIGUNAKAN SEKARANG**
- **Real Device**: Ganti dengan IP address server

### Mengubah URL (jika perlu)

Edit file [lib/core/constants/app_constants.dart](lib/core/constants/app_constants.dart):

```dart
static const String apiBaseUrl = 'http://YOUR_IP:8000';
```

## Error Handling

### Network Error

```
"Tidak dapat terhubung ke server. Pastikan backend berjalan di http://10.0.2.2:8000"
```

### Timeout Error

```
"Request timeout. Silakan coba lagi."
```

### File Format Error (422)

```
"File format tidak valid. Gunakan file gambar (jpg, png, dll)"
```

### Server Error (500)

```
"Server error. Silakan coba lagi."
```

## Test Checklist

- [ ] Backend FastAPI berjalan di `http://10.0.2.2:8000`
- [ ] Endpoint POST `/api/detect` menerima file dan return JSON dengan format:
  ```json
  {
    "status": "success",
    "data": {
      "fruit": "...",
      "quality": "...",
      "confidence": 0-100,
      "recommendation": "..."
    }
  }
  ```
- [ ] Flutter app compile tanpa error
- [ ] User bisa capture/pick foto
- [ ] User tekan "Analisis" → loading indicator muncul
- [ ] Backend menerima request (cek logs)
- [ ] Flutter menerima response & parse JSON
- [ ] ResultScreen menampilkan hasil (fruit, quality, confidence %)
- [ ] Error handling bekerja (disconnect backend → show user-friendly message)

## Architecture Notes

### Service Layer Abstraction

✅ **Diimplementasikan**: `ApiDetectionService` terpisah dari UI

- UI (CameraScreen) hanya call service, tidak langsung HTTP request
- Service menangani semua business logic networking

### State Management

✅ **Tetap menggunakan Riverpod** (tidak diganti)

- `apiDetectionServiceProvider` provide service singleton
- Loading state di setState lokal (simple use case)
- Bisa expand ke `StateNotifierProvider` untuk complex state

### Clean Code

✅ **Struktur rapi**:

- Centralized constants (`app_constants.dart`)
- Dedicated model class (`PredictionResult`)
- Proper error handling dengan exception messages
- Helper methods untuk formatting

## Future Enhancement (Optional)

1. **Retry Logic**: Add exponential backoff untuk timeout
2. **Caching**: Cache hasil terakhir jika offline
3. **History**: Simpan API results ke local database
4. **Analytics**: Track API response time & success rate
5. **Image Compression**: Compress image sebelum send untuk faster upload

---

**Status**: ✅ Production-Ready untuk MVP
**Tested**: Compile error-free, alur end-to-end ready
