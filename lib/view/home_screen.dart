import 'dart:math';
import 'package:firebase_messaging/firebase_messaging.dart';
import 'package:flutter/material.dart';
import 'package:flutter_screenutil_plus/flutter_screenutil_plus.dart';
import 'package:in_app_review/in_app_review.dart';
import 'package:learning_cyber_security/ads/ads_loading_util.dart';
import 'package:learning_cyber_security/utils/app_colors.dart';
import 'package:learning_cyber_security/utils/app_constants.dart';
import 'package:learning_cyber_security/utils/custom_text.dart';
import 'package:learning_cyber_security/utils/custome_buttom.dart';
import 'package:learning_cyber_security/utils/navigation.dart';
import 'package:learning_cyber_security/view/bookmark_screen.dart';
import 'package:learning_cyber_security/view/daily_update_screen.dart';
import 'package:learning_cyber_security/view/premium_screen.dart';
import 'package:learning_cyber_security/view/progress_screen.dart';
import 'package:learning_cyber_security/view/quiz_level_selector_screen.dart';
import 'package:learning_cyber_security/view/setting_page.dart';
import 'package:learning_cyber_security/view/topic_screen.dart';
import 'package:learning_cyber_security/view/ai_chat_screen.dart';
import 'package:learning_cyber_security/view_model/fetch_data_provider.dart';
import 'package:learning_cyber_security/view_model/level_quiz_provider.dart';
import 'package:learning_cyber_security/view_model/progress_provider.dart';
import 'package:learning_cyber_security/view_model/provider_screen.dart';
import 'package:provider/provider.dart';
import 'package:shared_preferences/shared_preferences.dart';
import 'dart:ui';

import '../ads/AdsVariable.dart';
import '../ads/ads_init_utils.dart';
import '../ads/analytics_service.dart';
import '../l10n/app_localizations.dart';
import '../utils/custom_appbar.dart';
import '../utils/progress_widgets.dart';
import '../view_model/coin_managment.dart';

class HomeScreen extends StatefulWidget {
  const HomeScreen({super.key});

  @override
  State<HomeScreen> createState() => _HomeScreenState();
}

class _HomeScreenState extends State<HomeScreen> {
  final int _hoveredIndex = -1;
  int currentCoins = 0;

  @override
  void initState() {
    WidgetsBinding.instance.addPostFrameCallback((timeStamp) async {
      showLog("this is home native ad ${AdsVariable.homeNativeAd}");
      showLog("this is home native ad ${AdsVariable.cs_home_nativeAd}");

      if (AdsVariable.homeNativeAd == null) {
        print("home ad is null");
        AdsVariable.homeNativeAd =
        await AdsLoadUtil().loadHomeNative(AdsVariable.cs_home_nativeAd, true);
        print("first home ad is null after");
      } else {
        print("home ad is not null");
      }
      FirebaseAnalyticsService.logEvent(eventName: "CS_HOME_SCREEN");
      _fetchCoins();
      _initializeNotifications();
      setState(() {

      });
    });
    super.initState();
  }


  Future<void> _initializeNotifications() async {
    FirebaseMessaging messaging = FirebaseMessaging.instance;

    // Request permission
    await messaging.requestPermission(
      alert: true,
      badge: true,
      sound: true,
    );

    // Get FCM token
    String? token = await messaging.getToken();
    print("FCM Token: $token");

    // Subscribe to topic for all users
    await messaging.subscribeToTopic('all_users');

    // // Handle foreground messages
    // FirebaseMessaging.onMessage.listen((RemoteMessage message) {
    //   print('Foreground message: ${message.notification?.title}');
    //   if (message.notification != null) {
    //     // Show dialog or local notification
    //     _showNotificationDialog(message);
    //   }
    // });

    // Handle notification tap when app is in background
    FirebaseMessaging.onMessageOpenedApp.listen((RemoteMessage message) {
      print('Notification tapped: ${message.data}');
      // Handle navigation based on message.data
    });

    // Handle notification tap when app is terminated
    RemoteMessage? initialMessage = await messaging.getInitialMessage();
    if (initialMessage != null) {
      print('App opened from notification: ${initialMessage.data}');
      // Handle navigation
    }

    final InAppReview _inAppReview = InAppReview.instance;
    _inAppReview.requestReview();
  }


