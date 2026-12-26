// quiz_level_selector_screen.dart
import 'dart:ui';

import 'package:flutter/material.dart';
import 'package:flutter_screenutil_plus/flutter_screenutil_plus.dart';
import 'package:learning_cyber_security/utils/custome_buttom.dart';
import 'package:learning_cyber_security/utils/globalVariables.dart';
import 'package:learning_cyber_security/view/premium_screen.dart';
import 'package:lottie/lottie.dart';
import 'package:provider/provider.dart';
import 'package:learning_cyber_security/view_model/level_quiz_provider.dart';
import 'package:learning_cyber_security/view_model/progress_provider.dart';
import '../ads/ads_init_utils.dart';
import '../ads/analytics_service.dart';
import '../l10n/app_localizations.dart';
import '../utils/app_colors.dart';
import '../utils/custom_appbar.dart';
import '../utils/custom_text.dart';
import '../utils/navigation.dart';
import '../utils/progress_widgets.dart';
import 'level_quiz_screen.dart' hide vSpace;

class QuizLevelSelectorScreen extends StatefulWidget {
  const QuizLevelSelectorScreen({super.key});

  @override
  State<QuizLevelSelectorScreen> createState() => _QuizLevelSelectorScreenState();
}

class _QuizLevelSelectorScreenState extends State<QuizLevelSelectorScreen> {

  @override
  void initState() {
    // TODO: implement initState
    FirebaseAnalyticsService.logEvent(eventName: "CS_QUIZ_LEVEL_SELECTOR_SCREEN");
    super.initState();
  }


  @override
  Widget build(BuildContext context) {
    return Scaffold(
      backgroundColor: AppColors.backgroundColor,
      body: Stack(
        children: [
          SizedBox(
            child: Consumer<LevelQuizProvider>(
              builder: (context, provider, _) {
                if (provider.isLoading) {
                  return Center(child:  Lottie.asset(
                    "assets/home/lodder2.json",
                    height: 250.h,
                  ),);
                }
                if (provider.error != null) {
                  return Center(
                    child: Text(
                      provider.error!,
                      style: const TextStyle(color: Colors.white),
                    ),
                  );
                }
                final levels = provider.levels;
                return ListView.builder(
                  padding: EdgeInsets.only(left: 50.w, right: 50.w, top: 230.h),
                  itemCount: levels.length,
                  itemBuilder: (context, index) {
                    final level = levels[index];
                    final record =
                        context.watch<ProgressProvider>().getLevelRecord(level);
                    final isPassed = record?.passed ?? false;

                    return CustomeButtomTrasperant(
                      height: record != null ? 305.h : 250.h,
                      width: 1080.w,
                      margin: EdgeInsets.only(bottom: 20.h),
                      child: Padding(
                        padding: EdgeInsets.all(24.w),
                        child: Column(
                          crossAxisAlignment: CrossAxisAlignment.start,
                          mainAxisAlignment: MainAxisAlignment.center,
                          children: [
                            Row(
                              children: [
                                Expanded(
                                  child: Text(
                                    level.title,
                                    maxLines: 2,
                                    overflow: TextOverflow.ellipsis,
                                    style: TextStyle(
                                      fontSize: 50.sp,
                                      color: AppColors.primaryText,
                                      fontFamily: 'obold',
                                    ),
                                  ),
                                ),
                                if (record != null) ...[
                                  SizedBox(width: 12.w),
                                  StatusBadge(
                                    label: isPassed
                                        ? 'PASSED ${record.bestPercentage.round()}%'
                                        : 'BEST ${record.bestPercentage.round()}%',
                                    color: isPassed
                                        ? Colors.greenAccent
                                        : Colors.orangeAccent,
                                    icon: isPassed
                                        ? Icons.emoji_events_rounded
                                        : Icons.replay_rounded,
                                  ),
                                ],
                              ],
                            ),

                            vSpace(20.h),
                            Text(
                              level.description,
                              maxLines: 2,
                              overflow: TextOverflow.ellipsis,
                              style: TextStyle(
                                fontSize: 35.sp,
                                color: AppColors.secondaryText,
                                fontFamily: 'osemibold',
                              ),
                            ),
                            if (record != null) ...[
                              vSpace(20.h),
                              GradientProgressBar(
                                progress: (record.bestPercentage / 100.0)
                                    .clamp(0.0, 1.0),
                                height: 11.h,
                                gradientColors: isPassed
                                    ? const [Color(0xFF16A34A), Color(0xFF4ADE80)]
                                    : const [Color(0xFFEA580C), Color(0xFFFBBF24)],
                              ),
                            ],
                          ],
                        ),
                      ),
                      onTap: () {
                        if(GlobalVariables.isPremiumUser){
                          provider.selectLevel(index);
                          AppNavigation.NavigationPush(context, LevelQuizScreen(levelIndex: index));
                        }
                        else{
                          AppNavigation.NavigationPush(
                              context,
                              PremiumScreen(
                                  isFromSplash: false,
                                  onDone: (){
                                    provider.selectLevel(index);
                                    AppNavigation.NavigationPush(context, LevelQuizScreen(levelIndex: index));
                           }));
                        }
                      },
                    );

                    //   GestureDetector(
                    //   onTap: () {
                    //     provider.selectLevel(index);
                    //     Navigator.push(
                    //       context,
                    //       MaterialPageRoute(
                    //         builder: (_) => LevelQuizScreen(levelIndex: index),
                    //       ),
                    //     );
                    //   },
                    //   child: Container(
                    //     margin: const EdgeInsets.symmetric(vertical: 8),
                    //     decoration: BoxDecoration(
                    //       color: Colors.white.withOpacity(0.2),
                    //       borderRadius: BorderRadius.circular(20),
                    //       border: Border.all(
                    //         color: Colors.white.withOpacity(0.3),
                    //       ),
                    //       boxShadow: [
                    //         BoxShadow(
                    //           color: Colors.black.withOpacity(0.2),
                    //           blurRadius: 10,
                    //           offset: const Offset(0, 5),
                    //         ),
                    //       ],
                    //     ),
                    //     child: ClipRRect(
                    //       borderRadius: BorderRadius.circular(20),
                    //       child: Padding(
                    //         padding: const EdgeInsets.all(24),
                    //         child: Column(
                    //           crossAxisAlignment: CrossAxisAlignment.start,
                    //           children: [
                    //             Text(
                    //               level.title,
                    //               style: const TextStyle(
                    //                 color: Colors.white,
                    //                 fontSize: 20,
                    //                 fontWeight: FontWeight.bold,
                    //               ),
                    //             ),
                    //             const SizedBox(height: 8),
                    //             Text(
                    //               level.description,
                    //               style: const TextStyle(
                    //                 color: Colors.white70,
                    //                 fontSize: 14,
                    //               ),
                    //             ),
                    //           ],
                    //         ),
                    //       ),
                    //     ),
                    //   ),
                    // );
                  },
                );
              },
            ),
          ),
          Positioned(
            top: 0,
            child: CustomAppbar(
              onTap: () {
                AdsSplashUtils.onShowAds(context, () {
                  AppNavigation.NavigationBack(context);
                });
              },
              name: AppLocalizations.of(context)?.quizlevels ??'Quiz Levels',
            ),
          ),
        ],
      ),
    );
  }
}
