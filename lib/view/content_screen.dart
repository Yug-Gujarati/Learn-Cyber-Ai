import 'dart:io';
import 'dart:ui';

import 'package:flutter/material.dart';
import 'package:flutter_screenutil_plus/flutter_screenutil_plus.dart';
import 'package:fluttertoast/fluttertoast.dart';
import 'package:learning_cyber_security/model/content_item.dart';
import 'package:learning_cyber_security/model/subtopic_data.dart';
import 'package:learning_cyber_security/utils/app_colors.dart';
import 'package:learning_cyber_security/utils/app_constants.dart';
import 'package:learning_cyber_security/utils/custom_appbar.dart';
import 'package:learning_cyber_security/utils/custome_buttom.dart';
import 'package:learning_cyber_security/utils/globalVariables.dart';
import 'package:learning_cyber_security/utils/navigation.dart';
import 'package:learning_cyber_security/view/premium_screen.dart';
import 'package:learning_cyber_security/view/quiz_screen.dart';
import 'package:lottie/lottie.dart';
import 'package:provider/provider.dart';
import '../ads/ads_init_utils.dart';
import '../ads/analytics_service.dart';
import '../l10n/app_localizations.dart';
import '../view_model/bookmark_provider.dart';
import '../utils/custom_text.dart';
import '../view_model/image_provider.dart';
import 'ai_chat_screen.dart';
import 'package:path/path.dart' as p;



class ContentScreen extends StatefulWidget {
  final String collectionName;
  final SubtopicData subtopic;

  const ContentScreen({
    super.key,
    required this.collectionName,
    required this.subtopic,
  });

  @override
  State<ContentScreen> createState() => _ContentScreenState();
}

class _ContentScreenState extends State<ContentScreen> {


  @override
  void initState() {
    super.initState();
    // Debug logging
    print('Opening content: ${widget.subtopic.content}');
    print('Collection name: ${widget.collectionName}');
    print('Content items: ${widget.subtopic.content.length}');
    print('Document ID: ${widget.subtopic.documentId}');
    print('Image: ${widget.subtopic.image}');

    for (int i = 0; i < widget.subtopic.content.length; i++) {
      var item = widget.subtopic.content[i];
      print(
        '  Item $i: type="${item.type}", hasPath=${item.path != null}, path="${item.path}"',
      );
    }
    FirebaseAnalyticsService.logEvent(eventName: "CS_CONTENT_SCREEN");
  }

