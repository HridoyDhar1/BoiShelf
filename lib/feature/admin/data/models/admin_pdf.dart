enum ProcessingStatus { pending, processing, completed, failed }

class AdminPDF {
  final String id;
  final String fileName;
  final String uploadedBy;
  final String uploaderEmail;
  final int pageCount;
  final ProcessingStatus status;
  final DateTime uploadedAt;
  final DateTime? processedAt;
  final double fileSizeInMB;
  final String? errorMessage;
  final bool isDeleted;
  final String? flagReason; // For content moderation

  AdminPDF({
    required this.id,
    required this.fileName,
    required this.uploadedBy,
    required this.uploaderEmail,
    required this.pageCount,
    required this.status,
    required this.uploadedAt,
    this.processedAt,
    required this.fileSizeInMB,
    this.errorMessage,
    this.isDeleted = false,
    this.flagReason,
  });

  factory AdminPDF.fromMap(String id, Map<String, dynamic> data) {
    return AdminPDF(
      id: id,
      fileName: data['fileName'] ?? '',
      uploadedBy: data['uploadedBy'] ?? '',
      uploaderEmail: data['uploaderEmail'] ?? '',
      pageCount: data['pageCount'] ?? 0,
      status: ProcessingStatus.values.byName(data['status'] ?? 'pending'),
      uploadedAt: (data['uploadedAt'] as dynamic)?.toDate() ?? DateTime.now(),
      processedAt: (data['processedAt'] as dynamic)?.toDate(),
      fileSizeInMB: (data['fileSizeInMB'] ?? 0.0).toDouble(),
      errorMessage: data['errorMessage'],
      isDeleted: data['isDeleted'] ?? false,
      flagReason: data['flagReason'],
    );
  }

  Map<String, dynamic> toMap() => {
    'fileName': fileName,
    'uploadedBy': uploadedBy,
    'uploaderEmail': uploaderEmail,
    'pageCount': pageCount,
    'status': status.name,
    'uploadedAt': uploadedAt,
    'processedAt': processedAt,
    'fileSizeInMB': fileSizeInMB,
    'errorMessage': errorMessage,
    'isDeleted': isDeleted,
    'flagReason': flagReason,
  };
}
