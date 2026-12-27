import 'package:flutter/material.dart';
import 'package:flutter_screenutil_plus/flutter_screenutil_plus.dart';
import 'package:lottie/lottie.dart';
import 'package:provider/provider.dart';

import '../ads/ads_init_utils.dart';
import '../ads/analytics_service.dart';
import '../l10n/app_localizations.dart';
import '../model/progress_model.dart';
import '../model/topic_data.dart';
import '../utils/app_colors.dart';
import '../utils/custom_appbar.dart';
import '../utils/globalVariables.dart';
import '../utils/navigation.dart';
import '../utils/progress_widgets.dart';
import '../view_model/fetch_data_provider.dart';
import '../view_model/level_quiz_provider.dart';
import '../view_model/progress_provider.dart';
import 'content_screen.dart';
import 'level_quiz_screen.dart' hide vSpace;
import 'premium_screen.dart';

class ProgressScreen extends StatefulWidget {
  const ProgressScreen({super.key});

  @override
  State<ProgressScreen> createState() => _ProgressScreenState();
}

class _ProgressScreenState extends State<ProgressScreen> {
  int _selectedTab = 0; // 0 = Topics, 1 = Level Quizzes
  final Set<String> _expandedTopics = {};

  @override
  void initState() {
    super.initState();
    FirebaseAnalyticsService.logEvent(eventName: 'CS_PROGRESS_SCREEN');
  }

  Future<void> _refreshAllData() async {
    final fetchProvider = context.read<FetchDataProvider>();
    final levelProvider = context.read<LevelQuizProvider>();
    final progressProvider = context.read<ProgressProvider>();

    await Future.wait([
      fetchProvider.fetchAllCollections(),
      levelProvider.fetchLevelQuizzes(),
      progressProvider.loadProgress(),
    ]);
  }

  String _formatLastActive(DateTime? date) {
    if (date == null) return 'No quiz attempts yet';
    final diff = DateTime.now().difference(date);
    if (diff.inMinutes < 1) return 'Active just now';
    if (diff.inHours < 1) return 'Active ${diff.inMinutes}m ago';
    if (diff.inDays < 1) return 'Active ${diff.inHours}h ago';
    if (diff.inDays == 1) return 'Active yesterday';
    return 'Active ${diff.inDays}d ago';
  }

  @override
  Widget build(BuildContext context) {
    final loc = AppLocalizations.of(context);
    return Scaffold(
      backgroundColor: AppColors.backgroundColor,
      body: Stack(
        children: [
          const CyberAmbientGlow(accentColor: Color(0xFF00B4D8)),
          Consumer3<ProgressProvider, FetchDataProvider, LevelQuizProvider>(
            builder: (context, progressProvider, fetchProvider, levelProvider, _) {
              final isInitialLoading = (fetchProvider.isLoading &&
                      fetchProvider.topics.isEmpty) ||
                  (levelProvider.isLoading && levelProvider.levels.isEmpty) ||
                  !progressProvider.isLoaded;

              if (isInitialLoading) {
                return Center(
                  child: Column(
                    mainAxisAlignment: MainAxisAlignment.center,
                    children: [
                      Lottie.asset('assets/home/lodder2.json', height: 260.h),
                      SizedBox(height: 20.h),
                      Text(
                        loc?.calculatingProgress ?? 'Calculating your progress...',
                        style: TextStyle(
                          color: Colors.white70,
                          fontSize: 42.sp,
                          fontFamily: 'sregular',
                        ),
                      ),
                    ],
                  ),
                );
              }

              final summary = progressProvider.evaluateOverall(
                topics: fetchProvider.topics,
                levels: levelProvider.levels,
              );

              return RefreshIndicator(
                onRefresh: _refreshAllData,
                color: const Color(0xFF00E5FF),
                backgroundColor: const Color(0xFF1A1D24),
                edgeOffset: 190.h,
                child: ListView(
                  padding: EdgeInsets.fromLTRB(44.w, 225.h, 44.w, 70.h),
                  children: [
                    _buildHeroCard(summary, loc),
                    SizedBox(height: 28.h),
                    _buildStatsGrid(summary, loc),
                    SizedBox(height: 28.h),
                    _buildDynamicWeightsBar(summary, loc),
                    SizedBox(height: 32.h),
                    _buildTabSelector(summary, loc),
                    SizedBox(height: 26.h),
                    if (_selectedTab == 0)
                      _buildTopicsSection(summary, fetchProvider.topics, loc)
                    else
                      _buildLevelsSection(summary, levelProvider, loc),
                    SizedBox(height: 34.h),
                    _buildFooterInfo(summary, loc),
                  ],
                ),
              );
            },
          ),
          Positioned(
            top: 0,
            left: 0,
            right: 0,
            child: CustomAppbar(
              onTap: () {
                AdsSplashUtils.onShowAds(context, () {
                  AppNavigation.NavigationBack(context);
                });
              },
              name: loc?.myProgress ?? 'My Progress',
            ),
          ),
        ],
      ),
    );
  }

