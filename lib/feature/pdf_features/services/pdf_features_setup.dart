// PDF Features Setup
// Configuration and initialization for PDF features in the chatbot

import 'package:book/feature/pdf_features/services/pdf_api_client.dart';
import 'package:book/feature/pdf_features/controllers/pdf_audio_controller.dart';
import 'package:book/feature/pdf_features/controllers/pdf_notes_controller.dart';

/// PDF Features Setup class for easy initialization
class PDFFeaturesSetup {
  static final PDFFeaturesSetup _instance = PDFFeaturesSetup._internal();

  late PDFApiClient apiClient;
  late PDFAudioController audioController;
  late PDFNotesController notesController;

  PDFFeaturesSetup._internal();

  factory PDFFeaturesSetup() {
    return _instance;
  }

  /// Initialize PDF Features with backend URL
  void initialize({required String backendUrl}) {
    // Initialize API Client
    apiClient = PDFApiClient(baseUrl: backendUrl);

    // Initialize Controllers
    audioController = PDFAudioController(apiClient: apiClient);
    notesController = PDFNotesController(apiClient: apiClient);
  }

  /// Check if services are initialized
  bool get isInitialized => true;

  /// Dispose all resources
  void dispose() {
    audioController.dispose();
    apiClient.dispose();
  }

  /// Health check for all services
  Future<bool> healthCheck() async {
    try {
      return await apiClient.healthCheck();
    } catch (e) {
      print('Health check failed: $e');
      return false;
    }
  }
}

// Singleton instance
final pdfSetup = PDFFeaturesSetup();

/// Configuration helper class for PDF Features
class PDFConfig {
  // Backend URLs
  static const String defaultLocalBackendUrl = 'http://localhost:8000';
  static const String defaultProductionBackendUrl =
      'https://api.your-domain.com';

  // Feature flags
  static const bool enableAudioConversion = true;
  static const bool enableNotesGeneration = true;

  // Supported languages
  static const List<String> supportedLanguages = ['en', 'bn'];

  // Audio settings
  static const List<double> audioSpeeds = [0.5, 1.0, 1.5, 2.0];
  static const double defaultAudioSpeed = 1.0;

  // Notes detail levels
  static const List<String> notesDetailLevels = ['short', 'medium', 'detailed'];
  static const String defaultNotesDetailLevel = 'medium';

  // Timeouts
  static const Duration apiTimeout = Duration(seconds: 300);

  /// Get backend URL based on environment
  static String getBackendUrl({required bool isProduction, String? customUrl}) {
    if (customUrl != null) {
      return customUrl;
    }
    return isProduction ? defaultProductionBackendUrl : defaultLocalBackendUrl;
  }
}
