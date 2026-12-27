import 'dart:async';

import 'package:connectivity_plus/connectivity_plus.dart';
import 'package:flutter/cupertino.dart';
import 'package:flutter/material.dart';
import 'package:flutter_screenutil_plus/flutter_screenutil_plus.dart';
import 'package:learning_cyber_security/utils/app_colors.dart';
import 'package:learning_cyber_security/utils/app_constants.dart';
import 'package:learning_cyber_security/utils/custom_appbar.dart';
import 'package:learning_cyber_security/utils/custom_text.dart';
import 'package:learning_cyber_security/utils/custome_buttom.dart';
import 'package:learning_cyber_security/utils/globalVariables.dart';
import 'package:learning_cyber_security/utils/navigation.dart';
import 'package:learning_cyber_security/view/subTopic_screen.dart' hide vSpace;
import 'package:lottie/lottie.dart';
import 'package:provider/provider.dart';

import '../ads/ads_init_utils.dart';
import '../ads/analytics_service.dart';
import '../l10n/app_localizations.dart';
import '../model/topic_data.dart';
import '../utils/progress_widgets.dart';
import '../view_model/fetch_data_provider.dart';
import '../view_model/progress_provider.dart';

class TopicScreen extends StatefulWidget {
  const TopicScreen({super.key});

  @override
  State<TopicScreen> createState() => _TopicScreenState();
}

class _TopicScreenState extends State<TopicScreen> {
  bool _isConnected = true;
  StreamSubscription? _connectivitySubscription;

  @override
  void initState() {
    FirebaseAnalyticsService.logEvent(eventName: "CS_TOPIC_SCREEN");
    super.initState();
    _checkConnectivity();
    _connectivitySubscription = Connectivity().onConnectivityChanged.listen((result) {
      _updateConnectionStatus(result);
    });
  }

  @override
  void dispose() {
    _connectivitySubscription?.cancel();
    super.dispose();
  }

  void _updateConnectionStatus(dynamic result) {
    bool connected = true;
    if (result is List<ConnectivityResult>) {
      connected = !result.contains(ConnectivityResult.none) && result.isNotEmpty;
    } else if (result is ConnectivityResult) {
      connected = result != ConnectivityResult.none;
    }
    if (mounted && _isConnected != connected) {
      setState(() {
        _isConnected = connected;
      });
      if (connected) {
        context.read<FetchDataProvider>().fetchAllCollections();
      }
    }
  }

  Future<void> _checkConnectivity() async {
    bool connected = await GlobalVariables.isInternetConnected();
    if (mounted) {
      setState(() {
        _isConnected = connected;
      });
    }
  }

  void _onRefresh() async {
    await _checkConnectivity();
    if (_isConnected && mounted) {
      context.read<FetchDataProvider>().fetchAllCollections();
    }
  }

  Widget _buildNoInternetBox() {
    return Center(
      child: Padding(
        padding: EdgeInsets.symmetric(horizontal: 20.w),
        child: CustomeButtomTrasperant(
          height: 480.h,
          width: 1080.w,
          padding: EdgeInsets.all(35.w),
          onTap: () {},
          child: Column(
            mainAxisAlignment: MainAxisAlignment.center,
            children: [
              CustomeButtomTrasperant(
                height: 120.w,
                width: 120.w,
                padding: EdgeInsets.all(20.w),
                child: Icon(
                  Icons.wifi_off_rounded,
                  color: Colors.redAccent,
                  size: 60.sp,
                ),
                onTap: () {},
              ),
              SizedBox(height: 25.h),
              CustomText(
                text: 'No Internet Connection',
                fontSize: 44,
                textColor: AppColors.primaryText,
                fontFamily: 'omedium',
                width: 900,
                align: TextAlign.center,
                maxline: 1,
              ),
              SizedBox(height: 12.h),
              CustomText(
                text: 'Please check your internet connection',
                fontSize: 34,
                textColor: AppColors.secondaryText,
                fontFamily: 'sregular',
                width: 900,
                align: TextAlign.center,
                maxline: 2,
              ),
              SizedBox(height: 30.h),
              CustomeButtomTrasperant(
                height: 90.h,
                width: 350.w,
                padding: EdgeInsets.symmetric(horizontal: 20.w),
                onTap: _onRefresh,
                child: Row(
                  mainAxisAlignment: MainAxisAlignment.center,
                  children: [
                    Icon(
                      Icons.refresh_rounded,
                      color: AppColors.lightPrimary,
                      size: 40.sp,
                    ),
                    SizedBox(width: 12.w),
                    CustomText(
                      text: AppLocalizations.of(context)?.retry ?? 'Refresh',
                      fontSize: 38,
                      textColor: AppColors.lightPrimary,
                      fontFamily: 'omedium',
                      width: 180,
                      align: TextAlign.center,
                      maxline: 1,
                    ),
                  ],
                ),
              ),
            ],
          ),
        ),
      ),
    );
  }

