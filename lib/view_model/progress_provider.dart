import 'dart:convert';

import 'package:flutter/foundation.dart';
import 'package:shared_preferences/shared_preferences.dart';

import '../model/level_wise_quiz_date.dart';
import '../model/progress_model.dart';
import '../model/topic_data.dart';

class ProgressProvider extends ChangeNotifier {
  static const String _storageKey = 'learning_progress_v1';
  static const double passingPercentage = 70.0;

  Map<String, QuizAttemptRecord> _topicQuizRecords = {};
  Map<String, QuizAttemptRecord> _levelQuizRecords = {};
  bool _isLoaded = false;

  ProgressProvider() {
    loadProgress();
  }

  bool get isLoaded => _isLoaded;
  Map<String, QuizAttemptRecord> get topicQuizRecords =>
      Map.unmodifiable(_topicQuizRecords);
  Map<String, QuizAttemptRecord> get levelQuizRecords =>
      Map.unmodifiable(_levelQuizRecords);

  Future<void> loadProgress() async {
    try {
      final prefs = await SharedPreferences.getInstance();
      final raw = prefs.getString(_storageKey);

      if (raw != null && raw.isNotEmpty) {
        final decoded = json.decode(raw) as Map<String, dynamic>;

        final topicMap = decoded['topicQuizzes'] as Map<String, dynamic>?;
        if (topicMap != null) {
          _topicQuizRecords = topicMap.map((key, value) {
            return MapEntry(
              key,
              QuizAttemptRecord.fromMap(
                Map<String, dynamic>.from(value as Map),
              ),
            );
          });
        }

        final levelMap = decoded['levelQuizzes'] as Map<String, dynamic>?;
        if (levelMap != null) {
          _levelQuizRecords = levelMap.map((key, value) {
            return MapEntry(
              key,
              QuizAttemptRecord.fromMap(
                Map<String, dynamic>.from(value as Map),
              ),
            );
          });
        }
      }
    } catch (e) {
      debugPrint('Error loading progress: $e');
    } finally {
      _isLoaded = true;
      notifyListeners();
    }
  }

  Future<void> _saveProgress() async {
    try {
      final prefs = await SharedPreferences.getInstance();
      final payload = {
        'topicQuizzes': _topicQuizRecords.map((k, v) => MapEntry(k, v.toMap())),
        'levelQuizzes': _levelQuizRecords.map((k, v) => MapEntry(k, v.toMap())),
      };
      await prefs.setString(_storageKey, json.encode(payload));
    } catch (e) {
      debugPrint('Error saving progress: $e');
    }
  }

  /// Key helpers ensure stable matching even when Firebase content grows.
  static String makeSubtopicKey(String collectionName, String documentId) {
    final c = collectionName.trim();
    final d = documentId.trim();
    if (c.isEmpty) return d;
    return '$c::$d';
  }

  static String makeLevelKey(LevelQuizLevel level) {
    final normalizedTitle = level.title.trim().toLowerCase();
    if (normalizedTitle.isNotEmpty) return normalizedTitle;
    return 'level_${level.level}';
  }

  /// Returns true if this attempt achieved a new personal best percentage.
  Future<bool> recordTopicQuizResult({
    required String collectionName,
    required String documentId,
    required String title,
    required int score,
    required int totalQuestions,
  }) async {
    if (totalQuestions <= 0) return false;

    final percentage = (score / totalQuestions) * 100.0;
    final primaryKey = makeSubtopicKey(collectionName, documentId);
    final existing = _topicQuizRecords[primaryKey] ??
        _findTopicRecordFallback(collectionName, documentId);

    final isNewBest = existing == null || percentage > existing.bestPercentage;
    final bestPercentage = isNewBest ? percentage : existing.bestPercentage;
    final bestScore = isNewBest ? score : existing.bestScore;
    final bestTotal = isNewBest ? totalQuestions : existing.bestTotalQuestions;
    final passed = bestPercentage >= passingPercentage;

    // If an older record existed under a fallback key without collectionName,
    // upgrade it to the canonical key cleanly.
    if (collectionName.trim().isNotEmpty &&
        _topicQuizRecords.containsKey(documentId.trim()) &&
        documentId.trim() != primaryKey) {
      _topicQuizRecords.remove(documentId.trim());
    }

    _topicQuizRecords[primaryKey] = QuizAttemptRecord(
      id: documentId.trim(),
      collectionName: collectionName.trim(),
      title: title.trim().isNotEmpty ? title.trim() : documentId.trim(),
      bestScore: bestScore,
      latestScore: score,
      totalQuestions: totalQuestions,
      bestTotalQuestions: bestTotal,
      bestPercentage: bestPercentage,
      latestPercentage: percentage,
      passed: passed,
      attempts: (existing?.attempts ?? 0) + 1,
      lastAttemptAt: DateTime.now(),
    );

    notifyListeners();
    await _saveProgress();
    return existing != null && percentage > existing.bestPercentage;
  }