  Future<void> _fetchCoins() async {
    final prefs =
    await SharedPreferences.getInstance();
    prefs.setBool('isFirstLaunch', false);

    String deviceId = await context.read<CoinProvider>().getRandomId();

    // Fetch updated coins from Provider
    await context.read<CoinProvider>().fetchCoins();

    // Now read the updated value
    setState(() {
      currentCoins = context.read<CoinProvider>().coins;
      print("Correct coin is $currentCoins"); // Now it will match!
    });
  }


  @override
  Widget build(BuildContext context) {
    return Scaffold(
      backgroundColor: Colors.black,
      body: Stack(
        children: [
          Positioned(
            top: 0,
            left: 0,
            right: 0,
            child: Container(
              height: 400.h,
              decoration: BoxDecoration(
                gradient: LinearGradient(
                  begin: Alignment.topCenter,
                  end: Alignment.bottomCenter,
                  colors: [
                    const Color(0xFF232526).withOpacity(0.5),
                    const Color(0xFF414345).withOpacity(0.3),
                    Colors.transparent,
                  ],
                  stops: [0.0, 0.5, 1.0],
                ),
              ),
            ),
          ),

          Column(
            children: [
              Padding(
                padding: EdgeInsets.only(left: 50.w, right: 50.w),
                child: ClipRRect(
                  borderRadius: BorderRadius.only(
                    bottomLeft: Radius.circular(30.r),
                    bottomRight: Radius.circular(30.r),
                  ),
                  child: SizedBox(
                    width: 1080.w,
                    height: 200.h,
                    child: BackdropFilter(
                      filter: ImageFilter.blur(sigmaX: 15, sigmaY: 15),
                      child: Container(
                        padding: EdgeInsets.only(top: 100.h),
                        width: double.infinity,
                        child: Row(
                          mainAxisAlignment: MainAxisAlignment.center,
                          children: [
                            CustomeButtomTrasperant(
                              height: 110.w,
                              width: 110.w,
                              padding: EdgeInsets.all(15.h),
                              child: Image.asset(
                                "assets/home/setting-lines.png",
                              ),
                              onTap: () {
                                AppNavigation.NavigationPush(
                                  context,
                                  SettingPage(),
                                );
                              },
                            ),

                            Spacer(),

                            CustomText(
                              text: AppLocalizations.of(context)?.aiCyberSecurity ??"AI Cyber Learn",
                              fontSize: 50,
                              textColor: AppColors.primaryText,
                              fontFamily: 'obold',
                              width: 650,
                              maxline: 1,
                              align: TextAlign.center,
                            ),
                            Spacer(),

                            // Menu button
                            Consumer<PremiumProvider>(
                              builder: (context, value, child) {
                                return value.isPurchased
                                    ?Container(
                                  height: 110.w,
                                  width: 110.w,
                                )
                                  :CustomeButtomTrasperant(
                                  height: 110.w,
                                  width: 110.w,
                                  padding: EdgeInsets.all(10.h),
                                  child: Image.asset("assets/home/crown.png"),
                                  onTap: () {
                                    AppNavigation.NavigationPush(
                                      context,
                                      PremiumScreen(
                                        isFromSplash: false,
                                        onDone: () {},
                                      ),
                                    );
                                  },
                                );
                              }
                            ),
                          ],
                        ),
                      ),
                    ),
                  ),
                ),
              ),

              Expanded(
                child: ListView(
                  padding: EdgeInsets.only(top: 30.h, left: 50.w, right: 50.w, bottom: 30.h),
                  children: [
                    _buildProgressSummaryCard(context),

                    SizedBox(height: 26.h),

                    CustomeButtomTrasperant(
                      height: 130.h,
                      width: 1080.w,
                      onTap: () {
                        AdsSplashUtils.onShowAds(context, () {
                          AppNavigation.NavigationPush(context, TopicScreen());
                        });
                      },
                      padding: EdgeInsets.only(left: 20.w, right: 40.w),
                      child: Row(
                        children: [
                          Container(
                            padding: EdgeInsets.all(18.w),
                            child: Image.asset(
                              'assets/home/learning.png',
                              height: 55.h,
                            ),
                          ),

                          hSpace(60.w),

                          Expanded(
                            child: CustomText(
                              text: AppLocalizations.of(context)?.startLearning ??'Start Learning',
                              fontSize: 45,
                              textColor: AppColors.primaryText,
                              fontFamily: 'osemibold',
                              width: 650,
                              maxline: 1,
                            ),
                          ),

                          Icon(
                            Icons.arrow_forward_ios_rounded,
                            color: AppColors.forwardIconColor,
                            size: 50.sp,
                          ),
                        ],
                      ),
                    ),

                    SizedBox(height: 20.h),

                    CustomeButtomTrasperant(
                      height: 130.h,
                      width: 1080.w,
                      onTap: () {
                        AdsSplashUtils.onShowAds(context, () {
                          AppNavigation.NavigationPush(
                            context,
                            QuizLevelSelectorScreen(),
                          );
                        });
                      },

                      padding: EdgeInsets.only(left: 20.w, right: 40.w),
                      child: Row(
                        children: [
                          Container(
                            padding: EdgeInsets.all(18.w),
                            child: Image.asset(
                              'assets/home/quiz.png',
                              height: 55.h,
                            ),
                          ),

                          hSpace(60.w),

                          Expanded(
                            child: CustomText(
                              text: AppLocalizations.of(context)?.takequiz ?? 'Take Quiz',
                              fontSize: 45,
                              textColor: AppColors.primaryText,
                              fontFamily: 'osemibold',
                              width: 650,
                              maxline: 1,
                            ),
                          ),

                          Icon(
                            Icons.arrow_forward_ios_rounded,
                            color: AppColors.forwardIconColor,
                            size: 50.sp,
                          ),
                        ],
                      ),
                    ),

                    SizedBox(height: 20.h),

                    CustomeButtomTrasperant(
                      height: 130.h,
                      width: 1080.w,
                      onTap: () {
                        AdsSplashUtils.onShowAds(context, () {
                          AppNavigation.NavigationPush(context, AIChatScreen());
                        });
                      },

                      padding: EdgeInsets.only(left: 20.w, right: 40.w),
                      child: Row(
                        children: [
                          Container(
                            padding: EdgeInsets.all(18.w),
                            child: Image.asset(
                              'assets/home/chat-bot.png',
                              height: 55.h,
                            ),
                          ),

                          hSpace(60.w),

                          Expanded(
                            child: CustomText(
                              text: AppLocalizations.of(context)?.aiAssistant ??'AI Assistant',
                              fontSize: 45,
                              textColor: AppColors.primaryText,
                              fontFamily: 'osemibold',
                              width: 650,
                              maxline: 1,
                            ),
                          ),

                          Icon(
                            Icons.arrow_forward_ios_rounded,
                            color: AppColors.forwardIconColor,
                            size: 50.sp,
                          ),
                        ],
                      ),
                    ),

                    SizedBox(height: 20.h),

                    CustomeButtomTrasperant(
                      height: 130.h,
                      width: 1080.w,
                      onTap: () {
                        AdsSplashUtils.onShowAds(context, () {
                          AppNavigation.NavigationPush(
                            context,
                            DailyUpdateScreen(),
                          );
                        });
                      },

                      padding: EdgeInsets.only(left: 20.w, right: 40.w),
                      child: Row(
                        children: [
                          Container(
                            padding: EdgeInsets.all(18.w),
                            child: Image.asset(
                              'assets/home/calendar.png',
                              height: 55.h,
                            ),
                          ),

                          hSpace(60.w),

                          Expanded(
                            child: CustomText(
                              text: AppLocalizations.of(context)?.dailyBoost ??'Daily Boost',
                              fontSize: 45,
                              textColor: AppColors.primaryText,
                              fontFamily: 'osemibold',
                              width: 650,
                              maxline: 1,
                            ),
                          ),

                          Icon(
                            Icons.arrow_forward_ios_rounded,
                            color: AppColors.forwardIconColor,
                            size: 50.sp,
                          ),
                        ],
                      ),
                    ),

                    SizedBox(height: 20.h),

                    CustomeButtomTrasperant(
                      height: 130.h,
                      width: 1080.w,
                      onTap: () {
                        AdsSplashUtils.onShowAds(context, () {
                          AppNavigation.NavigationPush(
                            context,
                            BookmarksScreen(),
                          );
                        });
                      },

                      padding: EdgeInsets.only(left: 20.w, right: 40.w),
                      child: Row(
                        children: [
                          Container(
                            padding: EdgeInsets.all(18.w),
                            child: Image.asset(
                              'assets/home/bookmark.png',
                              height: 55.h,
                            ),
                          ),

                          hSpace(60.w),

                          Expanded(
                            child: CustomText(
                              text: AppLocalizations.of(context)?.bookmarks ??'Bookmarks',
                              fontSize: 45,
                              textColor: AppColors.primaryText,
                              fontFamily: 'osemibold',
                              width: 650,
                              maxline: 1,
                            ),
                          ),

                          Icon(
                            Icons.arrow_forward_ios_rounded,
                            color: AppColors.forwardIconColor,
                            size: 50.sp,
                          ),
                        ],
                      ),
                    ),
                  ],
                ),
              ),
            ],
          ),
        ],
      ),
        bottomNavigationBar:
        (AdsVariable.cs_home_nativeAd != "11")
            ? SafeArea(
          top: false,
          bottom: true,
          left: false,
          right: false,
          child: HomeNativeAdsWidget(
                        showHomeNativeAd: AdsVariable.homeNativeAd,
                        isHomeSmallNative: true,
                      ),
            )
            : Container(
          height: 0,
        ),
    );
  }

