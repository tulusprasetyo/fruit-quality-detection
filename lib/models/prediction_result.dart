/// Model untuk hasil prediksi dari backend FastAPI
/// Sesuai dengan response contract dari POST /api/detect
class PredictionResult {
  final String fruit;
  final String quality; // Status kualitas: Fresh, Ripe, Overripe, Defective
  final double confidence; // 0.0 - 100.0 (percentage)
  final String recommendation; // Rekomendasi dari backend

  PredictionResult({
    required this.fruit,
    required this.quality,
    required this.confidence,
    required this.recommendation,
  });

  /// Parse dari JSON response backend
  /// Backend mengembalikan:
  /// {
  ///   "status": "success",
  ///   "data": {
  ///     "fruit": "Banana",
  ///     "quality": "Fresh",
  ///     "confidence": 96.4,
  ///     "recommendation": "Siap dijual"
  ///   }
  /// }
  factory PredictionResult.fromJson(Map<String, dynamic> json) {
    final data = json['data'] as Map<String, dynamic>? ?? json;

    return PredictionResult(
      fruit: data['fruit'] as String? ?? 'Unknown',
      quality: data['quality'] as String? ?? 'Unknown',
      confidence: (data['confidence'] as num?)?.toDouble() ?? 0.0,
      recommendation: data['recommendation'] as String? ?? 'No recommendation',
    );
  }

  /// Convert ke JSON untuk storage atau debugging
  Map<String, dynamic> toJson() => {
        'fruit': fruit,
        'quality': quality,
        'confidence': confidence,
        'recommendation': recommendation,
      };

  /// Get confidence sebagai string dengan format 0.0%
  String get confidencePercentage => '${confidence.toStringAsFixed(1)}%';

  /// Copy with method untuk update sebagian field
  PredictionResult copyWith({
    String? fruit,
    String? quality,
    double? confidence,
    String? recommendation,
  }) {
    return PredictionResult(
      fruit: fruit ?? this.fruit,
      quality: quality ?? this.quality,
      confidence: confidence ?? this.confidence,
      recommendation: recommendation ?? this.recommendation,
    );
  }

  @override
  String toString() =>
      'PredictionResult(fruit: $fruit, quality: $quality, confidence: $confidence, recommendation: $recommendation)';
}
