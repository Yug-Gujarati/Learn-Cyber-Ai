// quiz_screen.dart
import 'package:flutter/material.dart';
import 'package:flutter_screenutil_plus/flutter_screenutil_plus.dart';
import 'package:learning_cyber_security/utils/custom_text.dart';
import 'package:learning_cyber_security/utils/custome_buttom.dart';
import 'package:lottie/lottie.dart';
import 'package:provider/provider.dart';
import 'package:learning_cyber_security/utils/app_colors.dart';
import 'package:learning_cyber_security/utils/custom_appbar.dart';
import 'package:learning_cyber_security/utils/navigation.dart';
import 'package:learning_cyber_security/utils/quiz_ui_components.dart';
import 'package:learning_cyber_security/view/progress_screen.dart';
import 'package:learning_cyber_security/view_model/progress_provider.dart';

import '../ads/ads_init_utils.dart';
import '../ads/analytics_service.dart';
import '../l10n/app_localizations.dart';
import '../view_model/quiz_provider.dart';

class QuizScreen extends StatefulWidget {
  final String subtopicTitle;
  final String collectionName;
  final String displayTitle;

  const QuizScreen({
    super.key,
    required this.subtopicTitle,
    this.collectionName = '',
    this.displayTitle = '',
  });

  @override
  State<QuizScreen> createState() => _QuizScreenState();
}

class _QuizScreenState extends State<QuizScreen> {
  @override
  void initState() {
    FirebaseAnalyticsService.logEvent(eventName: "CS_QUIZ_SCREEN");
    super.initState();
  }

  String get _effectiveTitle => widget.displayTitle.trim().isNotEmpty
      ? widget.displayTitle.trim()
      : widget.subtopicTitle;

  @override
  Widget build(BuildContext context) {
    return ChangeNotifierProvider(
      create: (_) => QuizProvider(subtopicTitle: widget.subtopicTitle),
      child: Consumer<QuizProvider>(
        builder: (context, provider, child) {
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
                  provider.showResults
                      ? _buildResults(context, provider)
                      : Padding(
                          padding: EdgeInsets.only(left: 50.w, right: 50.w),
                          child: _buildBody(context, provider),
                        ),
                  CustomAppbar(
                    onTap: () {
                      AdsSplashUtils.onShowAds(context, () {
                        if (provider.showResults || !provider.hasProgress()) {
                          AppNavigation.NavigationBack(context);
                        } else {
                          _showExitConfirmation(context);
                        }
                      });
                    },
                    name: _effectiveTitle,
                  ),
                ],
              ),
            ),
          );
        },
      ),
    );
  }

  Widget _buildBody(BuildContext context, QuizProvider provider) {
    if (provider.isLoading) {
      return _LoadingScreen();
    } else if (provider.error != null) {
      return _ErrorScreen(error: provider.error!);
    } else if (!provider.hasQuiz) {
      return _NoQuizScreen();
    } else {
      return _QuizScreen(
        onSubmitQuiz: () {
          final progressProvider = context.read<ProgressProvider>();
          provider.submitQuiz(
            onCompleted: (score, total) async {
              final isNewBest = await progressProvider.recordTopicQuizResult(
                collectionName: widget.collectionName,
                documentId: widget.subtopicTitle,
                title: _effectiveTitle,
                score: score,
                totalQuestions: total,
              );
              if (mounted && isNewBest) {
                provider.setNewBest(true);
              }
            },
          );
        },
      );
    }
  }

  Widget _buildResults(BuildContext context, QuizProvider provider) {
    final loc = AppLocalizations.of(context);
    final displayQuestions = provider.quizData!.questions
        .map(
          (q) => QuizDisplayQuestion(
            question: q.question,
            options: q.options,
            answer: q.answer,
          ),
        )
        .toList();

    return QuizResultView(
      correctAnswers: provider.correctAnswers,
      totalQuestions: provider.totalQuestions,
      scorePercentage: provider.scorePercentage,
      hasPassed: provider.hasPassed,
      isNewBest: provider.isNewBest,
      questions: displayQuestions,
      getUserAnswer: provider.getUserAnswer,
      isAnswerCorrect: provider.isAnswerCorrect,
      retakeLabel: loc?.retakequiz ?? 'Retake Quiz',
      finishLabel: loc?.finish ?? 'Finish',
      congratulationsLabel: loc?.congratulations ?? 'Congratulations!',
      keepLearningLabel: loc?.keeplearning ?? 'Keep Learning!',
      reviewAnswersLabel: loc?.reviewanswers ?? 'Review Answers',
      onRetake: () {
        AdsSplashUtils.onShowAds(context, () {
          provider.retakeQuiz();
        });
      },
      onFinish: () {
        AdsSplashUtils.onShowAds(context, () {
          AppNavigation.NavigationBack(context);
        });
      },
      onViewProgress: () {
        AppNavigation.NavigationPush(context, const ProgressScreen());
      },
    );
  }

  void _showExitConfirmation(BuildContext context) {
    showDialog(
      context: context,
      builder: (context) => AlertDialog(
        backgroundColor: Colors.grey[900],
        title: Text(
          AppLocalizations.of(context)?.exitquiz ?? 'Exit Quiz?',
          style: const TextStyle(
              color: Colors.white, fontWeight: FontWeight.bold),
        ),
        content: Text(
          AppLocalizations.of(context)?.yourprogresswillbe ??
              'Your progress will be lost. Are you sure you want to exit?',
          style: TextStyle(color: Colors.grey[300]),
        ),
        actions: [
          TextButton(
            onPressed: () => Navigator.pop(context),
            child: Text(
              AppLocalizations.of(context)?.cancel ?? 'Cancel',
              style: const TextStyle(color: Colors.grey),
            ),
          ),
          TextButton(
            onPressed: () {
              Navigator.pop(context);
              AppNavigation.NavigationBack(context);
            },
            child: Text(
              AppLocalizations.of(context)?.exit ?? 'Exit',
              style: const TextStyle(color: Colors.red),
            ),
          ),
        ],
      ),
    );
  }
}