  Widget _buildHeroCard(OverallProgressSummary summary, AppLocalizations? loc) {
    final pct = summary.overallPercentage;
    final isElite = pct >= 100;
    final ringColors = isElite
        ? const [Color(0xFF16A34A), Color(0xFF4ADE80)]
        : pct >= 50
            ? const [Color(0xFF2563EB), Color(0xFF00E5FF)]
            : const [Color(0xFF6366F1), Color(0xFF38BDF8)];

    return GlassCard(
      padding: EdgeInsets.all(34.w),
      borderColor: ringColors.last.withOpacity(0.38),
      borderWidth: 1.4,
      gradientColors: [
        ringColors.first.withOpacity(0.18),
        Colors.white.withOpacity(0.03),
      ],
      child: Row(
        children: [
          CircularProgressRing(
            progress: summary.overallProgress,
            size: 270.w,
            strokeWidth: 20.w,
            gradientColors: ringColors,
            center: Column(
              mainAxisSize: MainAxisSize.min,
              children: [
                Text(
                  '$pct%',
                  style: TextStyle(
                    color: Colors.white,
                    fontSize: 64.sp,
                    fontFamily: 'obold',
                    height: 1.0,
                  ),
                ),
                SizedBox(height: 6.h),
                Text(
                  loc?.doneStatus ?? 'DONE',
                  style: TextStyle(
                    color: ringColors.last,
                    fontSize: 28.sp,
                    fontFamily: 'osemibold',
                    letterSpacing: 1.2,
                  ),
                ),
              ],
            ),
          ),
          SizedBox(width: 30.w),
          Expanded(
            child: Column(
              crossAxisAlignment: CrossAxisAlignment.start,
              children: [
                StatusBadge(
                  label: summary.rankTitle.toUpperCase(),
                  color: isElite ? Colors.greenAccent : const Color(0xFF00E5FF),
                  icon: isElite
                      ? Icons.verified_rounded
                      : Icons.shield_outlined,
                ),
                SizedBox(height: 16.h),
                Text(
                  loc?.overallMastery ?? 'Overall Mastery',
                  style: TextStyle(
                    color: Colors.white,
                    fontSize: 48.sp,
                    fontFamily: 'obold',
                  ),
                ),
                SizedBox(height: 10.h),
                Text(
                  '${summary.passedSubtopics}/${summary.totalSubtopics} quizzes • '
                  '${summary.passedLevels}/${summary.totalLevels} levels',
                  style: TextStyle(
                    color: Colors.white70,
                    fontSize: 34.sp,
                    fontFamily: 'sregular',
                  ),
                ),
                SizedBox(height: 12.h),
                Row(
                  children: [
                    Icon(
                      Icons.schedule_rounded,
                      color: AppColors.secondaryText,
                      size: 36.sp,
                    ),
                    SizedBox(width: 10.w),
                    Flexible(
                      child: Text(
                        _formatLastActive(summary.lastActivityAt),
                        overflow: TextOverflow.ellipsis,
                        style: TextStyle(
                          color: AppColors.secondaryText,
                          fontSize: 32.sp,
                          fontFamily: 'sregular',
                        ),
                      ),
                    ),
                  ],
                ),
              ],
            ),
          ),
        ],
      ),
    );
  }

