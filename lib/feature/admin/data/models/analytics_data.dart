class AnalyticsData {
  final List<BookAnalytics> topBooks;
  final List<TopicAnalytics> topTopics;
  final List<DailyActiveUsers> dailyActiveUsers;
  final double audioUsagePercentage;
  final double retentionRate;

  AnalyticsData({
    required this.topBooks,
    required this.topTopics,
    required this.dailyActiveUsers,
    required this.audioUsagePercentage,
    required this.retentionRate,
  });

  factory AnalyticsData.empty() => AnalyticsData(
    topBooks: [],
    topTopics: [],
    dailyActiveUsers: [],
    audioUsagePercentage: 0.0,
    retentionRate: 0.0,
  );
}

class BookAnalytics {
  final String bookId;
  final String bookName;
  final int uploadCount;
  final int aiRequestCount;

  BookAnalytics({
    required this.bookId,
    required this.bookName,
    required this.uploadCount,
    required this.aiRequestCount,
  });
}

class TopicAnalytics {
  final String topic;
  final int generatedCount;
  final double averageLength;

  TopicAnalytics({
    required this.topic,
    required this.generatedCount,
    required this.averageLength,
  });
}

class DailyActiveUsers {
  final DateTime date;
  final int count;

  DailyActiveUsers({required this.date, required this.count});
}
