# 📊 Visual Integration Guide

## Architecture Diagram

```
┌─────────────────────────────────────────────────────────────┐
│                    Flutter Application                      │
├─────────────────────────────────────────────────────────────┤
│                                                              │
│  ┌──────────────────────────────────────────────────────┐   │
│  │              CameraScreen Widget                      │   │
│  │  - Capture/Pick Photo                                │   │
│  │  - Show Loading Indicator                            │   │
│  │  - Handle Errors                                     │   │
│  └────────────────────┬─────────────────────────────────┘   │
│                       │                                      │
│                       │ ref.read(apiDetectionServiceProvider)
│                       │                                      │
│  ┌────────────────────▼─────────────────────────────────┐   │
│  │       ApiDetectionService (Service Layer)             │   │
│  │  - detectFromFile(File imageFile)                     │   │
│  │  - Handle timeouts, errors                           │   │
│  │  - Parse JSON Response                               │   │
│  └────────────────────┬─────────────────────────────────┘   │
│                       │                                      │
│                       │ HTTP MultipartRequest                │
│                       ▼                                      │
│  ┌─────────────────────────────────────────────────────┐    │
│  │         AppConstants Configuration                   │    │
│  │  - apiBaseUrl = "http://10.0.2.2:8000"              │    │
│  │  - apiDetectEndpoint = "/api/detect"                │    │
│  │  - requestTimeout = 30 seconds                       │    │
│  └──────────────────────────────────────────────────────┘    │
│                                                              │
│  ┌─────────────────────────────────────────────────────┐    │
│  │      PredictionResult Data Model                     │    │
│  │  - fruit: String                                     │    │
│  │  - quality: String                                   │    │
│  │  - confidence: double (0-100)                        │    │
│  │  - recommendation: String                            │    │
│  │  - fromJson() factory method                         │    │
│  └─────────────────────────────────────────────────────┘    │
│                       │                                      │
│                       │ Navigate ResultScreen                │
│                       │                                      │
│  ┌────────────────────▼─────────────────────────────────┐   │
│  │            ResultScreen Widget                        │   │
│  │  - Display Fruit Name                                │   │
│  │  - Display Quality Status                            │   │
│  │  - Display Confidence %                              │   │
│  │  - Display Recommendation                            │   │
│  └──────────────────────────────────────────────────────┘   │
│                                                              │
└─────────────────────────────────────────────────────────────┘
                              ▲
                              │
                              │ HTTP POST
                              │
                    ┌─────────┴────────┐
                    │                  │
                    ▼                  ▼
        ┌───────────────────┐  ┌──────────────────┐
        │   FastAPI Server  │  │ Response JSON    │
        │  /api/detect      │  │  {               │
        │  - Accept image   │  │   "status":"ok"  │
        │  - Run inference  │  │   "data": {      │
        │  - Return JSON    │  │     "fruit":...  │
        │                   │  │     "quality":...│
        │ 10.0.2.2:8000     │  │     "conf":...   │
        │                   │  │     "rec":...    │
        └───────────────────┘  └──────────────────┘
```

## Data Flow Sequence

```
User Interface                  Service Layer              Backend
      │                              │                       │
      │ 1. User picks photo          │                       │
      ├─────────────────────────────►│                       │
      │ 2. Click "Analisis"          │                       │
      ├─────────────────────────────►│                       │
      │ 3. Show loading              │                       │
      │◄──────────────────────────────┤                       │
      │                              │ 4. Create MultipartRequest
      │                              ├──────────────────────►│
      │                              │ 5. POST file          │
      │                              │                       │
      │                              │ 6. Process image      │
      │                              │                       │
      │                              │◄──────────────────────┤
      │                              │ 7. Return JSON        │
      │                              │   {"data":{...}}      │
      │                              │                       │
      │ 8. Parse JSON                │                       │
      │◄──────────────────────────────┤                       │
      │ 9. Create PredictionResult    │                       │
      │◄──────────────────────────────┤                       │
      │ 10. Navigate ResultScreen     │                       │
      │                              │                       │
      │ 11. Display Results          │                       │
      ├─────────────────────────────►│                       │
      │    (fruit, quality, conf%)   │                       │
      │                              │                       │
```

## Component Interaction

```
┌─────────────────────────────────────────────────────────────┐
│ Riverpod Provider Layer                                     │
│                                                              │
│  apiDetectionServiceProvider ─────┐                         │
│                                   │                         │
│                                   ▼                         │
│                           ┌────────────────────┐            │
│                           │ ApiDetectionService│            │
│                           │ (Singleton)        │            │
│                           └────────────────────┘            │
│                                                              │
└─────────────────────────────────────────────────────────────┘
                              ▲
                              │
                              │ Used by
                              │
┌─────────────────────────────────────────────────────────────┐
│ UI Layer                                                     │
│                                                              │
│  CameraScreen                                               │
│  ├─ ref.read(apiDetectionServiceProvider)                   │
│  ├─ apiService.detectFromFile(File)                         │
│  └─ Navigate ResultScreen(predictionResult: ...)            │
│                                                              │
│  ResultScreen                                               │
│  └─ Display PredictionResult fields                         │
│                                                              │
└─────────────────────────────────────────────────────────────┘
```