  Widget _buildStatsGrid(OverallProgressSummary summary, AppLocalizations? loc) {
    return Column(
      children: [
        Row(
          children: [
            Expanded(
              child: _StatCard(
                label: loc?.topicQuizzes ?? 'Topic Quizzes',
                value: '${summary.passedSubtopics}/${summary.totalSubtopics}',
                subtitle:
                    '${summary.completedTopicsCount}/${summary.totalTopicsCount} topics done',
                icon: Icons.menu_book_rounded,
                color: const Color(0xFF38BDF8),
              ),
            ),
            SizedBox(width: 20.w),
            Expanded(
              child: _StatCard(
                label: loc?.levelQuizzes ?? 'Level Quizzes',
                value: '${summary.passedLevels}/${summary.totalLevels}',
                subtitle: summary.totalLevels > 0
                    ? '${summary.levelPercentage}% passed'
                    : (loc?.noLevelsYet ?? 'No levels yet'),
                icon: Icons.military_tech_rounded,
                color: Colors.amberAccent,
              ),
            ),
          ],
        ),
        SizedBox(height: 20.h),
        Row(
          children: [
            Expanded(
              child: _StatCard(
                label: loc?.avgBestScore ?? 'Avg Best Score',
                value: summary.overallScoreAverage > 0
                    ? '${summary.overallScoreAverage.round()}%'
                    : '--',
                subtitle: loc?.passMark ?? 'Pass mark: 70%',
                icon: Icons.track_changes_rounded,
                color: Colors.greenAccent,
              ),
            ),
            SizedBox(width: 20.w),
            Expanded(
              child: _StatCard(
                label: loc?.quizAttempts ?? 'Quiz Attempts',
                value: '${summary.totalAttempts}',
                subtitle:
                    '${summary.attemptedSubtopics + summary.attemptedLevels} unique taken',
                icon: Icons.bolt_rounded,
                color: const Color(0xFFA78BFA),
              ),
            ),
          ],
        ),
      ],
    );
  }

  Widget _buildDynamicWeightsBar(OverallProgressSummary summary, AppLocalizations? loc) {
    return GlassCard(
      padding: EdgeInsets.all(32.w),
      child: Column(
        crossAxisAlignment: CrossAxisAlignment.start,
        children: [
          Row(
            children: [
              Icon(
                Icons.auto_graph_rounded,
                color: const Color(0xFF00E5FF),
                size: 48.sp,
              ),
              SizedBox(width: 14.w),
              Expanded(
                child: Text(
                  loc?.progressBreakdown ?? 'Progress Breakdown',
                  style: TextStyle(
                    color: Colors.white,
                    fontSize: 42.sp,
                    fontFamily: 'osemibold',
                  ),
                ),
              ),
              Text(
                loc?.liveSync ?? 'LIVE SYNC',
                style: TextStyle(
                  color: Colors.greenAccent,
                  fontSize: 28.sp,
                  fontFamily: 'obold',
                  letterSpacing: 1.0,
                ),
              ),
            ],
          ),
          SizedBox(height: 26.h),
          _BreakdownRow(
            title: loc?.topicQuizzesWeight ?? 'Topic Quizzes (60%)',
            trailing:
                '${summary.topicPercentage}% • Avg ${summary.attemptedSubtopics > 0 ? '${summary.topicAverageScore.round()}%' : '--'}',
            progress: summary.topicProgress,
            colors: const [Color(0xFF2563EB), Color(0xFF00E5FF)],
          ),
          SizedBox(height: 24.h),
          _BreakdownRow(
            title: loc?.levelQuizzesWeight ?? 'Level Quizzes (40%)',
            trailing:
                '${summary.levelPercentage}% • Avg ${summary.attemptedLevels > 0 ? '${summary.levelAverageScore.round()}%' : '--'}',
            progress: summary.levelProgress,
            colors: const [Color(0xFFD97706), Color(0xFFFBBF24)],
          ),
        ],
      ),
    );
  }