  /// Returns true if this attempt achieved a new personal best percentage.
  Future<bool> recordLevelQuizResult({
    required LevelQuizLevel level,
    required int score,
    required int totalQuestions,
  }) async {
    if (totalQuestions <= 0) return false;

    final key = makeLevelKey(level);
    final percentage = (score / totalQuestions) * 100.0;
    final existing = _levelQuizRecords[key];

    final isNewBest = existing == null || percentage > existing.bestPercentage;
    final bestPercentage = isNewBest ? percentage : existing.bestPercentage;
    final bestScore = isNewBest ? score : existing.bestScore;
    final bestTotal = isNewBest ? totalQuestions : existing.bestTotalQuestions;
    final passed = bestPercentage >= passingPercentage;

    _levelQuizRecords[key] = QuizAttemptRecord(
      id: key,
      collectionName: level.category.trim(),
      title: level.title.trim(),
      bestScore: bestScore,
      latestScore: score,
      totalQuestions: totalQuestions,
      bestTotalQuestions: bestTotal,
      bestPercentage: bestPercentage,
      latestPercentage: percentage,
      passed: passed,
      attempts: (existing?.attempts ?? 0) + 1,
      lastAttemptAt: DateTime.now(),
    );

    notifyListeners();
    await _saveProgress();
    return existing != null && percentage > existing.bestPercentage;
  }

  QuizAttemptRecord? getSubtopicRecord(
    String collectionName,
    String documentId,
  ) {
    final key = makeSubtopicKey(collectionName, documentId);
    return _topicQuizRecords[key] ??
        _findTopicRecordFallback(collectionName, documentId);
  }

  QuizAttemptRecord? _findTopicRecordFallback(
    String collectionName,
    String documentId,
  ) {
    final normalizedDoc = documentId.trim().toLowerCase();
    final direct = _topicQuizRecords[documentId.trim()];
    if (direct != null) return direct;

    for (final record in _topicQuizRecords.values) {
      if (record.id.trim().toLowerCase() == normalizedDoc) {
        if (collectionName.trim().isEmpty ||
            record.collectionName.trim().isEmpty ||
            record.collectionName.trim().toLowerCase() ==
                collectionName.trim().toLowerCase()) {
          return record;
        }
      }
    }
    return null;
  }

  QuizAttemptRecord? getLevelRecord(LevelQuizLevel level) {
    return _levelQuizRecords[makeLevelKey(level)];
  }

  TopicProgressSummary computeTopicSummary(TopicData topic) {
    final total = topic.documents.length;
    int attempted = 0;
    int passed = 0;
    double scoreSum = 0.0;
    final items = <SubtopicProgressItem>[];

    for (final sub in topic.documents) {
      final rec = getSubtopicRecord(topic.collectionName, sub.documentId);
      if (rec != null) {
        attempted++;
        scoreSum += rec.bestPercentage;
        if (rec.passed) passed++;
      }
      items.add(
        SubtopicProgressItem(
          documentId: sub.documentId,
          title: sub.title.isNotEmpty ? sub.title : sub.documentId,
          record: rec,
        ),
      );
    }

    final progress = total > 0 ? (passed / total).clamp(0.0, 1.0) : 0.0;
    final avg = attempted > 0 ? scoreSum / attempted : 0.0;

    return TopicProgressSummary(
      collectionName: topic.collectionName,
      totalSubtopics: total,
      attemptedSubtopics: attempted,
      passedSubtopics: passed,
      averageScore: avg,
      progress: progress,
      isCompleted: total > 0 && passed == total,
      subtopics: items,
    );
  }

