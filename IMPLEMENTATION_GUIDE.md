# Model Integration Guide

Panduan lengkap untuk mengintegrasikan ML model ke dalam aplikasi Fruit Quality Detection.

## 🎯 Overview

Saat ini, aplikasi menggunakan **mock implementations** dari `DetectionService` dan `ImageService`. Dokumen ini menjelaskan cara menggantinya dengan implementasi real.

## 📋 Integrasi Checklist

- [ ] Setup model inference (TFLite, ONNX, atau HTTP API)
- [ ] Implement real `DetectionService`
- [ ] Implement real `ImageService` dengan camera
- [ ] Update providers
- [ ] Test dengan real data
- [ ] Optimize performance
- [ ] Add error handling & validation
- [ ] Update documentation

## 🔄 Service Architecture

### Current Architecture

```
User Interface
     ↓
Riverpod Providers
     ↓
Services (Abstract)
     ├─ ImageService (Mock)
     └─ DetectionService (Mock)
     ↓
Mock Data / Hardcoded Results
```

### Target Architecture

```
User Interface
     ↓
Riverpod Providers
     ↓
Services (Abstract)
     ├─ ImageService (Real)
     │   ├─ Camera capture
     │   ├─ Image processing
     │   └─ Permission handling
     └─ DetectionService (Real)
         ├─ Model inference
         ├─ Result parsing
         └─ Error handling
     ↓
ML Model / Backend API
```

## 🖼️ Option 1: On-Device ML Model (TensorFlow Lite)

### Step 1: Setup TFLite

**1.1 Add dependencies** ke `pubspec.yaml`:

```yaml
dependencies:
  tflite_flutter: ^0.10.0
  image: ^4.0.0
```

**1.2 Add model files** ke `assets/models/`:

- `fruit_detection_model.tflite`
- `fruit_detection_labels.txt`

**1.3 Update pubspec.yaml** untuk assets:

```yaml
flutter:
  assets:
    - assets/models/fruit_detection_model.tflite
    - assets/models/fruit_detection_labels.txt
```

### Step 2: Implement TFLite Detection Service

```dart
import 'package:tflite_flutter/tflite_flutter.dart';
import 'package:image/image.dart' as img;

class TFLiteDetectionService implements DetectionService {
  late Interpreter _interpreter;
  List<String> _labels = [];

  TFLiteDetectionService() {
    _initialize();
  }

  Future<void> _initialize() async {
    try {
      // Load model
      _interpreter = await Interpreter.fromAsset(
        'assets/models/fruit_detection_model.tflite',
      );

      // Load labels
      final labelString = await rootBundle.loadString(
        'assets/models/fruit_detection_labels.txt',
      );
      _labels = labelString.split('\n').map((l) => l.trim()).toList();

      print('TFLite model loaded successfully');
    } catch (e) {
      print('Error loading TFLite model: $e');
    }
  }

  @override
  Future<DetectionResult> detectFruit(Uint8List imageBytes) async {
    try {
      // Decode image
      img.Image? image = img.decodeImage(imageBytes);
      if (image == null) throw Exception('Failed to decode image');

      // Preprocess: Resize to model input size (e.g., 224x224)
      img.Image resized = img.copyResize(
        image,
        width: 224,
        height: 224,
      );

      // Convert to raw data for model
      List<List<List<num>>> imageData = _imageToTensorData(resized);

      // Prepare output buffer
      List<List<num>> output = List.generate(
        1,
        (_) => List.filled(_labels.length, 0.0),
      );

      // Run inference
      _interpreter.run(imageData, output);

      // Parse results
      final confidences = output[0];
      int maxIndex = 0;
      double maxConfidence = confidences[0] as double;

      for (int i = 1; i < confidences.length; i++) {
        if (confidences[i] as double > maxConfidence) {
          maxConfidence = confidences[i] as double;
          maxIndex = i;
        }
      }

      final fruitName = _labels[maxIndex];
      final status = _determineStatus(maxConfidence);
      final recommendation = _getRecommendation(fruitName, status);

      return DetectionResult(
        id: const Uuid().v4(),
        fruitName: fruitName,
        status: status,
        confidence: maxConfidence,
        timestamp: DateTime.now(),
        recommendation: recommendation,
      );
    } catch (e) {
      print('Error during detection: $e');
      rethrow;
    }
  }

  List<List<List<num>>> _imageToTensorData(img.Image image) {
    // Convert image pixels to tensor format (normalized 0-1)
    var tensorData = <List<List<num>>>[];
    var imageData = <List<num>>[];

    for (var y = 0; y < image.height; y++) {
      var rowData = <num>[];
      for (var x = 0; x < image.width; x++) {
        var pixel = image.getPixelSafe(x, y);
        rowData.add(pixel.r as num / 255.0);
        rowData.add(pixel.g as num / 255.0);
        rowData.add(pixel.b as num / 255.0);
      }
      imageData.add(rowData);
    }

    tensorData.add(imageData);
    return tensorData;
  }

  String _determineStatus(double confidence) {
    // Determine status based on confidence score
    if (confidence >= 0.9) return 'Fresh';
    if (confidence >= 0.75) return 'Ripe';
    if (confidence >= 0.6) return 'Overripe';
    return 'Defective';
  }

  String _getRecommendation(String fruitName, String status) {
    // Return contextual recommendation
    switch (status) {
      case 'Fresh':
        return '$fruitName segar. Siap untuk dijual atau dikonsumsi langsung.';
      case 'Ripe':
        return '$fruitName matang optimal. Baik untuk konsumsi immediate atau pengolahan.';
      case 'Overripe':
        return '$fruitName terlalu matang. Pisahkan untuk pengolahan khusus atau kompos.';
      case 'Defective':
        return '$fruitName rusak atau bermasalah. Pisahkan dari batch yang baik.';
      default:
        return 'Verifikasi hasil secara manual.';
    }
  }

  @override
  Future<List<DetectionResult>> getHistory() async {
    // Implement dengan local database (Hive, SQLite, dll)
    // For now, return empty list
    return [];
  }

  @override
  Future<void> saveDetection(DetectionResult result) async {
    // Save ke local database
  }

  @override
  Future<void> deleteDetection(String id) async {
    // Delete dari local database
  }

  @override
  Future<void> clearHistory() async {
    // Clear all from local database
  }

  void dispose() {
    _interpreter.close();
  }
}
```