  Widget _buildTabSelector(OverallProgressSummary summary, AppLocalizations? loc) {
    return Container(
      padding: EdgeInsets.all(10.w),
      decoration: BoxDecoration(
        color: Colors.white.withOpacity(0.06),
        borderRadius: BorderRadius.circular(22.r),
        border: Border.all(color: Colors.white.withOpacity(0.1)),
      ),
      child: Row(
        children: [
          Expanded(
            child: _SegmentButton(
              label: '${loc?.topic ?? 'Topics'} (${summary.totalTopicsCount})',
              selected: _selectedTab == 0,
              onTap: () => setState(() => _selectedTab = 0),
            ),
          ),
          SizedBox(width: 10.w),
          Expanded(
            child: _SegmentButton(
              label: '${loc?.level ?? 'Levels'} (${summary.totalLevels})',
              selected: _selectedTab == 1,
              onTap: () => setState(() => _selectedTab = 1),
            ),
          ),
        ],
      ),
    );
  }

  Widget _buildTopicsSection(
    OverallProgressSummary summary,
    List<TopicData> liveTopics,
    AppLocalizations? loc,
  ) {
    if (summary.topicSummaries.isEmpty) {
      return GlassCard(
        padding: EdgeInsets.all(48.w),
        child: Column(
          children: [
            Icon(Icons.folder_open_rounded, color: Colors.white38, size: 90.sp),
            SizedBox(height: 20.h),
            Text(
              loc?.noTopicsLoadedYet ?? 'No Topics Loaded Yet',
              style: TextStyle(
                color: Colors.white,
                fontSize: 44.sp,
                fontFamily: 'osemibold',
              ),
            ),
            SizedBox(height: 12.h),
            Text(
              loc?.pullDownSyncTopics ?? 'Pull down to sync the latest topics from Firebase.',
              textAlign: TextAlign.center,
              style: TextStyle(
                color: Colors.white60,
                fontSize: 36.sp,
                fontFamily: 'sregular',
              ),
            ),
          ],
        ),
      );
    }

    return Column(
      children: List.generate(summary.topicSummaries.length, (index) {
        final topicSummary = summary.topicSummaries[index];
        final liveTopic = liveTopics[index];
        final isExpanded = _expandedTopics.contains(topicSummary.collectionName);
        final pct = (topicSummary.progress * 100).round();
        final barColors = topicSummary.isCompleted
            ? const [Color(0xFF16A34A), Color(0xFF4ADE80)]
            : const [Color(0xFF2563EB), Color(0xFF00E5FF)];

        return GlassCard(
          margin: EdgeInsets.only(bottom: 22.h),
          padding: EdgeInsets.zero,
          borderColor: topicSummary.isCompleted
              ? Colors.greenAccent.withOpacity(0.4)
              : Colors.white.withOpacity(0.14),
          child: Column(
            children: [
              InkWell(
                borderRadius: BorderRadius.circular(24.r),
                onTap: () {
                  setState(() {
                    if (isExpanded) {
                      _expandedTopics.remove(topicSummary.collectionName);
                    } else {
                      _expandedTopics.add(topicSummary.collectionName);
                    }
                  });
                },
                child: Padding(
                  padding: EdgeInsets.all(28.w),
                  child: Column(
                    children: [
                      Row(
                        children: [
                          Container(
                            width: 100.w,
                            height: 100.w,
                            decoration: BoxDecoration(
                              color: (topicSummary.isCompleted
                                      ? Colors.greenAccent
                                      : Colors.blueAccent)
                                  .withOpacity(0.15),
                              borderRadius: BorderRadius.circular(20.r),
                              border: Border.all(
                                color: (topicSummary.isCompleted
                                        ? Colors.greenAccent
                                        : Colors.blueAccent)
                                    .withOpacity(0.4),
                              ),
                            ),
                            child: Icon(
                              topicSummary.isCompleted
                                  ? Icons.check_circle_rounded
                                  : Icons.folder_rounded,
                              color: topicSummary.isCompleted
                                  ? Colors.greenAccent
                                  : const Color(0xFF38BDF8),
                              size: 54.sp,
                            ),
                          ),
                          SizedBox(width: 24.w),
                          Expanded(
                            child: Column(
                              crossAxisAlignment: CrossAxisAlignment.start,
                              children: [
                                Text(
                                  topicSummary.collectionName,
                                  maxLines: 2,
                                  overflow: TextOverflow.ellipsis,
                                  style: TextStyle(
                                    color: Colors.white,
                                    fontSize: 42.sp,
                                    fontFamily: 'osemibold',
                                  ),
                                ),
                                SizedBox(height: 8.h),
                                Text(
                                  '${topicSummary.passedSubtopics}/${topicSummary.totalSubtopics} quizzes passed'
                                  '${topicSummary.attemptedSubtopics > 0 ? ' • Avg ${topicSummary.averageScore.round()}%' : ''}',
                                  style: TextStyle(
                                    color: Colors.white60,
                                    fontSize: 33.sp,
                                    fontFamily: 'sregular',
                                  ),
                                ),
                              ],
                            ),
                          ),
                          SizedBox(width: 12.w),
                          Column(
                            crossAxisAlignment: CrossAxisAlignment.end,
                            children: [
                              Text(
                                '$pct%',
                                style: TextStyle(
                                  color: topicSummary.isCompleted
                                      ? Colors.greenAccent
                                      : const Color(0xFF00E5FF),
                                  fontSize: 42.sp,
                                  fontFamily: 'obold',
                                ),
                              ),
                              Icon(
                                isExpanded
                                    ? Icons.keyboard_arrow_up_rounded
                                    : Icons.keyboard_arrow_down_rounded,
                                color: Colors.white60,
                                size: 52.sp,
                              ),
                            ],
                          ),
                        ],
                      ),
                      SizedBox(height: 20.h),
                      GradientProgressBar(
                        progress: topicSummary.progress,
                        height: 12.h,
                        gradientColors: barColors,
                      ),
                    ],
                  ),
                ),
              ),
              if (isExpanded) ...[
                Divider(height: 1, color: Colors.white.withOpacity(0.1)),
                Padding(
                  padding: EdgeInsets.fromLTRB(22.w, 16.h, 22.w, 20.h),
                  child: Column(
                    children: List.generate(
                      topicSummary.subtopics.length,
                      (subIdx) {
                        final item = topicSummary.subtopics[subIdx];
                        final liveSub = liveTopic.documents[subIdx];
                        final rec = item.record;
                        final statusColor = item.isPassed
                            ? Colors.greenAccent
                            : item.isAttempted
                                ? Colors.orangeAccent
                                : Colors.white38;
                        final statusLabel = item.isPassed
                            ? 'PASSED ${rec!.bestPercentage.round()}%'
                            : item.isAttempted
                                ? 'RETRY ${rec!.bestPercentage.round()}%'
                                : 'NOT TAKEN';

                        return InkWell(
                          borderRadius: BorderRadius.circular(16.r),
                          onTap: () {
                            AdsSplashUtils.onShowAds(context, () {
                              AppNavigation.NavigationPush(
                                context,
                                ContentScreen(
                                  collectionName: liveTopic.collectionName,
                                  subtopic: liveSub,
                                ),
                              );
                            });
                          },
                          child: Container(
                            margin: EdgeInsets.only(bottom: 14.h),
                            padding: EdgeInsets.symmetric(
                              horizontal: 20.w,
                              vertical: 18.h,
                            ),
                            decoration: BoxDecoration(
                              color: Colors.white.withOpacity(0.04),
                              borderRadius: BorderRadius.circular(16.r),
                              border: Border.all(
                                color: statusColor.withOpacity(0.24),
                              ),
                            ),
                            child: Column(
                              crossAxisAlignment: CrossAxisAlignment.start,
                              children: [
                                Row(
                                  children: [
                                    Icon(
                                      item.isPassed
                                          ? Icons.check_circle_rounded
                                          : item.isAttempted
                                              ? Icons.replay_rounded
                                              : Icons
                                                  .radio_button_unchecked_rounded,
                                      color: statusColor,
                                      size: 44.sp,
                                    ),
                                    SizedBox(width: 16.w),
                                    Expanded(
                                      child: Text(
                                        item.title,
                                        maxLines: 2,
                                        overflow: TextOverflow.ellipsis,
                                        style: TextStyle(
                                          color: Colors.white.withOpacity(0.92),
                                          fontSize: 36.sp,
                                          fontFamily: 'sregular',
                                        ),
                                      ),
                                    ),
                                  ],
                                ),
                                SizedBox(height: 12.h),
                                Padding(
                                  padding: EdgeInsets.only(left: 60.w),
                                  child: Wrap(
                                    spacing: 14.w,
                                    runSpacing: 8.h,
                                    crossAxisAlignment:
                                        WrapCrossAlignment.center,
                                    children: [
                                      StatusBadge(
                                        label: statusLabel,
                                        color: statusColor,
                                      ),
                                      if (rec != null)
                                        Text(
                                          'Best: ${rec.bestScore}/${rec.bestTotalQuestions} • ${rec.attempts} try${rec.attempts == 1 ? '' : 's'}',
                                          style: TextStyle(
                                            color: Colors.white60,
                                            fontSize: 30.sp,
                                            fontFamily: 'sregular',
                                          ),
                                        ),
                                    ],
                                  ),
                                ),
                              ],
                            ),
                          ),
                        );
                      },
                    ),
                  ),
                ),
              ],
            ],
          ),
        );
      }),
    );
  }

