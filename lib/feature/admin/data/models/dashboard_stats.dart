class DashboardStats {
  final int totalUsers;
  final int premiumUsers;
  final int pdfsUploadedToday;
  final int aiRequestsToday;
  final int audioGeneratedToday;
  final double estimatedDailyCost;
  final int failedProcessingCount;
  final int activeUsersToday;
  final double totalMonthlyCost;
  final int totalTokensUsedThisMonth;
  final int totalBooks;

  DashboardStats({
    required this.totalUsers,
    required this.premiumUsers,
    required this.pdfsUploadedToday,
    required this.aiRequestsToday,
    required this.audioGeneratedToday,
    required this.estimatedDailyCost,
    required this.failedProcessingCount,
    required this.activeUsersToday,
    required this.totalMonthlyCost,
    required this.totalTokensUsedThisMonth,
    this.totalBooks = 0,
  });

  factory DashboardStats.empty() => DashboardStats(
    totalUsers: 0,
    premiumUsers: 0,
    pdfsUploadedToday: 0,
    aiRequestsToday: 0,
    audioGeneratedToday: 0,
    estimatedDailyCost: 0.0,
    failedProcessingCount: 0,
    activeUsersToday: 0,
    totalMonthlyCost: 0.0,
    totalTokensUsedThisMonth: 0,
    totalBooks: 0,
  );
}
