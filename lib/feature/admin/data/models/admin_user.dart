class AdminUser {
  final String id;
  final String email;
  final String name;
  final String plan; // Free, Premium
  final int uploadCount;
  final int aiUsageCount;
  final int audioGeneratedCount;
  final DateTime createdAt;
  final DateTime? lastActive;
  final bool isBanned;
  final int totalTokensUsed;
  final double estimatedCost;
  final int totalBooks;
  final int totalBooksSold;
  final int totalBooksBought;
  final int totalPdfsUploaded;
  final int totalAudioConverted;

  AdminUser({
    required this.id,
    required this.email,
    required this.name,
    required this.plan,
    required this.uploadCount,
    required this.aiUsageCount,
    required this.audioGeneratedCount,
    required this.createdAt,
    this.lastActive,
    this.isBanned = false,
    this.totalTokensUsed = 0,
    this.estimatedCost = 0.0,
    this.totalBooks = 0,
    this.totalBooksSold = 0,
    this.totalBooksBought = 0,
    this.totalPdfsUploaded = 0,
    this.totalAudioConverted = 0,
  });

  factory AdminUser.fromMap(String id, Map<String, dynamic> data) {
    return AdminUser(
      id: id,
      email: data['email'] ?? '',
      name: data['name'] ?? '',
      plan: data['plan'] ?? 'Free',
      uploadCount: data['uploadCount'] ?? 0,
      aiUsageCount: data['aiUsageCount'] ?? 0,
      audioGeneratedCount: data['audioGeneratedCount'] ?? 0,
      createdAt: (data['createdAt'] as dynamic)?.toDate() ?? DateTime.now(),
      lastActive: (data['lastActive'] as dynamic)?.toDate(),
      isBanned: data['isBanned'] ?? false,
      totalTokensUsed: data['totalTokensUsed'] ?? 0,
      estimatedCost: (data['estimatedCost'] ?? 0.0).toDouble(),
      totalBooks: data['totalBooks'] ?? 0,
      totalBooksSold: data['totalBooksSold'] ?? 0,
      totalBooksBought: data['totalBooksBought'] ?? 0,
      totalPdfsUploaded: data['totalPdfsUploaded'] ?? 0,
      totalAudioConverted: data['totalAudioConverted'] ?? 0,
    );
  }

  Map<String, dynamic> toMap() => {
    'email': email,
    'name': name,
    'plan': plan,
    'uploadCount': uploadCount,
    'aiUsageCount': aiUsageCount,
    'audioGeneratedCount': audioGeneratedCount,
    'createdAt': createdAt,
    'lastActive': lastActive,
    'isBanned': isBanned,
    'totalTokensUsed': totalTokensUsed,
    'estimatedCost': estimatedCost,
    'totalPdfsUploaded': totalPdfsUploaded,
    'totalAudioConverted': totalAudioConverted,
  };
}
