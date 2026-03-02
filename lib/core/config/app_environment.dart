import 'package:flutter/foundation.dart';

/// Application Environment Configuration
/// Handles different backend URLs for development, staging, and production
class AppEnvironment {
  /// Backend API Base URL - changes based on environment
  static const String backendBaseUrl = kDebugMode
      ? 'http://10.0.2.2:8000' // Android emulator - points to host machine
      : 'https://api.boishelf.com'; // Production server URL

  /// Alternative URLs for different environments
  static const String _developmentUrl = 'http://10.0.2.2:8000';
  static const String _stagingUrl = 'https://staging-api.boishelf.com';
  static const String _productionUrl = 'https://api.boishelf.com';

  /// Get backend URL based on build mode
  static String getBackendUrl() {
    return backendBaseUrl;
  }

  /// PDF API endpoints
  static String get pdfUploadEndpoint => '$backendBaseUrl/api/pdf/upload';
  static String get pdfExtractEndpoint => '$backendBaseUrl/api/pdf/extract';
  static String get pdfAudioEndpoint => '$backendBaseUrl/api/pdf/audio';
  static String get pdfNotesEndpoint => '$backendBaseUrl/api/pdf/notes';
  static String get pdfHealthEndpoint => '$backendBaseUrl/api/pdf/health';

  /// Health check URLs
  static String get healthCheckUrl => '$backendBaseUrl/health';
  static String get detailedHealthCheckUrl => '$backendBaseUrl/health/detailed';

  /// Request timeouts (in milliseconds)
  static const int connectTimeout = 30000;
  static const int receiveTimeout = 120000;
  static const int sendTimeout = 30000;

  /// Retry settings
  static const int maxRetries = 3;
  static const int retryDelayMs = 1000;

  /// File upload settings
  static const int maxFileSizeBytes = 100 * 1024 * 1024; // 100MB
  static const List<String> allowedFileTypes = ['pdf'];

  /// PDF Processing settings
  static const int maxPdfChunkSize = 4000; // Characters per chunk
  static const double minAudioSpeed = 0.5;
  static const double maxAudioSpeed = 2.0;
  static const double defaultAudioSpeed = 1.0;

  /// Supported languages
  static const Map<String, String> supportedLanguages = {
    'en': 'English',
    'bn': 'Bengali (বাংলা)',
  };

  /// Supported audio detail levels
  static const List<String> detailLevels = ['short', 'medium', 'detailed'];

  /// Is in debug/development mode
  static bool get isDebugMode => kDebugMode;

  /// Is in production mode
  static bool get isProduction => !kDebugMode;
}