  Widget _buildLevelsSection(
    OverallProgressSummary summary,
    LevelQuizProvider levelProvider,
    AppLocalizations? loc,
  ) {
    if (summary.levelSummaries.isEmpty) {
      return GlassCard(
        padding: EdgeInsets.all(48.w),
        child: Column(
          children: [
            Icon(Icons.military_tech_outlined,
                color: Colors.white38, size: 90.sp),
            SizedBox(height: 20.h),
            Text(
              loc?.noLevelQuizzesYet ?? 'No Level Quizzes Yet',
              style: TextStyle(
                color: Colors.white,
                fontSize: 44.sp,
                fontFamily: 'osemibold',
              ),
            ),
            SizedBox(height: 12.h),
            Text(
              loc?.pullDownSyncLevels ?? 'Pull down to check for newly uploaded level quizzes.',
              textAlign: TextAlign.center,
              style: TextStyle(
                color: Colors.white60,
                fontSize: 36.sp,
                fontFamily: 'sregular',
              ),
            ),
          ],
        ),
      );
    }

    return Column(
      children: summary.levelSummaries.map((item) {
        final rec = item.record;
        final pct = rec != null ? rec.bestPercentage.round() : 0;

        return GlassCard(
          margin: EdgeInsets.only(bottom: 22.h),
          padding: EdgeInsets.all(28.w),
          borderColor: item.isPassed
              ? Colors.greenAccent.withOpacity(0.4)
              : item.isAttempted
                  ? Colors.orangeAccent.withOpacity(0.35)
                  : Colors.white.withOpacity(0.14),
          onTap: () {
            if (GlobalVariables.isPremiumUser) {
              levelProvider.selectLevel(item.levelIndex);
              AppNavigation.NavigationPush(
                context,
                LevelQuizScreen(levelIndex: item.levelIndex),
              );
            } else {
              AppNavigation.NavigationPush(
                context,
                PremiumScreen(
                  isFromSplash: false,
                  onDone: () {
                    levelProvider.selectLevel(item.levelIndex);
                    AppNavigation.NavigationPush(
                      context,
                      LevelQuizScreen(levelIndex: item.levelIndex),
                    );
                  },
                ),
              );
            }
          },
          child: Column(
            crossAxisAlignment: CrossAxisAlignment.start,
            children: [
              Row(
                crossAxisAlignment: CrossAxisAlignment.center,
                children: [
                  Container(
                    width: 108.w,
                    height: 108.w,
                    decoration: BoxDecoration(
                      gradient: LinearGradient(
                        colors: item.isPassed
                            ? [
                                Colors.green.withOpacity(0.35),
                                Colors.greenAccent.withOpacity(0.1),
                              ]
                            : [
                                Colors.amber.withOpacity(0.28),
                                Colors.orange.withOpacity(0.08),
                              ],
                      ),
                      borderRadius: BorderRadius.circular(22.r),
                      border: Border.all(
                        color: item.isPassed
                            ? Colors.greenAccent.withOpacity(0.6)
                            : Colors.amberAccent.withOpacity(0.45),
                      ),
                    ),
                    child: Column(
                      mainAxisAlignment: MainAxisAlignment.center,
                      children: [
                        Text(
                          'LVL',
                          style: TextStyle(
                            color: Colors.white70,
                            fontSize: 24.sp,
                            fontFamily: 'sregular',
                          ),
                        ),
                        Text(
                          '${item.levelNumber}',
                          style: TextStyle(
                            color: item.isPassed
                                ? Colors.greenAccent
                                : Colors.amberAccent,
                            fontSize: 44.sp,
                            fontFamily: 'obold',
                            height: 1.0,
                          ),
                        ),
                      ],
                    ),
                  ),
                  SizedBox(width: 24.w),
                  Expanded(
                    child: Column(
                      crossAxisAlignment: CrossAxisAlignment.start,
                      children: [
                        Text(
                          item.title,
                          maxLines: 2,
                          overflow: TextOverflow.ellipsis,
                          style: TextStyle(
                            color: Colors.white,
                            fontSize: 44.sp,
                            fontFamily: 'obold',
                          ),
                        ),
                        SizedBox(height: 8.h),
                        Text(
                          rec != null
                              ? 'Best: ${rec.bestScore}/${rec.bestTotalQuestions} ($pct%) • ${rec.attempts} attempt${rec.attempts == 1 ? '' : 's'}'
                              : item.description,
                          maxLines: 2,
                          overflow: TextOverflow.ellipsis,
                          style: TextStyle(
                            color: Colors.white60,
                            fontSize: 33.sp,
                            fontFamily: 'sregular',
                          ),
                        ),
                      ],
                    ),
                  ),
                ],
              ),
              SizedBox(height: 18.h),
              Row(
                mainAxisAlignment: MainAxisAlignment.spaceBetween,
                children: [
                  StatusBadge(
                    label: item.isPassed
                        ? 'PASSED'
                        : item.isAttempted
                            ? 'RETRY'
                            : 'START QUIZ',
                    color: item.isPassed
                        ? Colors.greenAccent
                        : item.isAttempted
                            ? Colors.orangeAccent
                            : const Color(0xFF38BDF8),
                    icon: item.isPassed ? Icons.emoji_events_rounded : null,
                  ),
                  Icon(
                    Icons.arrow_forward_ios_rounded,
                    color: item.isPassed
                        ? Colors.greenAccent
                        : const Color(0xFF38BDF8),
                    size: 42.sp,
                  ),
                ],
              ),
              if (rec != null) ...[
                SizedBox(height: 18.h),
                GradientProgressBar(
                  progress: (rec.bestPercentage / 100.0).clamp(0.0, 1.0),
                  height: 12.h,
                  gradientColors: item.isPassed
                      ? const [Color(0xFF16A34A), Color(0xFF4ADE80)]
                      : const [Color(0xFFEA580C), Color(0xFFFBBF24)],
                ),
              ],
            ],
          ),
        );
      }).toList(),
    );
  }