  /// Dynamically evaluates overall progress from the live Firebase topics & levels.
  OverallProgressSummary evaluateOverall({
    required List<TopicData> topics,
    required List<LevelQuizLevel> levels,
  }) {
    final topicSummaries = <TopicProgressSummary>[];
    int totalSubtopics = 0;
    int attemptedSubtopics = 0;
    int passedSubtopics = 0;
    int completedTopics = 0;
    double topicScoreSum = 0.0;
    int totalAttempts = 0;
    DateTime? lastActivity;

    for (final topic in topics) {
      final summary = computeTopicSummary(topic);
      topicSummaries.add(summary);
      totalSubtopics += summary.totalSubtopics;
      attemptedSubtopics += summary.attemptedSubtopics;
      passedSubtopics += summary.passedSubtopics;
      if (summary.isCompleted) completedTopics++;

      for (final sub in summary.subtopics) {
        final rec = sub.record;
        if (rec != null) {
          topicScoreSum += rec.bestPercentage;
          totalAttempts += rec.attempts;
          if (lastActivity == null || rec.lastAttemptAt.isAfter(lastActivity)) {
            lastActivity = rec.lastAttemptAt;
          }
        }
      }
    }

    final levelSummaries = <LevelProgressItem>[];
    final totalLevels = levels.length;
    int attemptedLevels = 0;
    int passedLevels = 0;
    double levelScoreSum = 0.0;

    for (int i = 0; i < levels.length; i++) {
      final level = levels[i];
      final rec = getLevelRecord(level);
      if (rec != null) {
        attemptedLevels++;
        levelScoreSum += rec.bestPercentage;
        totalAttempts += rec.attempts;
        if (rec.passed) passedLevels++;
        if (lastActivity == null || rec.lastAttemptAt.isAfter(lastActivity)) {
          lastActivity = rec.lastAttemptAt;
        }
      }
      levelSummaries.add(
        LevelProgressItem(
          levelIndex: i,
          levelNumber: level.level > 0 ? level.level : (i + 1),
          title: level.title,
          description: level.description,
          category: level.category,
          record: rec,
        ),
      );
    }

    final topicProgress =
        totalSubtopics > 0 ? (passedSubtopics / totalSubtopics).clamp(0.0, 1.0) : 0.0;
    final topicAvg =
        attemptedSubtopics > 0 ? topicScoreSum / attemptedSubtopics : 0.0;

    final levelProgress =
        totalLevels > 0 ? (passedLevels / totalLevels).clamp(0.0, 1.0) : 0.0;
    final levelAvg = attemptedLevels > 0 ? levelScoreSum / attemptedLevels : 0.0;

    // Combined dynamic weighting: 60% Topic Quizzes + 40% Main Level Quizzes.
    // Gracefully falls back to 100% of whichever category exists.
    final double overallProgress;
    if (totalSubtopics > 0 && totalLevels > 0) {
      overallProgress = (topicProgress * 0.6) + (levelProgress * 0.4);
    } else if (totalSubtopics > 0) {
      overallProgress = topicProgress;
    } else if (totalLevels > 0) {
      overallProgress = levelProgress;
    } else {
      overallProgress = 0.0;
    }

    final totalAttempted = attemptedSubtopics + attemptedLevels;
    final overallAvg = totalAttempted > 0
        ? (topicScoreSum + levelScoreSum) / totalAttempted
        : 0.0;

    return OverallProgressSummary(
      overallProgress: overallProgress.clamp(0.0, 1.0),
      overallScoreAverage: overallAvg,
      rankTitle: _rankForProgress(overallProgress),
      totalSubtopics: totalSubtopics,
      attemptedSubtopics: attemptedSubtopics,
      passedSubtopics: passedSubtopics,
      topicProgress: topicProgress,
      topicAverageScore: topicAvg,
      totalLevels: totalLevels,
      attemptedLevels: attemptedLevels,
      passedLevels: passedLevels,
      levelProgress: levelProgress,
      levelAverageScore: levelAvg,
      completedTopicsCount: completedTopics,
      totalTopicsCount: topics.length,
      totalAttempts: totalAttempts,
      topicSummaries: topicSummaries,
      levelSummaries: levelSummaries,
      lastActivityAt: lastActivity,
    );
  }

  String _rankForProgress(double progress) {
    final pct = (progress * 100).round();
    if (pct >= 100) return 'Elite Defender';
    if (pct >= 75) return 'Cyber Specialist';
    if (pct >= 50) return 'Threat Hunter';
    if (pct >= 25) return 'Security Analyst';
    if (pct >= 1) return 'Cyber Novice';
    return 'Recruit';
  }

  Future<void> resetAllProgress() async {
    _topicQuizRecords.clear();
    _levelQuizRecords.clear();
    final prefs = await SharedPreferences.getInstance();
    await prefs.remove(_storageKey);
    notifyListeners();
  }
}
