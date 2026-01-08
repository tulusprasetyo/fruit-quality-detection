# Technical Integration Summary

## Implementation Details

### 1. ApiDetectionService - Core Networking Logic

**File**: `lib/services/api_detection_service.dart`

```dart
Future<PredictionResult> detectFromFile(File imageFile) async
```

**Proses**:

1. Validasi file exists
2. Build URI: `http://10.0.2.2:8000/api/detect`
3. Create `http.MultipartRequest('POST', uri)`
4. Add file: `request.files.add(await http.MultipartFile.fromPath(...))`
5. Send dengan timeout 30s
6. Parse JSON response dengan `jsonDecode()`
7. Return `PredictionResult.fromJson(jsonMap)`

**Error Handling**:

- `SocketException` → Network connectivity error
- `TimeoutException` → Request timeout after 30s
- `HTTP 422` → Invalid file format
- `HTTP 500` → Server error
- `FormatException` → Invalid JSON response

### 2. PredictionResult Model

**File**: `lib/models/prediction_result.dart`

```dart
class PredictionResult {
  final String fruit;
  final String quality;
  final double confidence;      // 0-100 (percentage)
  final String recommendation;

  factory PredictionResult.fromJson(Map<String, dynamic> json) {
    // Handle nested structure: {"status": "...", "data": {...}}
    final data = json['data'] as Map<String, dynamic>? ?? json;
    return PredictionResult(
      fruit: data['fruit'] as String? ?? 'Unknown',
      quality: data['quality'] as String? ?? 'Unknown',
      confidence: (data['confidence'] as num?)?.toDouble() ?? 0.0,
      recommendation: data['recommendation'] as String? ?? 'No recommendation',
    );
  }
}
```

**Key Points**:

- Flexible parsing: handle both nested `data` object dan flat structure
- Null-safe dengan default values
- Confidence expect 0-100 (percentage dari backend)
- String-type fields untuk quality/fruit (flexible untuk value apapun dari backend)

### 3. CameraScreen Integration

**File**: `lib/features/detection/screens/camera_screen.dart`

**Method**: `_analyzeImage()`

```dart
final apiService = ref.read(apiDetectionServiceProvider);
final predictionResult = await apiService.detectFromFile(imageFile);
Navigator.of(context).push(
  MaterialPageRoute(
    builder: (context) => ResultScreen(predictionResult: predictionResult),
  ),
);
```

**Error Messaging**:

- Network error → "Tidak dapat terhubung ke server..."
- Timeout → "Request timeout. Silakan coba lagi."
- Format error → "File format tidak valid..."
- Server error → "Server error. Silakan coba lagi."

**Loading State**:

```dart
setState(() => _isProcessing = true);  // Start
// ... await API call ...
setState(() => _isProcessing = false); // End
// Loading indicator disabled button selama request
```

### 4. ResultScreen - Dual Input Support

**File**: `lib/features/detection/screens/result_screen.dart`

```dart
class ResultScreen extends ConsumerStatefulWidget {
  final DetectionResult? detection;      // Local mock result (optional)
  final PredictionResult? predictionResult;  // API result (optional)

  const ResultScreen({
    this.detection,
    this.predictionResult,
  });
}
```

**Display Logic**:

```dart
final isApiResult = widget.predictionResult != null;
final fruitName = isApiResult
    ? widget.predictionResult!.fruit
    : widget.detection!.fruitName;
// ... similarly for quality, confidence, recommendation
```

**Compatibility**:

- ✅ Backward compatible dengan DetectionResult (local mock)
- ✅ Support PredictionResult dari API
- ✅ Dapat switch antara keduanya tanpa breaking changes

## Data Flow Diagram