  Widget _buildFooterInfo(OverallProgressSummary summary, AppLocalizations? loc) {
    return Column(
      children: [
        if (summary.totalAttempts > 0) ...[
          SizedBox(height: 24.h),
          TextButton.icon(
            onPressed: () => _confirmResetProgress(loc),
            icon: Icon(
              Icons.restart_alt_rounded,
              color: Colors.redAccent.withOpacity(0.85),
              size: 44.sp,
            ),
            label: Text(
              loc?.resetProgress ?? 'Reset Progress',
              style: TextStyle(
                color: Colors.redAccent.withOpacity(0.9),
                fontSize: 36.sp,
                fontFamily: 'osemibold',
              ),
            ),
          ),
        ],
      ],
    );
  }

  void _confirmResetProgress(AppLocalizations? loc) {
    showDialog(
      context: context,
      builder: (dialogContext) => AlertDialog(
        backgroundColor: const Color(0xFF16181D),
        shape: RoundedRectangleBorder(
          borderRadius: BorderRadius.circular(20.r),
          side: BorderSide(color: Colors.white.withOpacity(0.12)),
        ),
        title: Text(
          loc?.resetAllProgressQuestion ?? 'Reset All Progress?',
          style: const TextStyle(color: Colors.white, fontFamily: 'obold'),
        ),
        content: Text(
          loc?.resetProgressWarning ?? 'This will clear your saved topic quiz and level quiz scores on this device. This action cannot be undone.',
          style: const TextStyle(color: Colors.white70, fontFamily: 'sregular'),
        ),
        actions: [
          TextButton(
            onPressed: () => Navigator.pop(dialogContext),
            child: Text(loc?.cancel ?? 'Cancel', style: const TextStyle(color: Colors.grey)),
          ),
          TextButton(
            onPressed: () async {
              Navigator.pop(dialogContext);
              await context.read<ProgressProvider>().resetAllProgress();
            },
            child: Text(
              loc?.reset ?? 'Reset',
              style: const TextStyle(
                color: Colors.redAccent,
                fontWeight: FontWeight.bold,
              ),
            ),
          ),
        ],
      ),
    );
  }
}

