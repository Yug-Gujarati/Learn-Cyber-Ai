import 'package:flutter/material.dart';
import 'package:flutter_screenutil_plus/flutter_screenutil_plus.dart';
import 'package:lottie/lottie.dart';

import 'app_colors.dart';
import 'progress_widgets.dart';

/// Lightweight display model shared by Topic Quiz and Level Quiz result UIs.
class QuizDisplayQuestion {
  final String question;
  final List<String> options;
  final String answer;

  const QuizDisplayQuestion({
    required this.question,
    required this.options,
    required this.answer,
  });
}

/// Modern celebratory Quiz Results UI shared by Topic Quiz and Level Quiz,
/// sized to match the rest of the app (1080x1920 design size).
class QuizResultView extends StatefulWidget {
  final int correctAnswers;
  final int totalQuestions;
  final double scorePercentage;
  final bool hasPassed;
  final bool isNewBest;
  final List<QuizDisplayQuestion> questions;
  final String? Function(int index) getUserAnswer;
  final bool Function(int index) isAnswerCorrect;
  final VoidCallback onRetake;
  final VoidCallback onFinish;
  final VoidCallback? onViewProgress;
  final String retakeLabel;
  final String finishLabel;
  final String congratulationsLabel;
  final String keepLearningLabel;
  final String reviewAnswersLabel;

  const QuizResultView({
    super.key,
    required this.correctAnswers,
    required this.totalQuestions,
    required this.scorePercentage,
    required this.hasPassed,
    this.isNewBest = false,
    required this.questions,
    required this.getUserAnswer,
    required this.isAnswerCorrect,
    required this.onRetake,
    required this.onFinish,
    this.onViewProgress,
    this.retakeLabel = 'Retake Quiz',
    this.finishLabel = 'Finish',
    this.congratulationsLabel = 'Congratulations!',
    this.keepLearningLabel = 'Keep Learning!',
    this.reviewAnswersLabel = 'Review Answers',
  });

  @override
  State<QuizResultView> createState() => _QuizResultViewState();
}

