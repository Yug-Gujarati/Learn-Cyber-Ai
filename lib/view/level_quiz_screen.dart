// level_quiz_screen.dart
import 'package:flutter/material.dart';
import 'package:flutter_screenutil_plus/flutter_screenutil_plus.dart';
import 'package:provider/provider.dart';
import 'package:learning_cyber_security/utils/app_colors.dart';
import 'package:learning_cyber_security/utils/custom_appbar.dart';
import 'package:learning_cyber_security/utils/navigation.dart';
import 'package:learning_cyber_security/utils/quiz_ui_components.dart';
import 'package:learning_cyber_security/view/progress_screen.dart';
import 'package:learning_cyber_security/view_model/level_quiz_provider.dart';
import 'package:learning_cyber_security/view_model/progress_provider.dart';

import '../l10n/app_localizations.dart';

class LevelQuizScreen extends StatelessWidget {
  final int levelIndex;

  const LevelQuizScreen({
    super.key,
    required this.levelIndex,
  });

  @override
  Widget build(BuildContext context) {
    return Consumer<LevelQuizProvider>(
      builder: (context, provider, child) {
        final level = provider.currentLevel;

        if (level == null || level.questions.isEmpty) {
          return Scaffold(
            backgroundColor: AppColors.backgroundColor,
            body: Center(
              child: Text(
                'No quiz found!',
                style: TextStyle(
                  color: Colors.white,
                  fontSize: 45.sp,
                  fontWeight: FontWeight.bold,
                ),
              ),
            ),
          );
        }

        final loc = AppLocalizations.of(context);

        return WillPopScope(
          onWillPop: () async {
            if (provider.showResults || !provider.hasProgress()) {
              return true;
            }
            _showExitConfirmation(context);
            return false;
          },
          child: Scaffold(
            backgroundColor: AppColors.backgroundColor,
            body: Stack(
              children: [
                if (provider.showResults)
                  QuizResultView(
                    correctAnswers: provider.correctAnswers,
                    totalQuestions: provider.totalQuestions,
                    scorePercentage: provider.scorePercentage,
                    hasPassed: provider.hasPassed,
                    isNewBest: provider.isNewBest,
                    questions: level.questions
                        .map(
                          (q) => QuizDisplayQuestion(
                            question: q.question,
                            options: q.options,
                            answer: q.answer,
                          ),
                        )
                        .toList(),
                    getUserAnswer: provider.getUserAnswer,
                    isAnswerCorrect: provider.isAnswerCorrect,
                    retakeLabel: loc?.retakequiz ?? 'Retake Quiz',
                    finishLabel: loc?.finish ?? 'Finish',
                    congratulationsLabel:
                        loc?.congratulations ?? 'Congratulations!',
                    keepLearningLabel: loc?.keeplearning ?? 'Keep Learning!',
                    reviewAnswersLabel: loc?.reviewanswers ?? 'Review Answers',
                    onRetake: provider.retakeQuiz,
                    onFinish: () => AppNavigation.NavigationBack(context),
                    onViewProgress: () {
                      AppNavigation.NavigationPush(
                        context,
                        const ProgressScreen(),
                      );
                    },
                  )
                else
                  Padding(
                    padding: EdgeInsets.only(top: 210.h),
                    child: _QuizScreen(
                      onSubmitQuiz: () {
                        final progressProvider =
                            context.read<ProgressProvider>();
                        provider.submitQuiz(
                          onCompleted: (completedLevel, score, total) async {
                            final isNewBest =
                                await progressProvider.recordLevelQuizResult(
                              level: completedLevel,
                              score: score,
                              totalQuestions: total,
                            );
                            if (isNewBest) {
                              provider.setNewBest(true);
                            }
                          },
                        );
                      },
                    ),
                  ),
                Positioned(
                  top: 0,
                  left: 0,
                  right: 0,
                  child: CustomAppbar(
                    onTap: () {
                      if (provider.showResults || !provider.hasProgress()) {
                        AppNavigation.NavigationBack(context);
                      } else {
                        _showExitConfirmation(context);
                      }
                    },
                    name: level.title,
                  ),
                ),
              ],
            ),
          ),
        );
      },
    );
  }

  void _showExitConfirmation(BuildContext context) {
    showDialog(
      context: context,
      builder: (context) => AlertDialog(
        backgroundColor: Colors.grey[900],
        title: const Text(
          'Exit Quiz?',
          style: TextStyle(color: Colors.white, fontWeight: FontWeight.bold),
        ),
        content: Text(
          'Your progress will be lost. Are you sure you want to exit?',
          style: TextStyle(color: Colors.grey[300]),
        ),
        actions: [
          TextButton(
            onPressed: () => Navigator.pop(context),
            child: const Text('Cancel', style: TextStyle(color: Colors.grey)),
          ),
          TextButton(
            onPressed: () {
              Navigator.pop(context);
              AppNavigation.NavigationBack(context);
            },
            child: const Text('Exit', style: TextStyle(color: Colors.red)),
          ),
        ],
      ),
    );
  }
}