## 🌐 Option 2: API Backend Integration

### Step 1: Create HTTP Client

```dart
import 'package:http/http.dart' as http;

class ApiDetectionService implements DetectionService {
  final String baseUrl;
  final http.Client _httpClient;

  ApiDetectionService({
    this.baseUrl = AppConstants.apiBaseUrl,
    http.Client? httpClient,
  }) : _httpClient = httpClient ?? http.Client();

  @override
  Future<DetectionResult> detectFruit(Uint8List imageBytes) async {
    try {
      // Create multipart request
      var request = http.MultipartRequest(
        'POST',
        Uri.parse('$baseUrl${AppConstants.detectEndpoint}'),
      );

      // Add image file
      request.files.add(
        http.MultipartFile.fromBytes(
          'image',
          imageBytes,
          filename: 'fruit.jpg',
        ),
      );

      // Send request
      var response = await request.send();

      if (response.statusCode == 200) {
        final responseBody = await response.stream.bytesToString();
        final jsonData = json.decode(responseBody);

        return _parseDetectionResponse(jsonData);
      } else {
        throw Exception('API Error: ${response.statusCode}');
      }
    } catch (e) {
      print('Error calling detection API: $e');
      rethrow;
    }
  }

  DetectionResult _parseDetectionResponse(Map<String, dynamic> json) {
    return DetectionResult(
      id: json['id'] ?? const Uuid().v4(),
      fruitName: json['fruit_name'] ?? 'Unknown',
      status: json['status'] ?? 'Unknown',
      confidence: (json['confidence'] as num?)?.toDouble() ?? 0.0,
      timestamp: DateTime.now(),
      recommendation: json['recommendation'],
      details: Map<String, double>.from(json['details'] ?? {}),
    );
  }

  @override
  Future<List<DetectionResult>> getHistory() async {
    try {
      final response = await _httpClient.get(
        Uri.parse('$baseUrl${AppConstants.historyEndpoint}'),
      );

      if (response.statusCode == 200) {
        final jsonData = json.decode(response.body) as List;
        return jsonData
            .map((item) => DetectionResult.fromJson(item))
            .toList();
      }
      return [];
    } catch (e) {
      print('Error fetching history: $e');
      return [];
    }
  }

  @override
  Future<void> saveDetection(DetectionResult result) async {
    // Save via API
    try {
      await _httpClient.post(
        Uri.parse('$baseUrl${AppConstants.historyEndpoint}'),
        headers: {'Content-Type': 'application/json'},
        body: json.encode(result.toJson()),
      );
    } catch (e) {
      print('Error saving detection: $e');
    }
  }

  @override
  Future<void> deleteDetection(String id) async {
    try {
      await _httpClient.delete(
        Uri.parse('$baseUrl${AppConstants.historyEndpoint}/$id'),
      );
    } catch (e) {
      print('Error deleting detection: $e');
    }
  }

  @override
  Future<void> clearHistory() async {
    try {
      await _httpClient.delete(
        Uri.parse('$baseUrl${AppConstants.historyEndpoint}'),
      );
    } catch (e) {
      print('Error clearing history: $e');
    }
  }
}
```

### Step 2: Update Provider

```dart
// Di app_providers.dart
final detectionServiceProvider = Provider<DetectionService>((ref) {
  return ApiDetectionService(
    baseUrl: 'https://your-api.com/api/v1',
  );
  // Or:
  // return TFLiteDetectionService();
});
```

## 📸 Real Camera Implementation