class _QuizResultViewState extends State<QuizResultView>
    with SingleTickerProviderStateMixin {
  bool _showCelebration = false;
  late AnimationController _heroController;
  late Animation<double> _heroScale;

  @override
  void initState() {
    super.initState();
    _heroController = AnimationController(
      vsync: this,
      duration: const Duration(milliseconds: 650),
    );
    _heroScale = CurvedAnimation(
      parent: _heroController,
      curve: Curves.easeOutBack,
    );
    _heroController.forward();

    if (widget.hasPassed) {
      _showCelebration = true;
    }
  }

  @override
  void dispose() {
    _heroController.dispose();
    super.dispose();
  }

  @override
  Widget build(BuildContext context) {
    final wrongCount = widget.totalQuestions - widget.correctAnswers;
    final accentColor = widget.hasPassed ? Colors.greenAccent : Colors.orangeAccent;
    final ringColors = widget.hasPassed
        ? const [Color(0xFF16A34A), Color(0xFF4ADE80)]
        : const [Color(0xFFEA580C), Color(0xFFFBBF24)];

    return Stack(
      children: [
        SingleChildScrollView(
          padding: EdgeInsets.fromLTRB(44.w, 225.h, 44.w, 60.h),
          child: Column(
            crossAxisAlignment: CrossAxisAlignment.stretch,
            children: [
              // Animated Hero Score Card
              ScaleTransition(
                scale: _heroScale,
                child: Container(
                  padding: EdgeInsets.symmetric(
                    horizontal: 38.w,
                    vertical: 46.h,
                  ),
                  decoration: BoxDecoration(
                    gradient: LinearGradient(
                      begin: Alignment.topLeft,
                      end: Alignment.bottomRight,
                      colors: widget.hasPassed
                          ? [
                              Colors.green.withOpacity(0.22),
                              const Color(0xFF00E5FF).withOpacity(0.06),
                            ]
                          : [
                              Colors.orange.withOpacity(0.22),
                              Colors.red.withOpacity(0.06),
                            ],
                    ),
                    borderRadius: BorderRadius.circular(28.r),
                    border: Border.all(
                      color: accentColor.withOpacity(0.55),
                      width: 1.5,
                    ),
                    boxShadow: [
                      BoxShadow(
                        color: accentColor.withOpacity(0.14),
                        blurRadius: 24,
                        spreadRadius: 1,
                      ),
                    ],
                  ),
                  child: Column(
                    children: [
                      if (widget.isNewBest) ...[
                        const StatusBadge(
                          label: 'NEW BEST SCORE',
                          color: Colors.amberAccent,
                          icon: Icons.auto_awesome_rounded,
                        ),
                        SizedBox(height: 22.h),
                      ],
                      CircularProgressRing(
                        progress: widget.scorePercentage / 100.0,
                        size: 310.w,
                        strokeWidth: 20.w,
                        gradientColors: ringColors,
                        center: Column(
                          mainAxisSize: MainAxisSize.min,
                          children: [
                            Icon(
                              widget.hasPassed
                                  ? Icons.emoji_events_rounded
                                  : Icons.trending_up_rounded,
                              color: accentColor,
                              size: 72.sp,
                            ),
                            SizedBox(height: 6.h),
                            Text(
                              '${widget.scorePercentage.toStringAsFixed(0)}%',
                              style: TextStyle(
                                color: Colors.white,
                                fontSize: 78.sp,
                                fontFamily: 'obold',
                                height: 1.0,
                              ),
                            ),
                          ],
                        ),
                      ),
                      SizedBox(height: 30.h),
                      Text(
                        widget.hasPassed
                            ? widget.congratulationsLabel
                            : widget.keepLearningLabel,
                        textAlign: TextAlign.center,
                        style: TextStyle(
                          color: Colors.white,
                          fontSize: 58.sp,
                          fontFamily: 'obold',
                        ),
                      ),
                      SizedBox(height: 12.h),
                      Text(
                        widget.hasPassed
                            ? 'You passed this quiz! Great cybersecurity mastery.'
                            : 'Score 70% or higher to pass & complete this quiz.',
                        textAlign: TextAlign.center,
                        style: TextStyle(
                          color: Colors.white70,
                          fontSize: 38.sp,
                          fontFamily: 'sregular',
                          height: 1.4,
                        ),
                      ),
                      SizedBox(height: 34.h),
                      // 3 Stat Tiles
                      Row(
                        children: [
                          Expanded(
                            child: _ResultStatTile(
                              label: 'Correct',
                              value: '${widget.correctAnswers}',
                              color: Colors.greenAccent,
                              icon: Icons.check_circle_outline_rounded,
                            ),
                          ),
                          SizedBox(width: 16.w),
                          Expanded(
                            child: _ResultStatTile(
                              label: 'Wrong',
                              value: '$wrongCount',
                              color: Colors.redAccent,
                              icon: Icons.cancel_outlined,
                            ),
                          ),
                          SizedBox(width: 16.w),
                          Expanded(
                            child: _ResultStatTile(
                              label: 'Total',
                              value: '${widget.totalQuestions}',
                              color: const Color(0xFF00E5FF),
                              icon: Icons.quiz_outlined,
                            ),
                          ),
                        ],
                      ),
                      SizedBox(height: 24.h),
                      Container(
                        padding: EdgeInsets.symmetric(
                          horizontal: 24.w,
                          vertical: 14.h,
                        ),
                        decoration: BoxDecoration(
                          color: Colors.white.withOpacity(0.06),
                          borderRadius: BorderRadius.circular(16.r),
                        ),
                        child: Row(
                          mainAxisSize: MainAxisSize.min,
                          children: [
                            Icon(
                              Icons.cloud_done_rounded,
                              color: Colors.blueAccent,
                              size: 42.sp,
                            ),
                            SizedBox(width: 12.w),
                            Flexible(
                              child: Text(
                                'Saved to your dynamic progress',
                                style: TextStyle(
                                  color: Colors.white70,
                                  fontSize: 34.sp,
                                  fontFamily: 'sregular',
                                ),
                              ),
                            ),
                          ],
                        ),
                      ),
                    ],
                  ),
                ),
              ),

              SizedBox(height: 30.h),

              // Primary action buttons
              Row(
                children: [
                  Expanded(
                    child: _ResultActionButton(
                      label: widget.retakeLabel,
                      icon: Icons.refresh_rounded,
                      iconFirst: true,
                      isPrimary: false,
                      onTap: widget.onRetake,
                    ),
                  ),
                  SizedBox(width: 22.w),
                  Expanded(
                    child: _ResultActionButton(
                      label: widget.finishLabel,
                      icon: Icons.check_rounded,
                      isPrimary: true,
                      gradientColors: widget.hasPassed
                          ? const [Color(0xFF16A34A), Color(0xFF22C55E)]
                          : const [Color(0xFF2563EB), Color(0xFF00B4D8)],
                      onTap: widget.onFinish,
                    ),
                  ),
                ],
              ),

              if (widget.onViewProgress != null) ...[
                SizedBox(height: 22.h),
                GlassCard(
                  onTap: widget.onViewProgress,
                  padding: EdgeInsets.symmetric(
                    horizontal: 30.w,
                    vertical: 26.h,
                  ),
                  borderColor: Colors.blueAccent.withOpacity(0.38),
                  child: Row(
                    mainAxisAlignment: MainAxisAlignment.center,
                    children: [
                      Icon(
                        Icons.insights_rounded,
                        color: const Color(0xFF00E5FF),
                        size: 50.sp,
                      ),
                      SizedBox(width: 16.w),
                      Text(
                        'View My Progress',
                        style: TextStyle(
                          color: Colors.white,
                          fontSize: 42.sp,
                          fontFamily: 'osemibold',
                        ),
                      ),
                      SizedBox(width: 12.w),
                      Icon(
                        Icons.arrow_forward_ios_rounded,
                        color: const Color(0xFF00E5FF),
                        size: 38.sp,
                      ),
                    ],
                  ),
                ),
              ],

              SizedBox(height: 44.h),

              // Review Header
              Row(
                children: [
                  Container(
                    width: 10.w,
                    height: 46.h,
                    decoration: BoxDecoration(
                      color: Colors.blueAccent,
                      borderRadius: BorderRadius.circular(5.r),
                    ),
                  ),
                  SizedBox(width: 18.w),
                  Text(
                    widget.reviewAnswersLabel,
                    style: TextStyle(
                      color: Colors.white,
                      fontSize: 50.sp,
                      fontFamily: 'obold',
                    ),
                  ),
                  const Spacer(),
                  Text(
                    '${widget.questions.length} Qs',
                    style: TextStyle(
                      color: AppColors.secondaryText,
                      fontSize: 38.sp,
                      fontFamily: 'sregular',
                    ),
                  ),
                ],
              ),
              SizedBox(height: 24.h),

              // Review Cards
              ...widget.questions.asMap().entries.map((entry) {
                final i = entry.key;
                final q = entry.value;
                final userAnswer = widget.getUserAnswer(i);
                final isCorrect = widget.isAnswerCorrect(i);
                final statusColor =
                    isCorrect ? Colors.greenAccent : Colors.redAccent;

                return GlassCard(
                  margin: EdgeInsets.only(bottom: 24.h),
                  padding: EdgeInsets.all(32.w),
                  borderColor: statusColor.withOpacity(0.35),
                  gradientColors: [
                    statusColor.withOpacity(0.08),
                    Colors.white.withOpacity(0.02),
                  ],
                  child: Column(
                    crossAxisAlignment: CrossAxisAlignment.start,
                    children: [
                      Row(
                        children: [
                          StatusBadge(
                            label: isCorrect ? 'Correct' : 'Incorrect',
                            color: statusColor,
                            icon: isCorrect
                                ? Icons.check_circle_rounded
                                : Icons.cancel_rounded,
                          ),
                          const Spacer(),
                          Text(
                            'Q${i + 1}',
                            style: TextStyle(
                              color: Colors.white70,
                              fontSize: 40.sp,
                              fontFamily: 'obold',
                            ),
                          ),
                        ],
                      ),
                      SizedBox(height: 22.h),
                      Text(
                        q.question,
                        style: TextStyle(
                          color: Colors.white,
                          fontSize: 42.sp,
                          fontFamily: 'sregular',
                          height: 1.42,
                        ),
                      ),
                      SizedBox(height: 24.h),
                      if (userAnswer != null)
                        _AnswerRow(
                          label: 'Your Answer',
                          answer: userAnswer,
                          color: statusColor,
                          icon: isCorrect
                              ? Icons.check_rounded
                              : Icons.close_rounded,
                        ),
                      if (!isCorrect) ...[
                        SizedBox(height: 16.h),
                        _AnswerRow(
                          label: 'Correct Answer',
                          answer: q.answer,
                          color: Colors.greenAccent,
                          icon: Icons.verified_rounded,
                        ),
                      ],
                    ],
                  ),
                );
              }),
            ],
          ),
        ),

        // Non-blocking Confetti Celebration Overlay on Pass
        if (_showCelebration)
          Positioned.fill(
            child: IgnorePointer(
              child: Lottie.asset(
                'assets/home/celebration.json',
                fit: BoxFit.cover,
                repeat: false,
                onLoaded: (composition) {
                  Future.delayed(composition.duration, () {
                    if (mounted) {
                      setState(() => _showCelebration = false);
                    }
                  });
                },
              ),
            ),
          ),
      ],
    );
  }
}

