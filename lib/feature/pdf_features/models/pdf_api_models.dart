// PDF API Models
// Dart models for PDF feature API communication

import 'dart:typed_data';
import 'package:json_annotation/json_annotation.dart';

part 'pdf_api_models.g.dart';

// Enums
enum LanguageCode { en, bn }

String languageCodeToString(LanguageCode code) {
  return code.toString().split('.').last;
}

LanguageCode stringToLanguageCode(String str) {
  return LanguageCode.values.firstWhere(
    (e) => e.toString().split('.').last == str,
    orElse: () => LanguageCode.en,
  );
}

enum DetailLevel { short, medium, detailed }

String detailLevelToString(DetailLevel level) {
  return level.toString().split('.').last;
}

// =======================
// Requests
// =======================

@JsonSerializable()
class AudioRequest {
  final String pdfPath;
  final String language;
  final double speedRate;
  final String? voiceCode;

  AudioRequest({
    required this.pdfPath,
    this.language = 'en',
    this.speedRate = 1.0,
    this.voiceCode,
  });

  factory AudioRequest.fromJson(Map<String, dynamic> json) =>
      _$AudioRequestFromJson(json);

  Map<String, dynamic> toJson() => _$AudioRequestToJson(this);
}

@JsonSerializable()
class NotesRequest {
  final String pdfPath;
  final String language;
  final String detailLevel;

  NotesRequest({
    required this.pdfPath,
    this.language = 'en',
    this.detailLevel = 'medium',
  });

  factory NotesRequest.fromJson(Map<String, dynamic> json) =>
      _$NotesRequestFromJson(json);

  Map<String, dynamic> toJson() => _$NotesRequestToJson(this);
}

// =======================
// Responses
// =======================

@JsonSerializable()
class AudioResponse {
  final String status;
  final String? audioUrl;
  @JsonKey(ignore: true)
  final Uint8List? audioFile;
  final double? duration;
  final String language;
  final String? message;

  AudioResponse({
    required this.status,
    this.audioUrl,
    this.audioFile,
    this.duration,
    required this.language,
    this.message,
  });

  factory AudioResponse.fromJson(Map<String, dynamic> json) =>
      _$AudioResponseFromJson(json);

  Map<String, dynamic> toJson() => _$AudioResponseToJson(this);

  bool get isSuccess => status == 'success';
}

@JsonSerializable()
class Note {
  final String heading;
  final String content;
  @JsonKey(defaultValue: [])
  final List<String> keyPoints;

  Note({
    required this.heading,
    required this.content,
    this.keyPoints = const [],
  });

  factory Note.fromJson(Map<String, dynamic> json) => _$NoteFromJson(json);

  Map<String, dynamic> toJson() => _$NoteToJson(this);
}

@JsonSerializable()
class NotesResponse {
  final String status;
  @JsonKey(defaultValue: [])
  final List<Note> notes;
  final String? summary;
  final String language;
  final String? message;

  NotesResponse({
    required this.status,
    this.notes = const [],
    this.summary,
    required this.language,
    this.message,
  });

  factory NotesResponse.fromJson(Map<String, dynamic> json) =>
      _$NotesResponseFromJson(json);

  Map<String, dynamic> toJson() => _$NotesResponseToJson(this);

  bool get isSuccess => status == 'success';
}

@JsonSerializable()
class PDFUploadResponse {
  final String status;
  final String? text; // This will be the file path
  final int? pages;
  final String? message;

  PDFUploadResponse({
    required this.status,
    this.text,
    this.pages,
    this.message,
  });

  factory PDFUploadResponse.fromJson(Map<String, dynamic> json) =>
      _$PDFUploadResponseFromJson(json);

  Map<String, dynamic> toJson() => _$PDFUploadResponseToJson(this);

  bool get isSuccess => status == 'success';
}

@JsonSerializable()
class ErrorResponse {
  final String status;
  final String message;
  final String? errorCode;

  ErrorResponse({
    this.status = 'error',
    required this.message,
    this.errorCode,
  });

  factory ErrorResponse.fromJson(Map<String, dynamic> json) =>
      _$ErrorResponseFromJson(json);

  Map<String, dynamic> toJson() => _$ErrorResponseToJson(this);
}
