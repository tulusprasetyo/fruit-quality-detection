# Backend API Integration Guide

## Flutter → Backend Communication

### Setup di Flutter

```dart
import 'package:http/http.dart' as http;
import 'dart:typed_data';

class FruitDetectionService {
  static const String _baseUrl = 'http://10.0.2.2:8000'; // Android emulator
  // static const String _baseUrl = 'http://localhost:8000'; // iOS simulator / physical device

  static Future<Map<String, dynamic>> detectFruit(Uint8List imageBytes, String filename) async {
    try {
      final uri = Uri.parse('$_baseUrl/api/detect');
      final request = http.MultipartRequest('POST', uri);

      request.files.add(
        http.MultipartFile.fromBytes(
          'file',
          imageBytes,
          filename: filename,
          contentType: MediaType('image', 'jpeg'), // atau 'png', 'webp'
        ),
      );

      final response = await request.send();

      if (response.statusCode == 200) {
        final responseData = await response.stream.bytesToString();
        return jsonDecode(responseData);
      } else {
        throw Exception('API Error: ${response.statusCode}');
      }
    } catch (e) {
      print('Error: $e');
      rethrow;
    }
  }
}
```

### Usage Example

```dart
// Get image dari camera atau gallery
final imageBytes = await image.readAsBytes();

// Send ke backend
final result = await FruitDetectionService.detectFruit(imageBytes, 'fruit.jpg');

// Handle response
if (result['status'] == 'success') {
  final data = result['data'];
  print('Fruit: ${data['fruit']}');
  print('Quality: ${data['quality']}');
  print('Confidence: ${data['confidence']}%');
  print('Recommendation: ${data['recommendation']}');
}
```

## API Response Format

Setiap endpoint mengembalikan response dalam format yang konsisten.

### Success Response

```json
{
  "status": "success",
  "data": {
    "fruit": "Banana",
    "quality": "Fresh",
    "confidence": 96.4,
    "recommendation": "Siap dijual"
  },
  "message": null
}
```

### Error Response

```json
{
  "detail": "File type 'text/plain' not allowed. Allowed types: image/jpeg, image/png, image/webp"
}
```

## Network Configuration

### Android Emulator (10.0.2.2)

Gunakan IP `10.0.2.2` untuk mengakses localhost dari Android emulator:

- Backend: `http://10.0.2.2:8000`
- Flutter app should use: `http://10.0.2.2:8000/api/detect`

### iOS Simulator

Gunakan `localhost` atau IP address machine:

- Backend: `http://localhost:8000`
- Flutter app should use: `http://localhost:8000/api/detect`

### Physical Device

Gunakan IP address machine di local network:

- Cari IP address Anda: `ipconfig` (Windows) atau `ifconfig` (Linux/Mac)
- Contoh: `http://192.168.1.100:8000`
- Flutter app should use: `http://192.168.1.100:8000/api/detect`

## Timeout & Retry Logic

```dart
final response = await request.send().timeout(
  Duration(seconds: 30),
  onTimeout: () => throw TimeoutException('API request timeout'),
);
```

## Error Handling

```dart
try {
  final result = await FruitDetectionService.detectFruit(imageBytes, 'fruit.jpg');
  // Process result
} on TimeoutException {
  print('Request timeout');
} on SocketException {
  print('No internet connection');
} catch (e) {
  print('Error: $e');
}
```
