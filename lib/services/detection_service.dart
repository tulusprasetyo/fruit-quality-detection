import 'dart:typed_data';
import 'package:uuid/uuid.dart';
import '../models/detection_result.dart';

/// Abstract service untuk deteksi buah menggunakan ML model
abstract class DetectionService {
  /// Deteksi buah dari image bytes
  /// Returns DetectionResult dengan fruit name, status, confidence
  Future<DetectionResult> detectFruit(Uint8List imageBytes);

  /// Get historical detections
  Future<List<DetectionResult>> getHistory();

  /// Save detection result ke local storage
  Future<void> saveDetection(DetectionResult result);

  /// Delete detection dari history
  Future<void> deleteDetection(String id);

  /// Clear all history
  Future<void> clearHistory();
}

/// Mock implementation untuk DetectionService
/// Mengembalikan hardcoded results untuk development/testing
class MockDetectionService implements DetectionService {
  final List<DetectionResult> _mockHistory = [];

  // Mock fruit detection database
  static final _mockFruits = [
    {
      'name': 'Apel',
      'status': 'Fresh',
      'confidence': 0.92,
      'recommendation': 'Apel segar, siap untuk dijual',
    },
    {
      'name': 'Pisang',
      'status': 'Ripe',
      'confidence': 0.88,
      'recommendation': 'Pisang matang, optimal untuk konsumsi',
    },
    {
      'name': 'Jeruk',
      'status': 'Fresh',
      'confidence': 0.85,
      'recommendation': 'Jeruk segar, siap untuk dijual',
    },
    {
      'name': 'Mangga',
      'status': 'Overripe',
      'confidence': 0.91,
      'recommendation': 'Mangga terlalu matang, pisahkan untuk pengolahan',
    },
    {
      'name': 'Strawberry',
      'status': 'Fresh',
      'confidence': 0.89,
      'recommendation': 'Strawberry segar, siap untuk dijual',
    },
  ];

  @override
  Future<DetectionResult> detectFruit(Uint8List imageBytes) async {
    // Simulate network/processing delay
    await Future.delayed(const Duration(seconds: 2));

    // Random mock result dari list
    final randomIndex = DateTime.now().microsecond % _mockFruits.length;
    final mockFruit = _mockFruits[randomIndex];

    final result = DetectionResult(
      id: const Uuid().v4(),
      fruitName: mockFruit['name'] as String,
      status: mockFruit['status'] as String,
      confidence: mockFruit['confidence'] as double,
      timestamp: DateTime.now(),
      recommendation: mockFruit['recommendation'] as String,
      imagePath: null, // In real implementation, save image
    );

    // Save ke mock history
    _mockHistory.add(result);

    return result;
  }

  @override
  Future<List<DetectionResult>> getHistory() async {
    // Simulate delay
    await Future.delayed(const Duration(milliseconds: 500));
    return List.from(_mockHistory.reversed);
  }

  @override
  Future<void> saveDetection(DetectionResult result) async {
    // Simulate delay
    await Future.delayed(const Duration(milliseconds: 300));
    if (!_mockHistory.any((r) => r.id == result.id)) {
      _mockHistory.add(result);
    }
  }

  @override
  Future<void> deleteDetection(String id) async {
    // Simulate delay
    await Future.delayed(const Duration(milliseconds: 300));
    _mockHistory.removeWhere((r) => r.id == id);
  }

  @override
  Future<void> clearHistory() async {
    // Simulate delay
    await Future.delayed(const Duration(milliseconds: 300));
    _mockHistory.clear();
  }

  // Helper untuk testing - get mock history tanpa delay
  List<DetectionResult> getMockHistorySync() => List.from(_mockHistory);
}
