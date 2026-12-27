class QuizAttemptRecord {
  final String id;
  final String collectionName;
  final String title;
  final int bestScore;
  final int latestScore;
  final int totalQuestions;
  final int bestTotalQuestions;
  final double bestPercentage;
  final double latestPercentage;
  final bool passed;
  final int attempts;
  final DateTime lastAttemptAt;

  QuizAttemptRecord({
    required this.id,
    required this.collectionName,
    required this.title,
    required this.bestScore,
    required this.latestScore,
    required this.totalQuestions,
    required this.bestTotalQuestions,
    required this.bestPercentage,
    required this.latestPercentage,
    required this.passed,
    required this.attempts,
    required this.lastAttemptAt,
  });

  Map<String, dynamic> toMap() {
    return {
      'id': id,
      'collectionName': collectionName,
      'title': title,
      'bestScore': bestScore,
      'latestScore': latestScore,
      'totalQuestions': totalQuestions,
      'bestTotalQuestions': bestTotalQuestions,
      'bestPercentage': bestPercentage,
      'latestPercentage': latestPercentage,
      'passed': passed,
      'attempts': attempts,
      'lastAttemptAt': lastAttemptAt.toIso8601String(),
    };
  }

  factory QuizAttemptRecord.fromMap(Map<String, dynamic> map) {
    final total = (map['totalQuestions'] as num?)?.toInt() ?? 0;
    final bestScore = (map['bestScore'] as num?)?.toInt() ?? 0;
    final latestScore = (map['latestScore'] as num?)?.toInt() ?? bestScore;
    final bestPercentage = (map['bestPercentage'] as num?)?.toDouble() ??
        (total > 0 ? (bestScore / total) * 100.0 : 0.0);
    final latestPercentage = (map['latestPercentage'] as num?)?.toDouble() ??
        (total > 0 ? (latestScore / total) * 100.0 : 0.0);

    return QuizAttemptRecord(
      id: map['id']?.toString() ?? '',
      collectionName: map['collectionName']?.toString() ?? '',
      title: map['title']?.toString() ?? '',
      bestScore: bestScore,
      latestScore: latestScore,
      totalQuestions: total,
      bestTotalQuestions: (map['bestTotalQuestions'] as num?)?.toInt() ?? total,
      bestPercentage: bestPercentage,
      latestPercentage: latestPercentage,
      passed: map['passed'] as bool? ?? (bestPercentage >= 70.0),
      attempts: (map['attempts'] as num?)?.toInt() ?? 1,
      lastAttemptAt: DateTime.tryParse(map['lastAttemptAt']?.toString() ?? '') ??
          DateTime.now(),
    );
  }
}

class TopicProgressSummary {
  final String collectionName;
  final int totalSubtopics;
  final int attemptedSubtopics;
  final int passedSubtopics;
  final double averageScore;
  final double progress;
  final bool isCompleted;
  final List<SubtopicProgressItem> subtopics;

  TopicProgressSummary({
    required this.collectionName,
    required this.totalSubtopics,
    required this.attemptedSubtopics,
    required this.passedSubtopics,
    required this.averageScore,
    required this.progress,
    required this.isCompleted,
    required this.subtopics,
  });
}

class SubtopicProgressItem {
  final String documentId;
  final String title;
  final QuizAttemptRecord? record;

  SubtopicProgressItem({
    required this.documentId,
    required this.title,
    required this.record,
  });

  bool get isAttempted => record != null;
  bool get isPassed => record?.passed ?? false;
}

class LevelProgressItem {
  final int levelIndex;
  final int levelNumber;
  final String title;
  final String description;
  final String category;
  final QuizAttemptRecord? record;

  LevelProgressItem({
    required this.levelIndex,
    required this.levelNumber,
    required this.title,
    required this.description,
    required this.category,
    required this.record,
  });

  bool get isAttempted => record != null;
  bool get isPassed => record?.passed ?? false;
}

class OverallProgressSummary {
  final double overallProgress; // 0.0 to 1.0
  final double overallScoreAverage; // 0.0 to 100.0
  final String rankTitle;
  final int totalSubtopics;
  final int attemptedSubtopics;
  final int passedSubtopics;
  final double topicProgress; // 0.0 to 1.0
  final double topicAverageScore; // 0.0 to 100.0
  final int totalLevels;
  final int attemptedLevels;
  final int passedLevels;
  final double levelProgress; // 0.0 to 1.0
  final double levelAverageScore; // 0.0 to 100.0
  final int completedTopicsCount;
  final int totalTopicsCount;
  final int totalAttempts;
  final List<TopicProgressSummary> topicSummaries;
  final List<LevelProgressItem> levelSummaries;
  final DateTime? lastActivityAt;

  OverallProgressSummary({
    required this.overallProgress,
    required this.overallScoreAverage,
    required this.rankTitle,
    required this.totalSubtopics,
    required this.attemptedSubtopics,
    required this.passedSubtopics,
    required this.topicProgress,
    required this.topicAverageScore,
    required this.totalLevels,
    required this.attemptedLevels,
    required this.passedLevels,
    required this.levelProgress,
    required this.levelAverageScore,
    required this.completedTopicsCount,
    required this.totalTopicsCount,
    required this.totalAttempts,
    required this.topicSummaries,
    required this.levelSummaries,
    required this.lastActivityAt,
  });

  int get overallPercentage => (overallProgress * 100).round().clamp(0, 100);
  int get topicPercentage => (topicProgress * 100).round().clamp(0, 100);
  int get levelPercentage => (levelProgress * 100).round().clamp(0, 100);
}
