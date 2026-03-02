// PDF API Client
// Handles all communication with the backend PDF processing service

import 'package:dio/dio.dart';
import 'package:file_picker/file_picker.dart';
import 'package:book/feature/pdf_features/models/pdf_api_models.dart';
import 'dart:async';
import 'dart:developer' as developer;

class PDFApiClient {
  final String baseUrl;
  final Dio _dio;

  static const String _tag = 'PDFApiClient';

  PDFApiClient({
    required this.baseUrl,
    Dio? dio,
  }) : _dio = dio ?? _createDefaultDio(baseUrl);

  static Dio _createDefaultDio(String baseUrl) {
    return Dio(
      BaseOptions(
        baseUrl: baseUrl,
        connectTimeout: const Duration(seconds: 30),
        receiveTimeout: const Duration(seconds: 120),
        contentType: Headers.jsonContentType,
      ),
    );
  }

  /// Upload PDF file and get file path
  Future<PDFUploadResponse> uploadPDF(PlatformFile file) async {
    try {
      developer.log('Uploading PDF: ${file.name}', name: _tag);

      FormData formData = FormData.fromMap(
        {'file': await MultipartFile.fromFile(file.path!, filename: file.name)},
      );

      final response = await _dio.post<Map<String, dynamic>>(
        '/api/pdf/upload',
        data: formData,
        options: Options(
          contentType: 'multipart/form-data',
        ),
      );

      final result = PDFUploadResponse.fromJson(response.data ?? {});
      developer.log('PDF uploaded successfully: ${result.text}', name: _tag);
      return result;
    } on DioException catch (e) {
      developer.log('Error uploading PDF: ${e.message}', name: _tag);
      throw _handleDioError(e);
    }
  }

  /// Extract text from PDF
  Future<PDFUploadResponse> extractText(String pdfPath) async {
    try {
      developer.log('Extracting text from PDF: $pdfPath', name: _tag);

      final response = await _dio.get<Map<String, dynamic>>(
        '/api/pdf/extract',
        queryParameters: {'pdf_path': pdfPath},
      );

      final result = PDFUploadResponse.fromJson(response.data ?? {});
      developer.log('Text extracted. Pages: ${result.pages}', name: _tag);
      return result;
    } on DioException catch (e) {
      developer.log('Error extracting text: ${e.message}', name: _tag);
      throw _handleDioError(e);
    }
  }

  /// Convert PDF to audio
  Future<AudioResponse> convertToAudio({
    required String pdfPath,
    required String language,
    required double speedRate,
    String? voiceCode,
  }) async {
    try {
      developer.log(
        'Converting PDF to audio: $pdfPath (language: $language, speed: $speedRate)',
        name: _tag,
      );

      final request = AudioRequest(
        pdfPath: pdfPath,
        language: language,
        speedRate: speedRate,
        voiceCode: voiceCode,
      );

      final response = await _dio.post<Map<String, dynamic>>(
        '/api/pdf/audio',
        data: request.toJson(),
        onSendProgress: (sent, total) {
          developer.log('Upload progress: $sent/$total', name: _tag);
        },
        onReceiveProgress: (received, total) {
          developer.log('Download progress: $received/$total', name: _tag);
        },
      );

      final result = AudioResponse.fromJson(response.data ?? {});
      developer.log('Audio conversion completed', name: _tag);
      return result;
    } on DioException catch (e) {
      developer.log('Error converting to audio: ${e.message}', name: _tag);
      throw _handleDioError(e);
    }
  }

  /// Generate notes from PDF
  Future<NotesResponse> generateNotes({
    required String pdfPath,
    required String language,
    required String detailLevel,
  }) async {
    try {
      developer.log(
        'Generating notes from PDF: $pdfPath (level: $detailLevel)',
        name: _tag,
      );

      final request = NotesRequest(
        pdfPath: pdfPath,
        language: language,
        detailLevel: detailLevel,
      );

      final response = await _dio.post<Map<String, dynamic>>(
        '/api/pdf/notes',
        data: request.toJson(),
        onSendProgress: (sent, total) {
          developer.log('Upload progress: $sent/$total', name: _tag);
        },
      );

      final result = NotesResponse.fromJson(response.data ?? {});
      developer.log(
        'Notes generated successfully. Count: ${result.notes.length}',
        name: _tag,
      );
      return result;
    } on DioException catch (e) {
      developer.log('Error generating notes: ${e.message}', name: _tag);
      throw _handleDioError(e);
    }
  }

  /// Health check
  Future<bool> healthCheck() async {
    try {
      final response = await _dio.get('/api/pdf/health');
      return response.statusCode == 200;
    } catch (e) {
      developer.log('Health check failed: $e', name: _tag);
      return false;
    }
  }

  /// Handle Dio errors
  Exception _handleDioError(DioException error) {
    String message = 'Unknown error occurred';

    switch (error.type) {
      case DioExceptionType.connectionTimeout:
        message = 'Connection timeout. Please check your internet.';
        break;
      case DioExceptionType.sendTimeout:
        message = 'Request timeout. Please try again.';
        break;
      case DioExceptionType.receiveTimeout:
        message = 'Response timeout. Please try again.';
        break;
      case DioExceptionType.badResponse:
        message =
            'Server error: ${error.response?.statusCode} - ${error.response?.statusMessage}';
        break;
      case DioExceptionType.cancel:
        message = 'Request cancelled.';
        break;
      case DioExceptionType.unknown:
        message = 'Network error: ${error.message}';
        break;
      default:
        message = error.message ?? 'Unknown error';
    }

    developer.log('DioException: $message', name: _tag);
    return Exception(message);
  }

  /// Dispose resources
  void dispose() {
    _dio.close();
  }
}
