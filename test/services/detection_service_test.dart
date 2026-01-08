import 'dart:typed_data';

import 'package:flutter_test/flutter_test.dart';

import 'package:roboflow/services/detection_service.dart';

void main() {
  group('MockDetectionService', () {
    late MockDetectionService detectionService;

    setUp(() {
      detectionService = MockDetectionService();
    });

    test('detectFruit returns valid DetectionResult', () async {
      final imageBytes = [0, 1, 2, 3, 4]; // Mock image bytes

      final result = await detectionService.detectFruit(
        Uint8List.fromList(imageBytes),
      );

      expect(result, isNotNull);
      expect(result.fruitName, isNotEmpty);
      expect(result.status, isNotEmpty);
      expect(result.confidence, greaterThanOrEqualTo(0));
      expect(result.confidence, lessThanOrEqualTo(1));
    });

    test('detectFruit result has valid ID and timestamp', () async {
      final imageBytes = [0, 1, 2, 3, 4];

      final result = await detectionService.detectFruit(
        Uint8List.fromList(imageBytes),
      );

      expect(result.id, isNotEmpty);
      expect(result.timestamp, isNotNull);
      expect(
          result.timestamp.isBefore(DateTime.now().add(Duration(seconds: 1))),
          true);
    });

    test('saveDetection adds result to history', () async {
      final imageBytes = [0, 1, 2, 3, 4];

      final result = await detectionService.detectFruit(
        Uint8List.fromList(imageBytes),
      );

      await detectionService.saveDetection(result);

      final history = await detectionService.getHistory();
      expect(history, isNotEmpty);
    });

    test('deleteDetection removes result from history', () async {
      final imageBytes = [0, 1, 2, 3, 4];

      final result1 = await detectionService.detectFruit(
        Uint8List.fromList(imageBytes),
      );
      await detectionService.saveDetection(result1);

      final result2 = await detectionService.detectFruit(
        Uint8List.fromList(imageBytes),
      );
      await detectionService.saveDetection(result2);

      var history = await detectionService.getHistory();
      expect(history.length, greaterThanOrEqualTo(2));

      await detectionService.deleteDetection(result1.id);

      history = await detectionService.getHistory();
      expect(history.any((r) => r.id == result1.id), false);
    });

    test('clearHistory removes all results', () async {
      final imageBytes = [0, 1, 2, 3, 4];

      final result1 = await detectionService.detectFruit(
        Uint8List.fromList(imageBytes),
      );
      await detectionService.saveDetection(result1);

      final result2 = await detectionService.detectFruit(
        Uint8List.fromList(imageBytes),
      );
      await detectionService.saveDetection(result2);

      await detectionService.clearHistory();

      final history = await detectionService.getHistory();
      expect(history.isEmpty, true);
    });

    test('getHistory returns results in reverse order (newest first)',
        () async {
      final imageBytes = [0, 1, 2, 3, 4];

      await Future.delayed(Duration(milliseconds: 100));
      final result1 = await detectionService.detectFruit(
        Uint8List.fromList(imageBytes),
      );
      await detectionService.saveDetection(result1);

      await Future.delayed(Duration(milliseconds: 100));
      final result2 = await detectionService.detectFruit(
        Uint8List.fromList(imageBytes),
      );
      await detectionService.saveDetection(result2);

      final history = await detectionService.getHistory();
      expect(history[0].timestamp.isAfter(history[1].timestamp), true);
    });
  });
}