// Loading Screen
class _LoadingScreen extends StatelessWidget {
  @override
  Widget build(BuildContext context) {
    return Center(
      child: Column(
        mainAxisAlignment: MainAxisAlignment.center,
        children: [
          Lottie.asset(
            "assets/home/lodder2.json",
            height: 200.h,
          ),
          SizedBox(height: 30.h),
          Text(
            AppLocalizations.of(context)?.loadingQuiz ?? 'Loading Quiz...',
            style: TextStyle(
              color: Colors.white,
              fontSize: 45.sp,
              fontWeight: FontWeight.w600,
            ),
          ),
          SizedBox(height: 10.h),
          Text(
            AppLocalizations.of(context)?.pleaseWait ?? 'Please wait',
            style: TextStyle(color: Colors.grey[400], fontSize: 35.sp),
          ),
        ],
      ),
    );
  }
}

// Error Screen
class _ErrorScreen extends StatelessWidget {
  final String error;

  const _ErrorScreen({required this.error});

  @override
  Widget build(BuildContext context) {
    final provider = context.read<QuizProvider>();

    return Center(
      child: Padding(
        padding: EdgeInsets.all(40.h),
        child: Column(
          mainAxisAlignment: MainAxisAlignment.center,
          children: [
            const Icon(Icons.error_outline, color: Colors.red, size: 80),
            SizedBox(height: 30.h),
            Text(
              AppLocalizations.of(context)?.somthingwentwrong ??
                  'Something went wrong',
              style: TextStyle(
                color: Colors.white,
                fontSize: 50.sp,
                fontWeight: FontWeight.bold,
              ),
            ),
            SizedBox(height: 15.h),
            Text(
              error,
              style: TextStyle(color: Colors.grey[400], fontSize: 38.sp),
              textAlign: TextAlign.center,
            ),
            SizedBox(height: 40.h),
            GestureDetector(
              onTap: () => provider.retryLoadQuiz(),
              child: Container(
                padding: EdgeInsets.symmetric(horizontal: 40.w, vertical: 20.h),
                decoration: BoxDecoration(
                  gradient: LinearGradient(
                    colors: [Colors.blue, Colors.blue[700]!],
                  ),
                  borderRadius: BorderRadius.circular(12),
                ),
                child: Row(
                  mainAxisSize: MainAxisSize.min,
                  children: [
                    const Icon(Icons.refresh, color: Colors.white, size: 20),
                    SizedBox(width: 10.w),
                    Text(
                      AppLocalizations.of(context)?.retry ?? 'Retry',
                      style: TextStyle(
                        color: Colors.white,
                        fontSize: 38.sp,
                        fontWeight: FontWeight.bold,
                      ),
                    ),
                  ],
                ),
              ),
            ),
            SizedBox(height: 20.h),
          ],
        ),
      ),
    );
  }
}