class _ResultActionButton extends StatelessWidget {
  final String label;
  final IconData icon;
  final bool iconFirst;
  final bool isPrimary;
  final List<Color>? gradientColors;
  final VoidCallback onTap;

  const _ResultActionButton({
    required this.label,
    required this.icon,
    this.iconFirst = false,
    this.isPrimary = true,
    this.gradientColors,
    required this.onTap,
  });

  @override
  Widget build(BuildContext context) {
    return GestureDetector(
      onTap: onTap,
      child: Container(
        height: 118.h,
        decoration: BoxDecoration(
          gradient: isPrimary
              ? LinearGradient(
                  colors: gradientColors ??
                      const [Color(0xFF2563EB), Color(0xFF00B4D8)],
                )
              : LinearGradient(
                  colors: [
                    Colors.white.withOpacity(0.12),
                    Colors.white.withOpacity(0.05),
                  ],
                ),
          borderRadius: BorderRadius.circular(24.r),
          border: Border.all(
            color: isPrimary
                ? Colors.white.withOpacity(0.18)
                : Colors.white.withOpacity(0.22),
            width: 1.2,
          ),
          boxShadow: isPrimary
              ? [
                  BoxShadow(
                    color: (gradientColors?.first ?? Colors.blueAccent)
                        .withOpacity(0.32),
                    blurRadius: 14,
                    offset: const Offset(0, 4),
                  ),
                ]
              : null,
        ),
        child: Row(
          mainAxisAlignment: MainAxisAlignment.center,
          children: [
            if (iconFirst) ...[
              Icon(icon, color: Colors.white, size: 48.sp),
              SizedBox(width: 12.w),
            ],
            Flexible(
              child: Text(
                label,
                overflow: TextOverflow.ellipsis,
                maxLines: 1,
                style: TextStyle(
                  color: Colors.white,
                  fontSize: 42.sp,
                  fontFamily: 'obold',
                ),
              ),
            ),
            if (!iconFirst) ...[
              SizedBox(width: 12.w),
              Icon(icon, color: Colors.white, size: 48.sp),
            ],
          ],
        ),
      ),
    );
  }
}

