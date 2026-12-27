import 'dart:async';

import 'package:connectivity_plus/connectivity_plus.dart';
import 'package:flutter/material.dart';
import 'package:flutter_screenutil_plus/flutter_screenutil_plus.dart';
import 'package:learning_cyber_security/model/subtopic_data.dart';
import 'package:learning_cyber_security/utils/app_colors.dart';
import 'package:learning_cyber_security/utils/custom_appbar.dart';
import 'package:learning_cyber_security/utils/custom_text.dart';
import 'package:learning_cyber_security/utils/globalVariables.dart';
import 'package:learning_cyber_security/utils/navigation.dart';
import 'package:learning_cyber_security/utils/progress_widgets.dart';
import 'package:learning_cyber_security/view/content_screen.dart';
import 'package:provider/provider.dart';

import '../ads/ads_init_utils.dart';
import '../ads/analytics_service.dart';
import '../l10n/app_localizations.dart';
import '../utils/custome_buttom.dart';
import '../view_model/progress_provider.dart';

class SubtopicScreen extends StatefulWidget {
  final String collectionName;
  final List<SubtopicData> subtopics;

  const SubtopicScreen({
    super.key,
    required this.collectionName,
    required this.subtopics,
  });

  @override
  State<SubtopicScreen> createState() => _SubtopicScreenState();
}

class _SubtopicScreenState extends State<SubtopicScreen> {
  bool _isConnected = true;
  StreamSubscription? _connectivitySubscription;

  @override
  void initState() {
    super.initState();
    print('📚 Opened topic: ${widget.collectionName}');
    print('📋 Total subtopics: ${widget.subtopics.length}');

    // Log all subtopics
    for (int i = 0; i < widget.subtopics.length; i++) {
      print(
        '  Subtopic ${i + 1}: ${widget.subtopics[i].title} (${widget.subtopics[i].content.length} items)',
      );
    }
    FirebaseAnalyticsService.logEvent(eventName: "CS_SUB_TOPIC_SCREEN");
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
      backgroundColor: AppColors.backgroundColor,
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
                : widget.subtopics.isEmpty
                    ? _buildEmptyState()
                    : _buildSubtopicList(),
          ),

          CustomAppbar(
            onTap: () {
              AdsSplashUtils.onShowAds(context, () {
                AppNavigation.NavigationBack(context);
              });
            },
            name:
                AppLocalizations.of(context)?.explore ?? "Explore all content",
          ),
        ],
      ),
    );
  }

  Widget _buildEmptyState() {
    return Center(
      child: Padding(
        padding: EdgeInsets.all(40.h),
        child: Column(
          mainAxisAlignment: MainAxisAlignment.center,
          children: [
            Icon(Icons.article_outlined, color: Colors.grey, size: 80),
            SizedBox(height: 20.h),
            CustomText(
              text: 'No Subtopics Found',
              fontSize: 40,
              textColor: AppColors.primaryText,
              fontFamily: 'oregular',
              width: 500,
              maxline: 1,
            ),

            SizedBox(height: 10.h),
            CustomText(
              text:  'This topic has no subtopics yet',
              fontSize: 40,
              textColor: AppColors.primaryText,
              fontFamily: 'oregular',
              width: 500,
              maxline: 1,
            ),
          ],
        ),
      ),
    );
  }

  Widget _buildSubtopicList() {
    return ListView.builder(
      padding: EdgeInsets.zero,
      itemCount: widget.subtopics.length,
      itemBuilder: (context, index) {
        final subtopic = widget.subtopics[index];
        return SubtopicCard(
          subtopic: subtopic,
          collectionName: widget.collectionName,
          index: index,
        );
      },
    );
  }
}

// Subtopic Card Widget
class SubtopicCard extends StatelessWidget {
  final SubtopicData subtopic;
  final String collectionName;
  final int index;

  const SubtopicCard({
    super.key,
    required this.subtopic,
    required this.collectionName,
    required this.index,
  });

  @override
  Widget build(BuildContext context) {
    final record = context
        .watch<ProgressProvider>()
        .getSubtopicRecord(collectionName, subtopic.documentId);
    final isPassed = record?.passed ?? false;

    return CustomeButtomTrasperant(
      height: record != null ? 190.h : 155.h,
      width: 1080.w,
      padding: EdgeInsets.symmetric(horizontal: 25.w, vertical: 20.h),
      margin: EdgeInsets.only(bottom: 20.h),
      child: Row(
        crossAxisAlignment: CrossAxisAlignment.center,
        children: [
          if (record != null) ...[
            Icon(
              isPassed
                  ? Icons.check_circle_rounded
                  : Icons.replay_circle_filled_rounded,
              color: isPassed ? Colors.greenAccent : Colors.orangeAccent,
              size: 56.sp,
            ),
            SizedBox(width: 20.w),
          ],
          Expanded(
            child: Column(
              mainAxisAlignment: MainAxisAlignment.center,
              crossAxisAlignment: CrossAxisAlignment.start,
              children: [
                Text(
                  subtopic.title.isNotEmpty
                      ? subtopic.title
                      : subtopic.documentId,
                  maxLines: 2,
                  overflow: TextOverflow.ellipsis,
                  style: TextStyle(
                    fontSize: 42.sp,
                    color: AppColors.primaryText,
                    fontFamily: 'omedium',
                  ),
                ),
                if (record != null) ...[
                  SizedBox(height: 10.h),
                  StatusBadge(
                    label: isPassed
                        ? 'PASSED • ${record.bestPercentage.round()}%'
                        : 'BEST ${record.bestPercentage.round()}%',
                    color: isPassed ? Colors.greenAccent : Colors.orangeAccent,
                  ),
                ],
              ],
            ),
          ),

          // Arrow icon
          Container(
            padding: EdgeInsets.all(8.w),
            child: Icon(
              Icons.arrow_forward_ios,
              color: isPassed ? Colors.greenAccent : AppColors.lightPrimary,
              size: 50.w,
            ),
          ),
        ],
      ),
      onTap: () {
        print('📖 Tapped on subtopic: ${subtopic.title}');
        print('📝 Content items: ${subtopic.content.length}');

        // Navigate to ContentScreen
        AdsSplashUtils.onShowAds(context, () {
          AppNavigation.NavigationPush(
            context,
            ContentScreen(collectionName: collectionName, subtopic: subtopic),
          );
        });
      },
    );
  }
}