  @override
  Widget build(BuildContext context) {
    return Scaffold(
      body: Stack(
        children: [
          Padding(
            padding: EdgeInsets.only(
              top: 210.h,
              bottom: 50.h,
              left: 50.w,
              right: 50.w,
            ),
            child: !_isConnected
                ? _buildNoInternetBox()
                : Consumer<FetchDataProvider>(
                    builder: (context, value, child) {
                if (value.isLoading) {
                  return Center(
                    child: Column(
                      mainAxisAlignment: MainAxisAlignment.center,
                      children: [
                        Lottie.asset(
                          "assets/home/lodder2.json",
                          height: 300.h,
                        ),
                        SizedBox(height: 16),
                        CustomText(
                          text: AppLocalizations.of(context)?.loadingTopic  ??  'Loading topics...',
                          fontSize: 40,
                          textColor: AppColors.primaryText,
                          fontFamily: 'oregular',
                          width: 900,
                          align: TextAlign.center,
                          maxline: 1,
                        ),
                      ],
                    ),
                  );
                }

                // Error state
                if (value.error.isNotEmpty) {
                  return Center(
                    child: Padding(
                      padding: const EdgeInsets.all(24.0),
                      child: Column(
                        mainAxisAlignment: MainAxisAlignment.center,
                        children: [
                          const Icon(
                            Icons.error_outline,
                            color: Colors.red,
                            size: 48,
                          ),
                          const SizedBox(height: 16),
                          CustomText(
                            text: 'Error Loading Data',
                            fontSize: 40,
                            textColor: AppColors.primaryText,
                            fontFamily: 'oregular',
                            width: 500,
                            maxline: 1,
                          ),

                          const SizedBox(height: 12),
                          Container(
                            padding: EdgeInsets.all(16),
                            decoration: BoxDecoration(
                              color: Colors.red.withOpacity(0.1),
                              borderRadius: BorderRadius.circular(8),
                              border: Border.all(
                                color: Colors.red.withOpacity(0.3),
                              ),
                            ),
                            child:  CustomText(
                                text: AppLocalizations.of(context)?. somthingwentwrong ?? "Something went wrong",
                                fontSize: 45,
                                textColor: AppColors.primaryText,
                                fontFamily: 'osemibold',
                                width: 900,
                                align: TextAlign.center,
                                maxline: 5)
                          ),
                          const SizedBox(height: 24),

                          ElevatedButton.icon(
                            onPressed: () => value.fetchAllCollections(),
                            icon: const Icon(Icons.refresh),
                            label: const Text('Retry'),
                            style: ElevatedButton.styleFrom(
                              backgroundColor: Colors.blue,
                              foregroundColor: Colors.white,
                              padding: EdgeInsets.symmetric(
                                horizontal: 24,
                                vertical: 12,
                              ),
                            ),
                          ),
                        ],
                      ),
                    ),
                  );
                }

                // Empty state
                if (value.topics.isEmpty) {
                  return Center(
                    child: Padding(
                      padding: const EdgeInsets.all(24.0),
                      child: Column(
                        mainAxisAlignment: MainAxisAlignment.center,
                        children: [
                          const Icon(
                            Icons.folder_off,
                            color: Colors.grey,
                            size: 64,
                          ),
                          const SizedBox(height: 16),
                          CustomText(
                            text: 'No Topics Found',
                            fontSize: 40,
                            textColor: AppColors.primaryText,
                            fontFamily: 'oregular',
                            width: 500,
                            maxline: 1,
                          ),

                          const SizedBox(height: 12),
                          Container(
                            padding: EdgeInsets.all(16),
                            decoration: BoxDecoration(
                              color: Colors.grey[900],
                              borderRadius: BorderRadius.circular(8),
                            ),
                            child: CustomText(
                              text:
                                  "Something went wrong, please check your internet connection",
                              fontSize: 50.sp,
                              textColor: AppColors.primaryText,
                              fontFamily: 'omedium',
                              width: 600,
                              maxline: 2,
                            ),
                          ),
                          const SizedBox(height: 24),
                          ElevatedButton.icon(
                            onPressed: () => value.fetchAllCollections(),
                            icon: const Icon(Icons.refresh),
                            label: const Text('Retry'),
                            style: ElevatedButton.styleFrom(
                              backgroundColor: Colors.blue,
                              foregroundColor: Colors.white,
                            ),
                          ),
                        ],
                      ),
                    ),
                  );
                }

                // Success state - show list of topics
                return RefreshIndicator(
                  onRefresh: () => value.fetchAllCollections(),
                  color: Colors.blue,
                  child: ListView.builder(
                    padding: EdgeInsets.zero,
                    itemCount: value.topics.length,
                    itemBuilder: (context, index) {

                      final topic = value.topics[index];

                      return TopicCard(topic: topic);
                    },
                  ),
                );
              },
            ),
          ),

          CustomAppbar(
            onTap: () {
              showLog("this is back button");
              AdsSplashUtils.onShowAds(context, () {
                Navigator.pop(context);
              });
            },
            name: AppLocalizations.of(context)?.topic ??"Topics",
          ),
        ],
      ),
    );
  }
}

