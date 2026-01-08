import 'package:intl/intl.dart';

/// Model untuk hasil deteksi buah
class DetectionResult {
  final String id;
  final String fruitName;
  final String status; // 'Fresh', 'Ripe', 'Overripe', 'Defective'
  final double confidence; // 0.0 - 1.0
  final String? imagePath;
  final DateTime timestamp;
  final String? recommendation;
  final Map<String, double>? details; // Detail prediksi lainnya

  DetectionResult({
    required this.id,
    required this.fruitName,
    required this.status,
    required this.confidence,
    this.imagePath,
    required this.timestamp,
    this.recommendation,
    this.details,
  });

  /// Convert to JSON
  Map<String, dynamic> toJson() => {
        'id': id,
        'fruitName': fruitName,
        'status': status,
        'confidence': confidence,
        'imagePath': imagePath,
        'timestamp': timestamp.toIso8601String(),
        'recommendation': recommendation,
        'details': details,
      };

  /// Create dari JSON
  factory DetectionResult.fromJson(Map<String, dynamic> json) {
    return DetectionResult(
      id: json['id'],
      fruitName: json['fruitName'],
      status: json['status'],
      confidence: json['confidence'],
      imagePath: json['imagePath'],
      timestamp: DateTime.parse(json['timestamp']),
      recommendation: json['recommendation'],
      details: Map<String, double>.from(json['details'] ?? {}),
    );
  }

  /// Get confidence sebagai persentase string
  String get confidencePercentage =>
      '${(confidence * 100).toStringAsFixed(1)}%';

  /// Get formatted timestamp
  String get formattedDate {
    return DateFormat('d MMM yyyy, HH:mm', 'id_ID').format(timestamp);
  }

  /// Get rekomendasi berdasarkan status
  String get statusRecommendation {
    switch (status) {
      case 'Fresh':
        return 'Siap untuk dijual atau digunakan';
      case 'Ripe':
        return 'Optimal untuk konsumsi segera';
      case 'Overripe':
        return 'Sebaiknya dipisahkan untuk pengolahan';
      case 'Defective':
        return 'Sebaiknya dibuang atau diproses khusus';
      default:
        return recommendation ?? 'Perlu verifikasi manual';
    }
  }

  /// Copy with method
  DetectionResult copyWith({
    String? id,
    String? fruitName,
    String? status,
    double? confidence,
    String? imagePath,
    DateTime? timestamp,
    String? recommendation,
    Map<String, double>? details,
  }) {
    return DetectionResult(
      id: id ?? this.id,
      fruitName: fruitName ?? this.fruitName,
      status: status ?? this.status,
      confidence: confidence ?? this.confidence,
      imagePath: imagePath ?? this.imagePath,
      timestamp: timestamp ?? this.timestamp,
      recommendation: recommendation ?? this.recommendation,
      details: details ?? this.details,
    );
  }
}