// Original Quiz Screen Widget
class _QuizScreen extends StatelessWidget {
  final VoidCallback onSubmitQuiz;

  const _QuizScreen({required this.onSubmitQuiz});

  @override
  Widget build(BuildContext context) {
    return Column(
      children: [
        _ProgressBar(),
        Expanded(
          child: SingleChildScrollView(
            padding: EdgeInsets.all(30.w),
            child: _QuestionContent(),
          ),
        ),
        _NavigationButtons(onSubmitQuiz: onSubmitQuiz),
      ],
    );
  }
}

// Original Progress Bar Widget
class _ProgressBar extends StatelessWidget {
  @override
  Widget build(BuildContext context) {
    final provider = context.watch<LevelQuizProvider>();

    return Container(
      padding: EdgeInsets.symmetric(horizontal: 30.w, vertical: 20.h),
      child: Column(
        children: [
          Row(
            mainAxisAlignment: MainAxisAlignment.spaceBetween,
            children: [
              Text(
                '${provider.currentQuestionIndex + 1}/${provider.totalQuestions}',
                style: TextStyle(
                  color: Colors.white,
                  fontSize: 42.sp,
                  fontWeight: FontWeight.bold,
                ),
              ),
              Text(
                '${provider.answeredCount}/${provider.totalQuestions} answered',
                style: TextStyle(
                  color: Colors.grey[400],
                  fontSize: 38.sp,
                ),
              ),
            ],
          ),
          SizedBox(height: 15.h),
          ClipRRect(
            borderRadius: BorderRadius.circular(10),
            child: LinearProgressIndicator(
              value: provider.progressPercentage,
              backgroundColor: Colors.grey[800],
              valueColor: const AlwaysStoppedAnimation<Color>(Colors.blue),
              minHeight: 8,
            ),
          ),
        ],
      ),
    );
  }
}

// Original Question Content Widget
class _QuestionContent extends StatelessWidget {
  @override
  Widget build(BuildContext context) {
    final provider = context.watch<LevelQuizProvider>();
    final question = provider.currentQuestion;

    if (question == null) return const SizedBox.shrink();

    return Column(
      crossAxisAlignment: CrossAxisAlignment.start,
      children: [
        Text(
          'Question ${provider.currentQuestionIndex + 1} of ${provider.totalQuestions}',
          style: TextStyle(
            color: Colors.blue,
            fontSize: 40.sp,
            fontWeight: FontWeight.w600,
          ),
        ),
        SizedBox(height: 20.h),
        Container(
          width: double.infinity,
          padding: EdgeInsets.all(25.h),
          decoration: BoxDecoration(
            color: Colors.blue.withOpacity(0.1),
            borderRadius: BorderRadius.circular(12),
            border: Border.all(color: Colors.blue.withOpacity(0.3)),
          ),
          child: Text(
            question.question,
            style: TextStyle(
              color: Colors.white,
              fontSize: 45.sp,
              fontWeight: FontWeight.w500,
              height: 1.5,
            ),
          ),
        ),
        SizedBox(height: 30.h),
        ...question.options.asMap().entries.map((entry) {
          return _OptionCard(
            option: entry.value,
            index: entry.key,
          );
        }),
      ],
    );
  }
}

// Original Option Card Widget (circle/icon properly sized to match rest of app)
class _OptionCard extends StatelessWidget {
  final String option;
  final int index;

  const _OptionCard({
    required this.option,
    required this.index,
  });

  @override
  Widget build(BuildContext context) {
    final provider = context.watch<LevelQuizProvider>();
    final isSelected =
        provider.getUserAnswer(provider.currentQuestionIndex) == option;

    return GestureDetector(
      onTap: () => provider.selectAnswer(option),
      child: Container(
        margin: EdgeInsets.only(bottom: 20.h),
        padding: EdgeInsets.all(25.h),
        decoration: BoxDecoration(
          color: isSelected ? Colors.blue.withOpacity(0.2) : Colors.grey[900],
          borderRadius: BorderRadius.circular(12),
          border: Border.all(
            color: isSelected ? Colors.blue : Colors.grey[800]!,
            width: 2,
          ),
        ),
        child: Row(
          children: [
            Container(
              width: 80.w,
              height: 80.w,
              decoration: BoxDecoration(
                color: isSelected ? Colors.blue : Colors.transparent,
                shape: BoxShape.circle,
                border: Border.all(
                  color: isSelected ? Colors.blue : Colors.grey[600]!,
                  width: 2,
                ),
              ),
              child: Center(
                child: Text(
                  String.fromCharCode(65 + index),
                  style: TextStyle(
                    color: isSelected ? Colors.white : Colors.grey[400],
                    fontSize: 38.sp,
                    fontWeight: FontWeight.bold,
                  ),
                ),
              ),
            ),
            SizedBox(width: 24.w),
            Expanded(
              child: Text(
                option,
                style: TextStyle(
                  color: isSelected ? Colors.white : Colors.grey[300],
                  fontSize: 42.sp,
                  fontWeight: isSelected ? FontWeight.w600 : FontWeight.normal,
                  height: 1.4,
                ),
              ),
            ),
            if (isSelected)
              Icon(
                Icons.check_circle,
                color: Colors.blue,
                size: 52.sp,
              ),
          ],
        ),
      ),
    );
  }
}