// Topic Card Widget - Click to see subtopics
class TopicCard extends StatelessWidget {
  final TopicData topic;

  const TopicCard({super.key, required this.topic});

  @override
  Widget build(BuildContext context) {
    final summary = context.watch<ProgressProvider>().computeTopicSummary(topic);
    final pct = (summary.progress * 100).round();
    final barColors = summary.isCompleted
        ? const [Color(0xFF16A34A), Color(0xFF4ADE80)]
        : const [Color(0xFF2563EB), Color(0xFF00E5FF)];

    return CustomeButtomTrasperant(
      height: 235.h,
      width: 1080.w,
      padding: EdgeInsets.all(22.w),
      margin: EdgeInsets.only(bottom: 20.h),
      child: Column(
        mainAxisAlignment: MainAxisAlignment.center,
        children: [
          Row(
            children: [
              CustomeButtomTrasperant(
                height: 110.w,
                width: 110.w,
                padding: EdgeInsets.all(15.w),
                child: Icon(
                  summary.isCompleted
                      ? Icons.check_circle_rounded
                      : Icons.folder,
                  color: summary.isCompleted
                      ? Colors.greenAccent
                      : AppColors.lightPrimary,
                ),
                onTap: () {},
              ),

              SizedBox(width: 24.w),

              // Text content
              Expanded(
                child: Column(
                  crossAxisAlignment: CrossAxisAlignment.start,
                  mainAxisAlignment: MainAxisAlignment.center,
                  children: [
                    CustomText(
                      text: topic.collectionName,
                      fontSize: 42,
                      textColor: AppColors.primaryText,
                      fontFamily: 'omedium',
                      width: 750,
                      maxline: 2,
                    ),
                    SizedBox(height: 6.h),
                    Text(
                      '${summary.passedSubtopics}/${topic.documents.length} quiz${topic.documents.length != 1 ? 'zes' : ''} passed • $pct%',
                      maxLines: 1,
                      overflow: TextOverflow.ellipsis,
                      style: TextStyle(
                        fontSize: 35.sp,
                        color: summary.isCompleted
                            ? Colors.greenAccent
                            : AppColors.primaryText.withOpacity(0.62),
                        fontFamily: 'sregular',
                      ),
                    ),
                  ],
                ),
              ),
              Icon(
                Icons.arrow_forward_ios,
                color: summary.isCompleted
                    ? Colors.greenAccent
                    : AppColors.lightPrimary,
                size: 50.w,
              ),
            ],
          ),
          SizedBox(height: 16.h),
          GradientProgressBar(
            progress: summary.progress,
            height: 10.h,
            gradientColors: barColors,
          ),
        ],
      ),
      onTap: () {
        AdsSplashUtils.onShowAds(context, () {
          AppNavigation.NavigationPush(
            context,
            SubtopicScreen(
              collectionName: topic.collectionName,
              subtopics: topic.documents,
            ),
          );
        });
      },
    );
  }
}
