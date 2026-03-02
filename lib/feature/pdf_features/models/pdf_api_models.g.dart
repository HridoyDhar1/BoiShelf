// GENERATED CODE - DO NOT MODIFY BY HAND

part of 'pdf_api_models.dart';

// **************************************************************************
// JsonSerializableGenerator
// **************************************************************************

AudioRequest _$AudioRequestFromJson(Map<String, dynamic> json) => AudioRequest(
  pdfPath: json['pdfPath'] as String,
  language: json['language'] as String? ?? 'en',
  speedRate: (json['speedRate'] as num?)?.toDouble() ?? 1.0,
  voiceCode: json['voiceCode'] as String?,
);

Map<String, dynamic> _$AudioRequestToJson(AudioRequest instance) =>
    <String, dynamic>{
      'pdfPath': instance.pdfPath,
      'language': instance.language,
      'speedRate': instance.speedRate,
      'voiceCode': instance.voiceCode,
    };

NotesRequest _$NotesRequestFromJson(Map<String, dynamic> json) => NotesRequest(
  pdfPath: json['pdfPath'] as String,
  language: json['language'] as String? ?? 'en',
  detailLevel: json['detailLevel'] as String? ?? 'medium',
);

Map<String, dynamic> _$NotesRequestToJson(NotesRequest instance) =>
    <String, dynamic>{
      'pdfPath': instance.pdfPath,
      'language': instance.language,
      'detailLevel': instance.detailLevel,
    };

AudioResponse _$AudioResponseFromJson(Map<String, dynamic> json) =>
    AudioResponse(
      status: json['status'] as String,
      audioUrl: json['audioUrl'] as String?,
      duration: (json['duration'] as num?)?.toDouble(),
      language: json['language'] as String,
      message: json['message'] as String?,
    );

Map<String, dynamic> _$AudioResponseToJson(AudioResponse instance) =>
    <String, dynamic>{
      'status': instance.status,
      'audioUrl': instance.audioUrl,
      'duration': instance.duration,
      'language': instance.language,
      'message': instance.message,
    };

Note _$NoteFromJson(Map<String, dynamic> json) => Note(
  heading: json['heading'] as String,
  content: json['content'] as String,
  keyPoints:
      (json['keyPoints'] as List<dynamic>?)?.map((e) => e as String).toList() ??
      [],
);

Map<String, dynamic> _$NoteToJson(Note instance) => <String, dynamic>{
  'heading': instance.heading,
  'content': instance.content,
  'keyPoints': instance.keyPoints,
};

NotesResponse _$NotesResponseFromJson(Map<String, dynamic> json) =>
    NotesResponse(
      status: json['status'] as String,
      notes:
          (json['notes'] as List<dynamic>?)
              ?.map((e) => Note.fromJson(e as Map<String, dynamic>))
              .toList() ??
          [],
      summary: json['summary'] as String?,
      language: json['language'] as String,
      message: json['message'] as String?,
    );

Map<String, dynamic> _$NotesResponseToJson(NotesResponse instance) =>
    <String, dynamic>{
      'status': instance.status,
      'notes': instance.notes,
      'summary': instance.summary,
      'language': instance.language,
      'message': instance.message,
    };

PDFUploadResponse _$PDFUploadResponseFromJson(Map<String, dynamic> json) =>
    PDFUploadResponse(
      status: json['status'] as String,
      text: json['text'] as String?,
      pages: (json['pages'] as num?)?.toInt(),
      message: json['message'] as String?,
    );

Map<String, dynamic> _$PDFUploadResponseToJson(PDFUploadResponse instance) =>
    <String, dynamic>{
      'status': instance.status,
      'text': instance.text,
      'pages': instance.pages,
      'message': instance.message,
    };

ErrorResponse _$ErrorResponseFromJson(Map<String, dynamic> json) =>
    ErrorResponse(
      status: json['status'] as String? ?? 'error',
      message: json['message'] as String,
      errorCode: json['errorCode'] as String?,
    );

Map<String, dynamic> _$ErrorResponseToJson(ErrorResponse instance) =>
    <String, dynamic>{
      'status': instance.status,
      'message': instance.message,
      'errorCode': instance.errorCode,
    };