// Original Navigation Buttons Widget
class _NavigationButtons extends StatelessWidget {
  final VoidCallback onSubmitQuiz;

  const _NavigationButtons({required this.onSubmitQuiz});

  @override
  Widget build(BuildContext context) {
    final provider = context.watch<LevelQuizProvider>();

    return Container(
      padding: EdgeInsets.all(30.w),
      decoration: BoxDecoration(
        color: AppColors.backgroundColor,
        border: Border(
          top: BorderSide(color: AppColors.borderColor, width: 1),
        ),
      ),
      child: Row(
        children: [
          if (!provider.isFirstQuestion) ...[
            Expanded(
              child: _PreviousButton(),
            ),
            SizedBox(width: 20.w),
          ],
          Expanded(
            child: _NextSubmitButton(onSubmitQuiz: onSubmitQuiz),
          ),
        ],
      ),
    );
  }
}

// Original Previous Button Widget
class _PreviousButton extends StatelessWidget {
  @override
  Widget build(BuildContext context) {
    final provider = context.read<LevelQuizProvider>();

    return GestureDetector(
      onTap: provider.previousQuestion,
      child: Container(
        padding: EdgeInsets.symmetric(vertical: 22.h),
        decoration: BoxDecoration(
          color: Colors.grey[800],
          borderRadius: BorderRadius.circular(12),
          border: Border.all(color: Colors.grey[700]!),
        ),
        child: Row(
          mainAxisAlignment: MainAxisAlignment.center,
          children: [
            const Icon(Icons.arrow_back, color: Colors.white, size: 22),
            SizedBox(width: 10.w),
            Text(
              'Previous',
              style: TextStyle(
                color: Colors.white,
                fontSize: 42.sp,
                fontWeight: FontWeight.w600,
              ),
            ),
          ],
        ),
      ),
    );
  }
}

// Original Next/Submit Button Widget
class _NextSubmitButton extends StatelessWidget {
  final VoidCallback onSubmitQuiz;

  const _NextSubmitButton({required this.onSubmitQuiz});

  @override
  Widget build(BuildContext context) {
    final provider = context.watch<LevelQuizProvider>();

    return GestureDetector(
      onTap: () {
        if (provider.isLastQuestion && provider.canSubmit) {
          onSubmitQuiz();
        } else if (!provider.isLastQuestion) {
          provider.nextQuestion();
        }
      },
      child: Container(
        padding: EdgeInsets.symmetric(vertical: 22.h),
        decoration: BoxDecoration(
          gradient: LinearGradient(
            colors: (provider.isLastQuestion && provider.canSubmit)
                ? [Colors.green, Colors.green[700]!]
                : [Colors.blue, Colors.blue[700]!],
            begin: Alignment.topLeft,
            end: Alignment.bottomRight,
          ),
          borderRadius: BorderRadius.circular(12),
          boxShadow: [
            BoxShadow(
              color: (provider.isLastQuestion && provider.canSubmit)
                  ? Colors.green.withOpacity(0.3)
                  : Colors.blue.withOpacity(0.3),
              blurRadius: 10,
              offset: const Offset(0, 4),
            ),
          ],
        ),
        child: Row(
          mainAxisAlignment: MainAxisAlignment.center,
          children: [
            Text(
              provider.isLastQuestion
                  ? (provider.canSubmit ? 'Submit Quiz' : 'Answer All')
                  : 'Next',
              style: TextStyle(
                color: Colors.white,
                fontSize: 42.sp,
                fontWeight: FontWeight.bold,
              ),
            ),
            SizedBox(width: 10.w),
            Icon(
              provider.isLastQuestion ? Icons.check : Icons.arrow_forward,
              color: Colors.white,
              size: 22,
            ),
          ],
        ),
      ),
    );
  }
}

Widget vSpace(double height) => SizedBox(height: height);