  Widget _buildProgressSummaryCard(BuildContext context) {
    return Consumer3<ProgressProvider, FetchDataProvider, LevelQuizProvider>(
      builder: (context, progressProvider, fetchProvider, levelProvider, _) {
        final summary = progressProvider.evaluateOverall(
          topics: fetchProvider.topics,
          levels: levelProvider.levels,
        );
        final pct = summary.overallPercentage;
        final ringColors = pct >= 100
            ? const [Color(0xFF16A34A), Color(0xFF4ADE80)]
            : const [Color(0xFF2563EB), Color(0xFF00E5FF)];

        return GlassCard(
          onTap: () {
            AppNavigation.NavigationPush(context, const ProgressScreen());
          },
          padding: EdgeInsets.symmetric(horizontal: 28.w, vertical: 26.h),
          borderColor: ringColors.last.withOpacity(0.32),
          gradientColors: [
            ringColors.first.withOpacity(0.18),
            Colors.white.withOpacity(0.04),
          ],
          child: Row(
            children: [
              CircularProgressRing(
                progress: summary.overallProgress,
                size: 160.w,
                strokeWidth: 14.w,
                gradientColors: ringColors,
                center: Text(
                  '$pct%',
                  style: TextStyle(
                    color: Colors.white,
                    fontSize: 40.sp,
                    fontFamily: 'obold',
                  ),
                ),
              ),
              SizedBox(width: 28.w),
              Expanded(
                child: Column(
                  crossAxisAlignment: CrossAxisAlignment.start,
                  children: [
                    Wrap(
                      crossAxisAlignment: WrapCrossAlignment.center,
                      spacing: 14.w,
                      runSpacing: 8.h,
                      children: [
                        Text(
                          'My Progress',
                          style: TextStyle(
                            color: Colors.white,
                            fontSize: 46.sp,
                            fontFamily: 'obold',
                          ),
                        ),
                        StatusBadge(
                          label: summary.rankTitle,
                          color: pct >= 100
                              ? Colors.greenAccent
                              : const Color(0xFF00E5FF),
                        ),
                      ],
                    ),
                    SizedBox(height: 10.h),
                    Text(
                      '${summary.passedSubtopics}/${summary.totalSubtopics} Topics • '
                      '${summary.passedLevels}/${summary.totalLevels} Levels',
                      maxLines: 1,
                      overflow: TextOverflow.ellipsis,
                      style: TextStyle(
                        color: Colors.white70,
                        fontSize: 34.sp,
                        fontFamily: 'sregular',
                      ),
                    ),
                    SizedBox(height: 14.h),
                    GradientProgressBar(
                      progress: summary.overallProgress,
                      height: 11.h,
                      gradientColors: ringColors,
                    ),
                  ],
                ),
              ),
              SizedBox(width: 14.w),
              Icon(
                Icons.arrow_forward_ios_rounded,
                color: ringColors.last,
                size: 48.sp,
              ),
            ],
          ),
        );
      },
    );
  }
}