  @override
  Widget build(BuildContext context) {
    return Consumer<BookmarkProvider>(
      builder: (context, bookmarkProvider, child) {
        bool isBookmarked = bookmarkProvider.isBookmarked(
          widget.collectionName,
          widget.subtopic.documentId,
        );
        return Scaffold(
          backgroundColor: AppColors.backgroundColor,
          body: Stack(
            children: [
              SizedBox(
                child: widget.subtopic.content.isEmpty
                    ? _buildEmptyState()
                    : _buildContentList(),
              ),

              ClipRRect(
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
                      padding: EdgeInsets.only(
                        left: 50.w,
                        right: 50.w,
                        top: 100.h,
                      ),
                      width: double.infinity,
                      child: Row(
                        mainAxisAlignment: MainAxisAlignment.center,
                        children: [
                          CustomeButtomWithImage(
                            height: 100.h,
                            width: 100.w,
                            isShowAd: false,
                            image: "assets/langauge/back.png",
                            onTap: () {
                              AdsSplashUtils.onShowAds(context, () {
                                Navigator.pop(context);
                              });
                            },
                            child: Container(),
                          ),

                          Spacer(),

                          CustomText(
                            text: widget.subtopic.documentId.isNotEmpty
                                ? widget.subtopic.documentId
                                : 'Content',
                            fontSize: 50,
                            textColor: AppColors.primaryText,
                            fontFamily: 'obold',
                            width: 650,
                            maxline: 1,
                            align: TextAlign.center,
                          ),
                          Spacer(),

                          CustomeButtomTrasperant(
                            height: 110.w,
                            width: 110.w,
                            padding: EdgeInsets.all(10.h),
                            child: Image.asset(
                              isBookmarked
                                  ? "assets/home/bookmark_filled.png"
                                  : "assets/home/bookmark.png",
                            ),
                            onTap: () async {
                              await bookmarkProvider.toggleBookmark(
                                collectionName: widget.collectionName,
                                documentId: widget.subtopic.documentId,
                                title: widget.subtopic.title.isNotEmpty
                                    ? widget.subtopic.title
                                    : widget.subtopic.documentId,
                                image: widget.subtopic.image,
                                contentCount: widget.subtopic.content.length,
                              );

                              // Show snackbar
                              Fluttertoast.showToast(
                                msg: isBookmarked
                                    ? 'Removed from bookmarks'
                                    : 'Added to bookmarks',
                              );
                            },
                          ),
                        ],
                      ),
                    ),
                  ),
                ),
              ),

              Positioned(
                bottom: 200.h,
                right: 100.w,
                child: CustomeButtom(
                  height: 300.h,
                  width: 300.w,
                  isShowAd: false,
                  color: AppColors.gradiantContainerTop,
                  onTap: () {
                    AdsSplashUtils.onShowAds(context, () {
                      AppNavigation.NavigationPush(context, AIChatScreen());
                    });
                  },
                  child: Transform.scale(
                    scale: 1.9,
                    child: Lottie.asset("assets/home/Chatbot.json"),
                  ),
                ),
              ),
            ],
          ),

          floatingActionButton: CustomeButtomWithImage(
            height: 120.h,
            width: 950.w,
            onTap: () {
              print("Starting quiz for: ${widget.subtopic.documentId}");
              if(GlobalVariables.isPremiumUser){
                AppNavigation.NavigationPush(
                  context,
                  QuizScreen(
                    subtopicTitle: widget.subtopic.documentId,
                    collectionName: widget.collectionName,
                    displayTitle: widget.subtopic.title.isNotEmpty
                        ? widget.subtopic.title
                        : widget.subtopic.documentId,
                  ),
                );
              }
              else{
                AppNavigation.NavigationPush(
                  context,
                   PremiumScreen(
                       isFromSplash: false,
                       onDone: (){
                         AppNavigation.NavigationPush(
                           context,
                           QuizScreen(
                             subtopicTitle: widget.subtopic.documentId,
                             collectionName: widget.collectionName,
                             displayTitle: widget.subtopic.title.isNotEmpty
                                 ? widget.subtopic.title
                                 : widget.subtopic.documentId,
                           ),
                         );
                       }
                   )
                );
              }
            },

            image: 'assets/intro/button.png',
            isShowAd: false,
            child: Center(
              child: CustomText(
                text: AppLocalizations.of(context)?.startquiz ??"Start Quiz",
                fontSize: 50,
                textColor: AppColors.primaryText,
                fontFamily: 'omedium',
                width: 900,
                maxline: 1,
                align: TextAlign.center,
              ),
            ),
          ),
        );
      },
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
              text: 'No Content Available',
              fontSize: 35,
              textColor: AppColors.primaryText,
              fontFamily: 'obold',
              width: 1080,
              maxline: 2,
              align: TextAlign.center,
            ),

            SizedBox(height: 10.h),
            CustomText(
              text: 'This subtopic has no content yet',
              fontSize: 35,
              textColor: AppColors.secondaryText,
              fontFamily: 'osemibold',
              width: 1080,
              maxline: 2,
              align: TextAlign.center,
            ),
          ],
        ),
      ),
    );
  }

  Widget _buildContentList() {
    return ListView.builder(
      padding: EdgeInsets.only(
        left: 30.w,
        right: 30.w,
        top: 230.h,
        bottom: 200.h,
      ),
      itemCount: widget.subtopic.content.length,
      itemBuilder: (context, index) {
        final item = widget.subtopic.content[index];
        return ContentWidget(item: item, index: index);
      },
    );
  }
}