```
┌─────────────────┐
│  Camera Screen  │
│  (User pick photo)
└────────┬────────┘
         │
         ▼
┌──────────────────────────┐
│ _analyzeImage()          │
│ - read apiDetectionService
│ - setState(loading=true) │
└────────┬─────────────────┘
         │
         ▼
┌──────────────────────────────────┐
│ ApiDetectionService              │
│ .detectFromFile(File)            │
│ - validate file                  │
│ - POST multipart file            │
│ - timeout: 30s                   │
│ - parse JSON → PredictionResult  │
└────────┬─────────────────────────┘
         │
         ▼
    [Network Layer]
         │
    HTTP 10.0.2.2:8000
    POST /api/detect
         │
         ▼
  ┌────────────────┐
  │ FastAPI Server │
  │ - Save image   │
  │ - Run inference│
  │ - Return JSON  │
  └────────────────┘
         │
         ▼
    [Network Layer]
         │
    ┌────────────────┐
    │ Response JSON  │
    │ {              │
    │  "status": ".."|
    │  "data": {     │
    │   "fruit":...  │
    │   "quality":...│
    │   "confidence":│
    │   "recommend": │
    │  }             │
    │ }              │
    └────────────────┘
         │
         ▼
┌──────────────────────────────┐
│ ApiDetectionService          │
│ - jsonDecode()               │
│ - PredictionResult.fromJson()│
└────────┬─────────────────────┘
         │
         ▼
┌──────────────────────┐
│ CameraScreen         │
│ - setState(loading=false)
│ - navigate ResultScreen
└────────┬─────────────┘
         │
         ▼
┌──────────────────────────┐
│ ResultScreen             │
│ (predictionResult param) │
│ - display fruit          │
│ - display quality        │
│ - display confidence %   │
│ - display recommendation │
└──────────────────────────┘
```

## Configuration Reference

### URL Selection

| Environment      | URL                       | Usage               |
| ---------------- | ------------------------- | ------------------- |
| Local Dev        | `http://127.0.0.1:8000`   | Desktop/web testing |
| Android Emulator | `http://10.0.2.2:8000`    | ✅ Current          |
| iOS Simulator    | `http://localhost:8000`   | iOS simulator       |
| Real Device      | `http://<DEVICE_IP>:8000` | Physical device     |

### Change URL

**File**: `lib/core/constants/app_constants.dart`

```dart
static const String apiBaseUrl = 'http://10.0.2.2:8000';
```

## Exception Classes

### TimeoutException

```dart
class TimeoutException implements Exception {
  final String message;
  TimeoutException(this.message);
}
```

Thrown when request exceed 30 seconds.

### Standard Exception (Dart)

Used for:

- File not found
- Invalid JSON
- HTTP errors

## Request/Response Contract

### Request

```
POST http://10.0.2.2:8000/api/detect
Content-Type: multipart/form-data

[Binary file data as field 'file']
```

### Response (Success - 200)

```json
{
  "status": "success",
  "data": {
    "fruit": "Banana",
    "quality": "Fresh",
    "confidence": 96.4,
    "recommendation": "Siap dijual"
  }
}
```

### Response (Error - 422)

Invalid file format

### Response (Error - 500)

Server-side error during inference

## Testing Checklist

### Unit Level

- [ ] `PredictionResult.fromJson()` handle nested/flat JSON
- [ ] `ApiDetectionService` correctly build request URI
- [ ] Error messages are user-friendly

### Integration Level

- [ ] Backend running at http://10.0.2.2:8000
- [ ] POST /api/detect accept multipart file
- [ ] Response match contract above
- [ ] Flutter parse response correctly

### E2E Level

- [ ] User pick photo → loading shows
- [ ] Backend receive request (verify logs)
- [ ] Flutter receive response
- [ ] ResultScreen display data
- [ ] Disconnect backend → error message shown
- [ ] Wrong file format → friendly error

## Performance Notes

- **Request Timeout**: 30 seconds (adjustable via `AppConstants.requestTimeout`)
- **No Retry Logic**: Single attempt per request (can add exponential backoff)
- **No Caching**: Fresh request each time (can add local cache)
- **Image Compression**: Not implemented (can compress before upload for speed)

## Dependencies Used

```yaml
dependencies:
  http: ^1.2.0 # HTTP client with multipart support
  flutter_riverpod: ^2.5.0 # Already in project
```

Built-in Dart libs:

- `dart:io` - File operations
- `dart:convert` - JSON parsing

## Future Enhancements

1. **Retry Mechanism**: Exponential backoff for network failures
2. **Request Caching**: Cache successful responses
3. **Progress Indicator**: Show upload progress for large files
4. **Image Preprocessing**: Compress/optimize before sending
5. **History Storage**: Persist results to local database
6. **Analytics**: Track API metrics (latency, success rate)

---

**Document Version**: 1.0  
**Last Updated**: January 2026  
**Status**: Ready for Production
