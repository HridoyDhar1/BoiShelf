enum ProcessType { textExtraction, aiGeneration, audioGeneration }

class AIProcessingLog {
  final String id;
  final String pdfId;
  final String userId;
  final ProcessType type;
  final int tokensUsed;
  final Duration processingTime;
  final bool success;
  final String? errorMessage;
  final double estimatedCost;
  final DateTime timestamp;

  AIProcessingLog({
    required this.id,
    required this.pdfId,
    required this.userId,
    required this.type,
    required this.tokensUsed,
    required this.processingTime,
    required this.success,
    this.errorMessage,
    required this.estimatedCost,
    required this.timestamp,
  });

  factory AIProcessingLog.fromMap(String id, Map<String, dynamic> data) {
    return AIProcessingLog(
      id: id,
      pdfId: data['pdfId'] ?? '',
      userId: data['userId'] ?? '',
      type: ProcessType.values.byName(data['type'] ?? 'textExtraction'),
      tokensUsed: data['tokensUsed'] ?? 0,
      processingTime: Duration(milliseconds: data['processingTimeMs'] ?? 0),
      success: data['success'] ?? false,
      errorMessage: data['errorMessage'],
      estimatedCost: (data['estimatedCost'] ?? 0.0).toDouble(),
      timestamp: _parseTimestamp(data['timestamp']) ?? DateTime.now(),
    );
  }

  static DateTime? _parseTimestamp(dynamic value) {
    if (value == null) return null;
    if (value is DateTime) return value;
    if (value is String) {
      try {
        return DateTime.parse(value);
      } catch (e) {
        return null;
      }
    }
    return null;
  }

  Map<String, dynamic> toMap() => {
    'pdfId': pdfId,
    'userId': userId,
    'type': type.name,
    'tokensUsed': tokensUsed,
    'processingTimeMs': processingTime.inMilliseconds,
    'success': success,
    'errorMessage': errorMessage,
    'estimatedCost': estimatedCost,
    'timestamp': timestamp,
  };
}
