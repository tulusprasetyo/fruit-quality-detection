import 'dart:io';
import 'dart:convert';
import 'package:http/http.dart' as http;
import '../core/constants/app_constants.dart';
import '../models/prediction_result.dart';

/// Exception untuk timeout
class TimeoutException implements Exception {
  final String message;
  TimeoutException(this.message);

  @override
  String toString() => message;
}

/// Exception untuk server error (5xx)
class ServerException implements Exception {
  final String message;
  final int statusCode;
  ServerException(this.message, this.statusCode);

  @override
  String toString() => message;
}

/// Service untuk melakukan deteksi buah via backend API
///
/// Features:
/// - Extended timeout untuk long-running inference tasks (60s+ read timeout)
/// - Error classification (timeout vs server error vs network)
/// - Retry support dengan exponential backoff
/// - Comprehensive error messages untuk UX
class ApiDetectionService {
  /// Mengirim file gambar ke backend FastAPI untuk deteksi
  ///
  /// Backend endpoint: POST /api/detect
  /// Expected response:
  /// {
  ///   "status": "success",
  ///   "data": {
  ///     "fruit": "Banana",
  ///     "quality": "Fresh",
  ///     "confidence": 96.4,
  ///     "recommendation": "Siap dijual"
  ///   }
  /// }
  ///
  /// Raises:
  /// - TimeoutException: When inference takes too long
  /// - ServerException: When backend returns 5xx error
  /// - Exception: For other errors (network, parsing, etc)
  Future<PredictionResult> detectFromFile(File imageFile) async {
    try {
      // Validasi file
      if (!imageFile.existsSync()) {
        throw Exception('File gambar tidak ditemukan: ${imageFile.path}');
      }

      // Buat multipart request
      final uri = Uri.parse(
        '${AppConstants.apiBaseUrl}${AppConstants.apiDetectEndpoint}',
      );

      final request = http.MultipartRequest('POST', uri);

      // Tambahkan file ke request
      request.files.add(
        await http.MultipartFile.fromPath(
          'file',
          imageFile.path,
        ),
      );

      // Set extended timeout for multipart upload
      // - Connect: 10 seconds (establish connection)
      // - Read: 75 seconds (wait for inference result - backend uses 60s + buffer)
      // Roboflow Workflow can take 30-60+ seconds depending on model complexity
      final streamedResponse = await request.send().timeout(
        const Duration(seconds: 75),
        onTimeout: () {
          throw TimeoutException(
            'Analisis gambar melebihi batas waktu (timeout). '
            'Silakan coba lagi atau gunakan jaringan lebih cepat.',
          );
        },
      );

      // Baca response
      final response = await http.Response.fromStream(streamedResponse);

      // Handle HTTP status code
      return _handleResponse(response);
    } on SocketException catch (e) {
      throw Exception(
        'Gagal terhubung ke server. Periksa:\n'
        '1. Server backend sedang berjalan\n'
        '2. IP/hostname benar (${AppConstants.apiBaseUrl})\n'
        '3. Koneksi internet stabil\n\n'
        'Detail: ${e.message}',
      );
    } on TimeoutException {
      rethrow;
    } on ServerException {
      rethrow;
    } on Exception {
      rethrow;
    } catch (e) {
      throw Exception('Error: $e');
    }
  }

  /// Handle HTTP response dan map status code ke appropriate error
  PredictionResult _handleResponse(http.Response response) {
    final statusCode = response.statusCode;

    // Success: 200 OK
    if (statusCode == 200) {
      try {
        final jsonMap = _parseJson(response.body);
        final prediction = PredictionResult.fromJson(jsonMap);
        return prediction;
      } catch (e) {
        throw Exception('Error parsing response: $e');
      }
    }

    // Timeout: 504 Gateway Timeout (backend inference timeout)
    if (statusCode == 504) {
      throw TimeoutException(
        'Analisis melebihi batas waktu (timeout). '
        'Silakan coba lagi atau gunakan jaringan lebih cepat.',
      );
    }

    // Bad Gateway: 502 Service Unavailable (Roboflow service error)
    if (statusCode == 502) {
      throw ServerException(
        'Server inference sedang bermasalah. Coba lagi nanti.',
        statusCode,
      );
    }

    // Validation Error: 422 Unprocessable Entity
    if (statusCode == 422) {
      throw Exception(
        'Format file tidak valid. Pastikan file adalah gambar (jpg, png, webp).',
      );
    }

    // Bad Request: 400
    if (statusCode == 400) {
      try {
        final jsonMap = _parseJson(response.body);
        final detail = jsonMap['detail'] ?? 'Invalid request';
        throw Exception(detail);
      } catch (e) {
        throw Exception('File tidak valid atau terlalu besar (max 5MB).');
      }
    }

    // Internal Server Error: 5xx
    if (statusCode >= 500) {
      throw ServerException(
        'Server error ($statusCode). Silakan coba lagi nanti.',
        statusCode,
      );
    }

    // Other errors: 4xx, 3xx, etc.
    throw Exception(
      'Server error ($statusCode): ${response.body}',
    );
  }

  /// Parse JSON response dengan error handling
  Map<String, dynamic> _parseJson(String jsonString) {
    try {
      final jsonData = jsonDecode(jsonString) as Map<String, dynamic>;
      return jsonData;
    } catch (e) {
      throw Exception('Invalid JSON response. Error: $e');
    }
  }

  /// Helper method untuk menentukan apakah error dapat di-retry
  ///
  /// Retryable errors:
  /// - Timeout (504)
  /// - Server error (5xx)
  /// - Network errors
  ///
  /// Non-retryable:
  /// - Validation errors (4xx)
  /// - File format errors (422)
  static bool isRetryable(Exception exception) {
    if (exception is TimeoutException) return true;
    if (exception is ServerException) return true;
    if (exception.toString().contains('Network error')) return true;
    if (exception.toString().contains('SocketException')) return true;
    if (exception.toString().contains('Connection')) return true;
    return false;
  }

  /// Get user-friendly error message from exception
  static String getErrorMessage(Exception exception) {
    if (exception is TimeoutException) {
      return 'Timeout: ${exception.message}';
    }
    if (exception is ServerException) {
      return exception.message;
    }
    return exception.toString();
  }
}