// Content Widget - Renders different content types
class ContentWidget extends StatelessWidget {
  final ContentItem item;
  final int index;

  const ContentWidget({super.key, required this.item, required this.index});

  @override
  Widget build(BuildContext context) {
    print('🎨 Rendering item $index: ${item.type}');

    switch (item.type.toLowerCase()) {
      case 'heading':
        return _buildHeading();
      case 'subheading':
        return _buildSubheading();
      case 'paragraph':
        return _buildParagraph();
      case 'point':
        return _buildPoint();
      case 'image':
        return _buildImage(context);
      default:
        return _buildUnknownType();
    }
  }

  Widget _buildHeading() {
    return Padding(
      padding: EdgeInsets.only(top: 40.h, bottom: 20.h),
      child: Container(
        padding: EdgeInsets.only(left: 15.w, bottom: 10.h),
        decoration: BoxDecoration(
          border: Border(left: BorderSide(color: Colors.blue, width: 4)),
        ),
        child: Text(
          item.text ?? '',
          style: TextStyle(
            color: Colors.white,
            fontSize: 50.sp,
            fontWeight: FontWeight.bold,
            letterSpacing: 0.5,
          ),
        ),
      ),
    );
  }

  Widget _buildSubheading() {
    return Padding(
      padding: EdgeInsets.only(top: 30.h, bottom: 15.h),
      child: Text(
        item.text ?? '',
        style: TextStyle(
          color: Colors.blue,
          fontSize: 45.sp,
          fontWeight: FontWeight.w600,
          letterSpacing: 0.3,
        ),
      ),
    );
  }

  Widget _buildParagraph() {
    return Padding(
      padding: EdgeInsets.only(bottom: 25.h),
      child: Text(
        item.text ?? '',
        style: TextStyle(
          color: Colors.white70,
          fontSize: 38.sp,
          height: 1.6,
          letterSpacing: 0.2,
        ),
        textAlign: TextAlign.justify,
      ),
    );
  }

  Widget _buildPoint() {
    return Padding(
      padding: EdgeInsets.only(bottom: 20.h, left: 15.w),
      child: Row(
        crossAxisAlignment: CrossAxisAlignment.start,
        children: [
          Container(
            margin: EdgeInsets.only(top: 12.h, right: 20.w),
            width: 8,
            height: 8,
            decoration: BoxDecoration(
              color: Colors.blue,
              shape: BoxShape.circle,
            ),
          ),
          Expanded(
            child: Text(
              item.text ?? '',
              style: TextStyle(
                color: Colors.white70,
                fontSize: 38.sp,
                height: 1.5,
                letterSpacing: 0.2,
              ),
            ),
          ),
        ],
      ),
    );
  }

  Widget _buildImage(BuildContext context) {
    print('🖼️ Building image - item $index');
    print('  Path: "${item.path}"');

    return Padding(
      padding: EdgeInsets.symmetric(vertical: 30.h),
      child: ClipRRect(
        borderRadius: BorderRadius.circular(12),
        child: (item.path != null && item.path!.trim().isNotEmpty)
            ? _buildImageFromPath(item.path!, context)
            : _buildNoImagePlaceholder(),
      ),
    );
  }