class _StatCard extends StatelessWidget {
  final String label;
  final String value;
  final String subtitle;
  final IconData icon;
  final Color color;

  const _StatCard({
    required this.label,
    required this.value,
    required this.subtitle,
    required this.icon,
    required this.color,
  });

  @override
  Widget build(BuildContext context) {
    return GlassCard(
      padding: EdgeInsets.all(26.w),
      borderColor: color.withOpacity(0.24),
      child: Column(
        crossAxisAlignment: CrossAxisAlignment.start,
        children: [
          Row(
            children: [
              Container(
                padding: EdgeInsets.all(14.w),
                decoration: BoxDecoration(
                  color: color.withOpacity(0.15),
                  borderRadius: BorderRadius.circular(16.r),
                ),
                child: Icon(icon, color: color, size: 46.sp),
              ),
              const Spacer(),
              Flexible(
                child: Text(
                  value,
                  maxLines: 1,
                  overflow: TextOverflow.ellipsis,
                  style: TextStyle(
                    color: Colors.white,
                    fontSize: 48.sp,
                    fontFamily: 'obold',
                  ),
                ),
              ),
            ],
          ),
          SizedBox(height: 18.h),
          Text(
            label,
            maxLines: 1,
            overflow: TextOverflow.ellipsis,
            style: TextStyle(
              color: Colors.white,
              fontSize: 36.sp,
              fontFamily: 'osemibold',
            ),
          ),
          SizedBox(height: 6.h),
          Text(
            subtitle,
            maxLines: 1,
            overflow: TextOverflow.ellipsis,
            style: TextStyle(
              color: Colors.white60,
              fontSize: 30.sp,
              fontFamily: 'sregular',
            ),
          ),
        ],
      ),
    );
  }
}