### Step 1: Add Dependencies

```yaml
dependencies:
  camera: ^0.10.8
  permission_handler: ^11.4.0
```

### Step 2: Implement Camera Service

```dart
import 'package:camera/camera.dart';
import 'package:permission_handler/permission_handler.dart';

class CameraImageService implements ImageService {
  late CameraController _cameraController;
  List<CameraDescription>? _cameras;

  @override
  Future<bool> requestCameraPermission() async {
    final status = await Permission.camera.request();
    return status.isGranted;
  }

  @override
  Future<bool> hasCameraPermission() async {
    final status = await Permission.camera.status;
    return status.isGranted;
  }

  Future<void> initializeCamera() async {
    _cameras = await availableCameras();

    if (_cameras!.isEmpty) {
      throw Exception('No cameras available');
    }

    final firstCamera = _cameras!.first;

    _cameraController = CameraController(
      firstCamera,
      ResolutionPreset.high,
      enableAudio: false,
    );

    await _cameraController.initialize();
  }

  @override
  Future<XFile?> capturePhoto() async {
    try {
      final image = await _cameraController.takePicture();
      return image;
    } catch (e) {
      print('Error capturing photo: $e');
      return null;
    }
  }

  @override
  Future<XFile?> pickImage() async {
    final ImagePicker picker = ImagePicker();
    return await picker.pickImage(source: ImageSource.gallery);
  }

  @override
  Future<Uint8List?> getImageBytes(String filePath) async {
    try {
      final file = File(filePath);
      return await file.readAsBytes();
    } catch (e) {
      print('Error reading image: $e');
      return null;
    }
  }

  CameraController? getController() => _cameraController;

  @override
  void dispose() {
    _cameraController.dispose();
  }
}
```

## 🗄️ Local Database Integration

### Option: Using Hive

```dart
import 'package:hive/hive.dart';

class LocalDetectionService implements DetectionService {
  static const String boxName = 'detections';
  late Box<DetectionResult> _box;

  Future<void> initialize() async {
    Hive.registerAdapter(DetectionResultAdapter());
    _box = await Hive.openBox<DetectionResult>(boxName);
  }

  @override
  Future<void> saveDetection(DetectionResult result) async {
    await _box.put(result.id, result);
  }

  @override
  Future<void> deleteDetection(String id) async {
    await _box.delete(id);
  }

  @override
  Future<List<DetectionResult>> getHistory() async {
    return _box.values.toList().reversed.toList();
  }

  @override
  Future<void> clearHistory() async {
    await _box.clear();
  }

  // Other methods...
}
```

## ✅ Testing Integration

```dart
void main() {
  group('Real Detection Service', () {
    late RealDetectionService service;

    setUpAll(() {
      service = RealDetectionService();
      // Initialize model or API
    });

    test('detectFruit returns valid result', () async {
      final imageBytes = [...]; // Load real test image
      final result = await service.detectFruit(imageBytes);

      expect(result.fruitName, isNotEmpty);
      expect(result.confidence, greaterThanOrEqualTo(0));
      expect(result.confidence, lessThanOrEqualTo(1));
    });

    test('performance is acceptable', () async {
      final imageBytes = [...];
      final stopwatch = Stopwatch()..start();

      await service.detectFruit(imageBytes);

      stopwatch.stop();
      expect(stopwatch.elapsedMilliseconds, lessThan(3000));
    });
  });
}
```

## 🚀 Deployment Checklist

- [ ] Model optimized untuk mobile
- [ ] Error handling lengkap
- [ ] Fallback mechanism untuk failures
- [ ] Logging & monitoring setup
- [ ] Performance profiling done
- [ ] Security review completed
- [ ] Tests passing (unit + integration)
- [ ] Documentation updated
- [ ] Version bump & release notes

## 📊 Performance Optimization Tips

1. **Image Preprocessing**

   - Resize sebelum inference (224x224 typical)
   - Normalize pixel values (0-1 atau -1 to 1)
   - Cache preprocessing results

2. **Model Quantization**

   - Use int8 quantization untuk faster inference
   - Reduce model size untuk faster loading

3. **Caching**

   - Cache detection results locally
   - Avoid redundant API calls

4. **Async Operations**
   - Keep inference off main thread
   - Use compute() untuk heavy operations

```dart
// Use compute for heavy processing
final result = await compute(
  _detectFruitInBackground,
  imageBytes,
);

DetectionResult _detectFruitInBackground(Uint8List imageBytes) {
  // Heavy computation here
  return result;
}
```

## 🔗 Useful Resources

- [TensorFlow Lite Flutter](https://www.tensorflow.org/lite/guide/flutter)
- [Camera Package](https://pub.dev/packages/camera)
- [HTTP Package](https://pub.dev/packages/http)
- [Hive Database](https://hive.io/)
- [Riverpod Documentation](https://riverpod.dev)

---

**Ready to integrate?** Choose your approach above and follow the step-by-step guide!