class _ResultStatTile extends StatelessWidget {
  final String label;
  final String value;
  final Color color;
  final IconData icon;

  const _ResultStatTile({
    required this.label,
    required this.value,
    required this.color,
    required this.icon,
  });

  @override
  Widget build(BuildContext context) {
    return Container(
      padding: EdgeInsets.symmetric(vertical: 22.h, horizontal: 12.w),
      decoration: BoxDecoration(
        color: Colors.black.withOpacity(0.34),
        borderRadius: BorderRadius.circular(20.r),
        border: Border.all(color: color.withOpacity(0.3), width: 1.2),
      ),
      child: Column(
        children: [
          Icon(icon, color: color, size: 48.sp),
          SizedBox(height: 10.h),
          Text(
            value,
            style: TextStyle(
              color: Colors.white,
              fontSize: 52.sp,
              fontFamily: 'obold',
              height: 1.0,
            ),
          ),
          SizedBox(height: 8.h),
          Text(
            label,
            style: TextStyle(
              color: Colors.white70,
              fontSize: 32.sp,
              fontFamily: 'sregular',
            ),
          ),
        ],
      ),
    );
  }
}

class _AnswerRow extends StatelessWidget {
  final String label;
  final String answer;
  final Color color;
  final IconData icon;

  const _AnswerRow({
    required this.label,
    required this.answer,
    required this.color,
    required this.icon,
  });

  @override
  Widget build(BuildContext context) {
    return Container(
      width: double.infinity,
      padding: EdgeInsets.all(22.w),
      decoration: BoxDecoration(
        color: color.withOpacity(0.1),
        borderRadius: BorderRadius.circular(18.r),
        border: Border.all(color: color.withOpacity(0.32), width: 1.2),
      ),
      child: Row(
        crossAxisAlignment: CrossAxisAlignment.start,
        children: [
          Icon(icon, color: color, size: 44.sp),
          SizedBox(width: 16.w),
          Expanded(
            child: Column(
              crossAxisAlignment: CrossAxisAlignment.start,
              children: [
                Text(
                  label,
                  style: TextStyle(
                    color: Colors.white60,
                    fontSize: 32.sp,
                    fontFamily: 'sregular',
                  ),
                ),
                SizedBox(height: 6.h),
                Text(
                  answer,
                  style: TextStyle(
                    color: color,
                    fontSize: 39.sp,
                    fontFamily: 'osemibold',
                    height: 1.38,
                  ),
                ),
              ],
            ),
          ),
        ],
      ),
    );
  }
}