class _BreakdownRow extends StatelessWidget {
  final String title;
  final String trailing;
  final double progress;
  final List<Color> colors;

  const _BreakdownRow({
    required this.title,
    required this.trailing,
    required this.progress,
    required this.colors,
  });

  @override
  Widget build(BuildContext context) {
    return Column(
      crossAxisAlignment: CrossAxisAlignment.start,
      children: [
        Wrap(
          alignment: WrapAlignment.spaceBetween,
          spacing: 12.w,
          runSpacing: 6.h,
          children: [
            Text(
              title,
              style: TextStyle(
                color: Colors.white.withOpacity(0.9),
                fontSize: 35.sp,
                fontFamily: 'sregular',
              ),
            ),
            Text(
              trailing,
              style: TextStyle(
                color: colors.last,
                fontSize: 33.sp,
                fontFamily: 'osemibold',
              ),
            ),
          ],
        ),
        SizedBox(height: 12.h),
        GradientProgressBar(
          progress: progress,
          height: 14.h,
          gradientColors: colors,
        ),
      ],
    );
  }
}

class _SegmentButton extends StatelessWidget {
  final String label;
  final bool selected;
  final VoidCallback onTap;

  const _SegmentButton({
    required this.label,
    required this.selected,
    required this.onTap,
  });

  @override
  Widget build(BuildContext context) {
    return GestureDetector(
      onTap: onTap,
      child: AnimatedContainer(
        duration: const Duration(milliseconds: 220),
        padding: EdgeInsets.symmetric(vertical: 22.h),
        decoration: BoxDecoration(
          gradient: selected
              ? const LinearGradient(
                  colors: [Color(0xFF2563EB), Color(0xFF00B4D8)],
                )
              : null,
          borderRadius: BorderRadius.circular(17.r),
        ),
        child: Center(
          child: Text(
            label,
            style: TextStyle(
              color: selected ? Colors.white : Colors.white60,
              fontSize: 38.sp,
              fontFamily: selected ? 'obold' : 'osemibold',
            ),
          ),
        ),
      ),
    );
  }
}