  Widget _buildImageFromPath(String path, BuildContext context) {
    showLog("🎯 Loading image from path: $path");

    // Use Consumer instead of Provider.of to rebuild when cache updates
    return Consumer<ImageProviderService>(
      builder: (context, imageService, child) {
        final fileName = p.basename(path);
        showLog("📝 Extracted filename: $fileName");

        // Show loading state only if service is actively loading
        if (imageService.isLoading && imageService.cachedImages.isEmpty) {
          return Container(
            height: 200.h,
            alignment: Alignment.center,
            child: Lottie.asset("assets/home/lodder2.json", height: 200.h),
          );
        }

        // Try to get the image file
        final file = imageService.getImageFileByName(fileName);

        // If file not found but service is still loading, show loader
        if (file == null && imageService.isLoading) {
          return Container(
            height: 250.h,
            alignment: Alignment.center,
            child: Column(
              mainAxisAlignment: MainAxisAlignment.center,
              children: [
                Lottie.asset("assets/home/lodder2.json", height: 150.h),

              ],
            ),
          );
        }

        // If file not found and not loading, show error
        if (file == null) {
          showLog("❌ Image file not found: $fileName");
          return _buildImageError("Image not found: $fileName");
        }

        // Verify file exists on disk
        if (!file.existsSync()) {
          showLog("❌ Image file doesn't exist on disk: ${file.path}");
          return _buildImageError("Image file missing: $fileName");
        }

        // Verify file is not empty
        final fileSize = file.lengthSync();
        if (fileSize == 0) {
          showLog("❌ Image file is empty: $fileName");
          return _buildImageError("Image file corrupted: $fileName");
        }

        showLog("✅ Successfully loading image: $fileName ($fileSize bytes)");

        // Display the image with error handling
        return Image.file(
          file,
          fit: BoxFit.cover,
          errorBuilder: (context, error, stackTrace) {
            showLog("❌ Error displaying image $fileName: $error");
            return _buildImageError("Failed to display: $fileName");
          },
          frameBuilder: (context, child, frame, wasSynchronouslyLoaded) {
            if (wasSynchronouslyLoaded) return child;

            // Show loading animation while image is being decoded
            return frame != null
                ? child
                : Container(
              height: 200.h,
              alignment: Alignment.center,
              child: Lottie.asset("assets/home/lodder2.json", height: 150.h),
            );
          },
        );
      },
    );
  }

  Widget _buildImageError(String message) {
    return Container(
      height: 200.h,
      decoration: BoxDecoration(
        color: Colors.grey[800],
        borderRadius: BorderRadius.circular(12),
        border: Border.all(color: Colors.red.withOpacity(0.3), width: 2),
      ),
      child: Column(
        mainAxisAlignment: MainAxisAlignment.center,
        children: [
          Icon(Icons.broken_image, color: Colors.red[300], size: 48),
          SizedBox(height: 8),
          Padding(
            padding: const EdgeInsets.symmetric(horizontal: 16),
            child: Text(
              message,
              style: TextStyle(color: Colors.grey[400], fontSize: 12),
              textAlign: TextAlign.center,
              maxLines: 2,
              overflow: TextOverflow.ellipsis,
            ),
          ),
        ],
      ),
    );
  }

  Widget _buildNoImagePlaceholder() {
    return Container(
      height: 200,
      decoration: BoxDecoration(
        color: Colors.grey[800],
        borderRadius: BorderRadius.circular(12),
        border: Border.all(color: Colors.grey[700]!, width: 1),
      ),
      child: Center(
        child: Column(
          mainAxisAlignment: MainAxisAlignment.center,
          children: [
            Icon(Icons.image_outlined, color: Colors.grey, size: 48),
            SizedBox(height: 8),
            Text(
              'No image path provided',
              style: TextStyle(color: Colors.grey[400], fontSize: 12),
            ),
          ],
        ),
      ),
    );
  }

  Widget _buildUnknownType() {
    return Padding(
      padding: EdgeInsets.only(bottom: 15.h),
      child: Container(
        padding: EdgeInsets.all(20.h),
        decoration: BoxDecoration(
          color: Colors.orange.withOpacity(0.1),
          borderRadius: BorderRadius.circular(8),
          border: Border.all(color: Colors.orange.withOpacity(0.3)),
        ),
        child: Row(
          children: [
            Icon(Icons.warning_amber, color: Colors.orange, size: 20),
            SizedBox(width: 12),
            Expanded(
              child: Text(
                'Unknown content type: ${item.type}',
                style: TextStyle(color: Colors.orange[200], fontSize: 14),
              ),
            ),
          ],
        ),
      ),
    );
  }
}

// Helper function
Widget vSpace(double height) => SizedBox(height: height);