## Error Handling Flow

```
detectFromFile() called
        │
        ▼
Validate file exists
        │
    ✓/✗ branch
        │
    ┌───┴───┐
    │       │
    ▼       ▼
   YES     NO
    │      └──► throw Exception("File not found")
    │              ↓
    ▼              └──► caught in try-catch
Create Request         ↓
    │              _formatErrorMessage()
    ▼              ↓
Send (30s timeout)     Show SnackBar
    │
    ├─ Timeout? ─────────► TimeoutException
    │                          ↓
    ├─ Network error? ────► SocketException
    │                          ↓
    ├─ HTTP error? ──────► Verify status code
    │                      (422, 500, etc)
    │                          ↓
    ▼                          ↓
Got 200 OK                 All errors caught
    │                          ↓
    ▼                   _formatErrorMessage()
Parse JSON                    ↓
    │                   Show friendly message
    ├─ Valid JSON? ──► PredictionResult
    │                          ↓
    │                   Return to UI
    │
    └─ Invalid JSON? ──► FormatException
                            ↓
                    _formatErrorMessage()
                            ↓
                    Show friendly message
```

## Configuration Map

```
┌──────────────────────────────────────────────────────┐
│     lib/core/constants/app_constants.dart            │
├──────────────────────────────────────────────────────┤
│                                                       │
│  static const String apiBaseUrl =                    │
│    'http://10.0.2.2:8000'          ← Change here    │
│                                                       │
│  static const String apiDetectEndpoint =             │
│    '/api/detect'                                     │
│                                                       │
│  static const Duration requestTimeout =              │
│    Duration(seconds: 30)             ← Change here  │
│                                                       │
└──────────────────────────────────────────────────────┘
```

## File Organization

```
lib/
│
├── core/
│   └── constants/
│       └── app_constants.dart ──┐ Configuration
│                                 │
├── models/                       │
│   └── prediction_result.dart ──┤ Data Models
│   └── detection_result.dart    │
│                                 │
├── services/                     │
│   └── api_detection_service.dart ─ Business Logic
│   └── image_service.dart        │
│   └── detection_service.dart    │
│                                 │
├── providers/                    │
│   └── app_providers.dart ──────┤ Dependency Injection
│                                 │
└── features/detection/screens/
    ├── camera_screen.dart ──────┤ UI Layer
    ├── result_screen.dart       │
    └── history_screen.dart ─────┘
```

## Testing Points

```
                  ┌────────────────────┐
                  │ Flutter App        │
                  │ (Camera Screen)    │
                  └────────┬───────────┘
                           │
         ┌─────────────────┼─────────────────┐
         │                 │                 │
         ▼                 ▼                 ▼
    TEST 1:          TEST 2:           TEST 3:
    Happy Path       Network Error     Timeout
         │                 │                 │
    Pick photo        No backend       Slow backend
         │            running          (>30s delay)
    Click Analisis       │                 │
         │            ✓ Error msg      ✓ Error msg
    ✓ Loading       ✓ No crash        ✓ No crash
         │
    ✓ Backend
    receives
         │
    ✓ Parse JSON
         │
    ✓ Display
    Results
```

## Dependency Tree

```
CameraScreen (UI)
       │
       ├─ depends on: ImageService
       ├─ depends on: ApiDetectionService
       ├─ depends on: AppConstants
       └─ depends on: Riverpod

ApiDetectionService (Service)
       │
       ├─ depends on: AppConstants (URL, timeout)
       ├─ depends on: PredictionResult (model)
       └─ depends on: http package (networking)

ResultScreen (UI)
       │
       └─ depends on: PredictionResult (data)
```

## State Transitions

```
CameraScreen States:
    ┌─────────────────┐
    │   IDLE          │ (Initial)
    │ _isProcessing   │
    │ = false         │
    └────────┬────────┘
             │
             │ User selects image
             │
    ┌────────▼────────┐
    │  IMAGE_SELECTED │
    │ Show preview    │
    └────────┬────────┘
             │
             │ Click "Analisis"
             │
    ┌────────▼────────┐
    │  LOADING        │ (Await API)
    │ _isProcessing   │
    │ = true          │
    │ Button disabled │
    └────────┬────────┘
             │
        ┌────┴────┐
        │         │
        ▼         ▼
   SUCCESS    ERROR
        │         │
        │    ┌────▼────┐
        │    │ Error   │
        │    │ SnackBar│
        │    └─────────┘
        │
   ┌────▼───────────┐
   │ Navigate to    │
   │ ResultScreen   │
   │ (pass result)  │
   └────────────────┘
```

---

This visual reference helps understand the complete integration at a glance!
