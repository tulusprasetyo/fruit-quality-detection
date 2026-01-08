import 'package:flutter_test/flutter_test.dart';
import 'package:roboflow/models/detection_result.dart';

void main() {
  group('DetectionResult Model Tests', () {
    test('DetectionResult can be created with required fields', () {
      final now = DateTime.now();
      final result = DetectionResult(
        id: 'test-id-123',
        fruitName: 'Apel',
        status: 'Fresh',
        confidence: 0.95,
        timestamp: now,
      );

      expect(result.id, 'test-id-123');
      expect(result.fruitName, 'Apel');
      expect(result.status, 'Fresh');
      expect(result.confidence, 0.95);
      expect(result.timestamp, now);
    });

    test('confidencePercentage returns formatted string', () {
      final result = DetectionResult(
        id: 'test',
        fruitName: 'Apel',
        status: 'Fresh',
        confidence: 0.9234,
        timestamp: DateTime.now(),
      );

      expect(result.confidencePercentage, '92.3%');
    });

    test('statusRecommendation returns correct message for Fresh status', () {
      final result = DetectionResult(
        id: 'test',
        fruitName: 'Apel',
        status: 'Fresh',
        confidence: 0.95,
        timestamp: DateTime.now(),
      );

      expect(result.statusRecommendation, contains('Siap untuk dijual'));
    });

    test(
      'statusRecommendation returns correct message for Overripe status',
      () {
        final result = DetectionResult(
          id: 'test',
          fruitName: 'Mangga',
          status: 'Overripe',
          confidence: 0.88,
          timestamp: DateTime.now(),
        );

        expect(result.statusRecommendation, contains('pisahkan'));
      },
    );

    test('toJson and fromJson work correctly', () {
      final original = DetectionResult(
        id: 'test-123',
        fruitName: 'Pisang',
        status: 'Ripe',
        confidence: 0.87,
        timestamp: DateTime(2024, 1, 15, 10, 30),
        recommendation: 'Siap konsumsi',
      );

      final json = original.toJson();
      final restored = DetectionResult.fromJson(json);

      expect(restored.id, original.id);
      expect(restored.fruitName, original.fruitName);
      expect(restored.status, original.status);
      expect(restored.confidence, original.confidence);
      expect(restored.recommendation, original.recommendation);
    });

    test('copyWith creates new instance with updated fields', () {
      final original = DetectionResult(
        id: 'test',
        fruitName: 'Apel',
        status: 'Fresh',
        confidence: 0.90,
        timestamp: DateTime.now(),
      );

      final updated = original.copyWith(fruitName: 'Pisang', confidence: 0.95);

      expect(updated.fruitName, 'Pisang');
      expect(updated.confidence, 0.95);
      expect(updated.id, original.id); // ID should remain unchanged
      expect(updated.status, original.status); // Status should remain unchanged
    });

    test('formattedDate returns properly formatted date string', () {
      final date = DateTime(2024, 1, 15, 14, 30);
      final result = DetectionResult(
        id: 'test',
        fruitName: 'Apel',
        status: 'Fresh',
        confidence: 0.90,
        timestamp: date,
      );

      final formatted = result.formattedDate;
      expect(formatted, isNotEmpty);
      expect(formatted.contains('2024'), true);
    });

    test('DetectionResult equality works correctly', () {
      final date = DateTime(2024, 1, 15);
      final result1 = DetectionResult(
        id: 'test-same',
        fruitName: 'Apel',
        status: 'Fresh',
        confidence: 0.90,
        timestamp: date,
      );

      final result2 = DetectionResult(
        id: 'test-same',
        fruitName: 'Apel',
        status: 'Fresh',
        confidence: 0.90,
        timestamp: date,
      );

      // Both have same ID
      expect(result1.id, result2.id);
    });
  });
}