// No Quiz Screen
class _NoQuizScreen extends StatelessWidget {
  @override
  Widget build(BuildContext context) {
    return Center(
      child: Padding(
        padding: EdgeInsets.all(40.h),
        child: Column(
          mainAxisAlignment: MainAxisAlignment.center,
          children: [
            const Icon(Icons.quiz_outlined, color: Colors.grey, size: 80),
            SizedBox(height: 30.h),
            Text(
              'No Quiz Available',
              style: TextStyle(
                color: Colors.white,
                fontSize: 50.sp,
                fontWeight: FontWeight.bold,
              ),
            ),
            SizedBox(height: 15.h),
            Text(
              'This topic doesn\'t have a quiz yet',
              style: TextStyle(color: Colors.grey[400], fontSize: 38.sp),
              textAlign: TextAlign.center,
            ),
            SizedBox(height: 40.h),
          ],
        ),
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
    return Padding(
      padding: EdgeInsets.only(top: 220.h),
      child: Column(
        children: [
          _ProgressBar(),
          vSpace(30.h),
          Expanded(
            child: SingleChildScrollView(
              padding: EdgeInsets.all(30.w),
              child: _QuestionContent(),
            ),
          ),
          _NavigationButtons(onSubmitQuiz: onSubmitQuiz),
        ],
      ),
    );
  }
}

// Original Progress Bar Widget
class _ProgressBar extends StatelessWidget {
  @override
  Widget build(BuildContext context) {
    final provider = context.watch<QuizProvider>();

    return Container(
      padding: EdgeInsets.symmetric(horizontal: 30.w, vertical: 20.h),
      child: Column(
        children: [
          Row(
            mainAxisAlignment: MainAxisAlignment.spaceBetween,
            children: [
              CustomText(
                text:
                    '${provider.currentQuestionIndex + 1}/${provider.totalQuestions}',
                fontSize: 45,
                textColor: AppColors.primaryText,
                fontFamily: 'sregular',
                width: 200,
                maxline: 1,
              ),
              CustomText(
                text:
                    '${provider.answeredCount}/${provider.totalQuestions} answered',
                fontSize: 45,
                textColor: AppColors.primaryText,
                fontFamily: 'sregular',
                width: 400,
                maxline: 1,
                align: TextAlign.end,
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
    final provider = context.watch<QuizProvider>();
    final question = provider.currentQuestion;

    if (question == null) return const SizedBox.shrink();

    return Column(
      crossAxisAlignment: CrossAxisAlignment.start,
      children: [
        Container(
          width: double.infinity,
          padding: EdgeInsets.all(25.h),
          decoration: BoxDecoration(
            color: AppColors.questionContainer,
            borderRadius: BorderRadius.circular(12),
            border: Border.all(color: AppColors.questionContainerBorder),
          ),
          child: Text(
            question.question,
            style: TextStyle(
              color: AppColors.primaryText,
              fontSize: 45.sp,
              fontFamily: 'sregular',
              height: 1.4,
            ),
          ),
        ),
        SizedBox(height: 30.h),
        ...question.options.asMap().entries.map((entry) {
          return _OptionCard(option: entry.value, index: entry.key);
        }),
      ],
    );
  }
}

// Original Option Card Widget
class _OptionCard extends StatelessWidget {
  final String option;
  final int index;

  const _OptionCard({required this.option, required this.index});

  @override
  Widget build(BuildContext context) {
    final provider = context.watch<QuizProvider>();
    final isSelected = provider.currentAnswer == option;

    return GestureDetector(
      onTap: () => provider.selectAnswer(option),
      child: Container(
        margin: EdgeInsets.only(bottom: 20.h),
        padding: EdgeInsets.all(25.h),
        decoration: BoxDecoration(
          gradient: LinearGradient(
            begin: Alignment.topLeft,
            end: Alignment.bottomRight,
            colors: isSelected
                ? [
                    Colors.white.withOpacity(0.15),
                    Colors.white.withOpacity(0.05),
                  ]
                : [
                    Colors.white.withOpacity(0.1),
                    Colors.white.withOpacity(0.03),
                  ],
          ),
          borderRadius: BorderRadius.circular(24.r),
          border: Border.all(
            width: 1,
            color: isSelected
                ? Colors.blue.withOpacity(0.5)
                : Colors.white.withOpacity(0.15),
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
                ),
              ),
              child: Center(
                child: Text(
                  String.fromCharCode(65 + index),
                  style: TextStyle(
                    color: AppColors.primaryText,
                    fontSize: 38.sp,
                    fontFamily: 'sregular',
                  ),
                ),
              ),
            ),
            SizedBox(width: 30.w),
            Expanded(
              child: Text(
                option,
                style: TextStyle(
                  color: AppColors.primaryText,
                  fontSize: 40.sp,
                  fontFamily: 'sregular',
                  height: 1.35,
                ),
              ),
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
    final provider = context.watch<QuizProvider>();

    return Container(
      padding: EdgeInsets.all(30.w),
      decoration: BoxDecoration(
        color: AppColors.backgroundColor,
        border: Border(top: BorderSide(color: AppColors.borderColor, width: 1)),
      ),
      child: Row(
        crossAxisAlignment: CrossAxisAlignment.start,
        children: [
          if (!provider.isFirstQuestion) ...[
            Expanded(child: _PreviousButton()),
            SizedBox(width: 20.w),
          ],
          Expanded(child: _NextSubmitButton(onSubmitQuiz: onSubmitQuiz)),
        ],
      ),
    );
  }
}

// Original Previous Button Widget
class _PreviousButton extends StatelessWidget {
  @override
  Widget build(BuildContext context) {
    final provider = context.read<QuizProvider>();

    return CustomeButtomTrasperant(
      height: 100.h,
      width: 950.w,
      child: Row(
        mainAxisAlignment: MainAxisAlignment.center,
        children: [
          Icon(Icons.arrow_back, color: AppColors.forwardIconColor, size: 22),
          SizedBox(width: 10.w),
          Flexible(
            child: Text(
              AppLocalizations.of(context)?.previous ?? 'Previous',
              overflow: TextOverflow.ellipsis,
              maxLines: 1,
              style: TextStyle(
                color: AppColors.primaryText,
                fontSize: 45.sp,
                fontFamily: 'obold',
              ),
            ),
          ),
        ],
      ),
      onTap: () {
        provider.previousQuestion();
      },
    );
  }
}

// Original Next/Submit Button Widget
class _NextSubmitButton extends StatelessWidget {
  final VoidCallback onSubmitQuiz;

  const _NextSubmitButton({required this.onSubmitQuiz});

  @override
  Widget build(BuildContext context) {
    final provider = context.watch<QuizProvider>();

    return CustomeButtomWithImage(
      height: 100.h,
      width: 950.w,
      image: "assets/intro/button.png",
      onTap: () {
        if (provider.isLastQuestion && provider.canSubmit) {
          onSubmitQuiz();
        } else if (!provider.isLastQuestion) {
          provider.nextQuestion();
        }
      },
      isShowAd: false,
      child: Row(
        mainAxisAlignment: MainAxisAlignment.center,
        children: [
          Flexible(
            child: Text(
              provider.isLastQuestion
                  ? (provider.canSubmit ? 'Submit Quiz' : 'Answer All')
                  : AppLocalizations.of(context)?.next ?? 'Next',
              overflow: TextOverflow.ellipsis,
              maxLines: 1,
              style: TextStyle(
                color: AppColors.primaryText,
                fontSize: 45.sp,
                fontFamily: 'obold',
              ),
            ),
          ),
          SizedBox(width: 10.w),
          Icon(
            provider.isLastQuestion ? Icons.check : Icons.arrow_forward,
            color: AppColors.forwardIconColor,
            size: 22,
          ),
        ],
      ),
    );
  }
}
