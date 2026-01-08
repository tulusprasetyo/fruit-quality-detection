import 'package:flutter_riverpod/flutter_riverpod.dart';
import '../services/image_service.dart';
import '../services/detection_service.dart';
import '../services/api_detection_service.dart';
import '../models/detection_result.dart';

/// Provider untuk ImageService
final imageServiceProvider = Provider<ImageService>((ref) {
  return MockImageService();
});

/// Provider untuk API Detection Service (real implementation)
final apiDetectionServiceProvider = Provider<ApiDetectionService>((ref) {
  return ApiDetectionService();
});

/// Provider untuk DetectionService (mock untuk local history)
final detectionServiceProvider = Provider<DetectionService>((ref) {
  return MockDetectionService();
});

/// State untuk loading detection
final detectionLoadingProvider = StateProvider<bool>((ref) => false);

/// State untuk current detection result
final currentDetectionProvider = StateProvider<DetectionResult?>((ref) => null);

/// State untuk history
final detectionHistoryProvider = FutureProvider<List<DetectionResult>>((
  ref,
) async {
  final service = ref.watch(detectionServiceProvider);
  return service.getHistory();
});

/// State notifier untuk managing history dengan refresh capability
class HistoryNotifier extends StateNotifier<AsyncValue<List<DetectionResult>>> {
  final DetectionService _service;

  HistoryNotifier(this._service) : super(const AsyncValue.loading()) {
    _loadHistory();
  }

  Future<void> _loadHistory() async {
    state = const AsyncValue.loading();
    state = await AsyncValue.guard(() => _service.getHistory());
  }

  Future<void> refresh() => _loadHistory();

  Future<void> deleteDetection(String id) async {
    await _service.deleteDetection(id);
    await refresh();
  }

  Future<void> clearHistory() async {
    await _service.clearHistory();
    await refresh();
  }
}

/// Provider untuk history notifier
final historyNotifierProvider =
    StateNotifierProvider<HistoryNotifier, AsyncValue<List<DetectionResult>>>((
  ref,
) {
  final service = ref.watch(detectionServiceProvider);
  return HistoryNotifier(service);
});

/// Provider untuk selected tab di bottom navigation
final selectedTabProvider = StateProvider<int>((ref) => 0);

/// Provider untuk theme mode
final themeModeProvider = StateProvider<AppThemeMode>(
  (ref) => AppThemeMode.light,
);

enum AppThemeMode { light, dark }

/// Provider untuk app language
final languageProvider = StateProvider<String>((ref) => 'id');
