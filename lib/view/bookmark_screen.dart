import 'package:flutter/material.dart';
import 'package:fluttertoast/fluttertoast.dart';
import 'package:lottie/lottie.dart';
import 'package:provider/provider.dart';
import 'package:flutter_screenutil_plus/flutter_screenutil_plus.dart';
import '../ads/ads_init_utils.dart';
import '../ads/analytics_service.dart';
import '../l10n/app_localizations.dart';
import '../model/bookmark_data_model.dart';
import '../utils/custome_buttom.dart';
import '../view_model/bookmark_provider.dart';
import '../view_model/fetch_data_provider.dart';
import '../utils/app_colors.dart';
import '../utils/custom_text.dart';
import '../utils/custom_appbar.dart';
import '../utils/navigation.dart';
import 'content_screen.dart';

class BookmarksScreen extends StatefulWidget {
  const BookmarksScreen({super.key});

  @override
  State<BookmarksScreen> createState() => _BookmarksScreenState();
}

class _BookmarksScreenState extends State<BookmarksScreen> {

  @override
  void initState() {
    // TODO: implement initState
    FirebaseAnalyticsService.logEvent(eventName: "CS_BOOKMARK_SCREEN");
    super.initState();
  }

  @override
  Widget build(BuildContext context) {
    return Scaffold(
      backgroundColor: AppColors.backgroundColor,
      body: Stack(
        children: [
          Padding(
            padding: EdgeInsets.only(
              left: 50.w,
              right: 50.w,
              top: 0.h,
            ),
            child: Consumer<BookmarkProvider>(
              builder: (context, bookmarkProvider, child) {
                if (bookmarkProvider.isLoading) {
                  return _LoadingWidget();
                }

                if (bookmarkProvider.bookmarks.isEmpty) {
                  return _EmptyStateWidget();
                }

                // Sort bookmarks by date (newest first)
                final sortedBookmarks = bookmarkProvider.bookmarks.toList()
                  ..sort((a, b) => b.bookmarkedAt.compareTo(a.bookmarkedAt));

                return Column(
                  children: [

                    Expanded(
                      child: ListView.builder(
                        padding: EdgeInsets.only(top: 270.w),
                        itemCount: sortedBookmarks.length,
                        itemBuilder: (context, index) {
                          final bookmark = sortedBookmarks[index];
                          return BookmarkCard(bookmark: bookmark);
                        },
                      ),
                    ),
                  ],
                );
              },
            ),
          ),

          // Custom AppBar
          CustomAppbar(
            onTap: () {
    AdsSplashUtils.onShowAds(context, () {
      AppNavigation.NavigationBack(context);
    });
            },
            name: AppLocalizations.of(context)?.bookmarks ??'Bookmarks',
          ),
        ],
      ),
    );
  }
}

// Loading Widget
class _LoadingWidget extends StatelessWidget {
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
          CustomText(
            text: 'Loading Bookmarks...',
            fontSize: 45,
            textColor: AppColors.primaryText,
            fontFamily: 'sregular',
            width: 500,
            maxline: 1,
            align: TextAlign.center,
          ),
        ],
      ),
    );
  }
}

// Empty State Widget
class _EmptyStateWidget extends StatelessWidget {
  @override
  Widget build(BuildContext context) {
    return Center(
      child: Column(
        mainAxisAlignment: MainAxisAlignment.center,
        children: [
          Icon(
            Icons.bookmark_border,
            size: 100,
            color: Colors.grey[700],
          ),
          SizedBox(height: 30.h),
          CustomText(
            text: AppLocalizations.of(context)?.nobookmarkyet ?? 'No Bookmarks Yet',
            fontSize: 50,
            textColor: AppColors.primaryText,
            fontFamily: 'obold',
            width: 600,
            maxline: 2,
            align: TextAlign.center,
          ),
          SizedBox(height: 15.h),
          CustomText(
            text: AppLocalizations.of(context)?.bookmarkdocuments ??'Bookmark documents to access them quickly',
            fontSize: 38,
            textColor: AppColors.secondaryText,
            fontFamily: 'sregular',
            width: 800,
            maxline: 2,
            align: TextAlign.center,
          ),
        ],
      ),
    );
  }
}


// Bookmark Card Widget
class BookmarkCard extends StatelessWidget {
  final BookmarkDataModel bookmark;

  const BookmarkCard({super.key, required this.bookmark});

  @override
  Widget build(BuildContext context) {
    return GestureDetector(
      onTap: () async {
        // Fetch the document and navigate to ContentScreen
        final fetchProvider = Provider.of<FetchDataProvider>(
          context,
          listen: false,
        );

        // Show loading indicator
        showDialog(
          context: context,
          barrierDismissible: false,
          builder: (context) => Center(
            child: Container(
              padding: EdgeInsets.all(40.h),
              margin: EdgeInsets.symmetric(horizontal: 100.w),

              child: Column(
                mainAxisSize: MainAxisSize.min,
                children: [
                  Lottie.asset(
                    "assets/home/lodder2.json",
                    height: 200.h,
                  ),
                  SizedBox(height: 30.h),
                  CustomText(
                    text: AppLocalizations.of(context)?.loadingContent ??'Loading content...',
                    fontSize: 40,
                    textColor: AppColors.primaryText,
                    fontFamily: 'sregular',
                    width: 400,
                    maxline: 1,
                    align: TextAlign.center,
                  ),
                ],
              ),
            ),
          ),
        );

        try {
          final document = await fetchProvider.fetchDocument(
            bookmark.collectionName,
            bookmark.documentId,
          );

          Navigator.pop(context); // Close loading dialog

          if (document != null) {
            AppNavigation.NavigationPush(context, ContentScreen(
              collectionName: bookmark.collectionName,
              subtopic: document,
            ),);

          } else {
            Fluttertoast.showToast(msg: "Document not found");

          }
        } catch (e) {
          Navigator.pop(context); // Close loading dialog
          Fluttertoast.showToast(msg: "Something went wrong");
        }
      },
      child: Container(
        margin: EdgeInsets.only(bottom: 20.h),
        padding: EdgeInsets.all(25.h),
        decoration: BoxDecoration(
          gradient: LinearGradient(
            begin: Alignment.topLeft,
            end: Alignment.bottomRight,
            colors: [
              Colors.white.withOpacity(0.12),
              Colors.white.withOpacity(0.05),
            ],
          ),
          borderRadius: BorderRadius.circular(20.r),
          border: Border.all(
            width: 1,
            color: Colors.white.withOpacity(0.15),
          ),
        ),
        child: Row(
          children: [

            // Content
            Expanded(
              child: Column(
                crossAxisAlignment: CrossAxisAlignment.start,
                children: [
                  CustomText(
                    text: bookmark.title,
                    fontSize: 40,
                    textColor: AppColors.primaryText,
                    fontFamily: 'osemibold',
                    width: 700,
                    maxline: 2,
                    align: TextAlign.start,
                  ),
                  SizedBox(height: 8.h),
                  Row(
                    children: [
                      Icon(
                        Icons.folder_outlined,
                        size: 16,
                        color: AppColors.secondaryText,
                      ),
                      SizedBox(width: 8.w),
                      Expanded(
                        child: CustomText(
                          text: bookmark.collectionName,
                          fontSize: 32,
                          textColor: AppColors.secondaryText,
                          fontFamily: 'sregular',
                          width: 600,
                          maxline: 1,
                          align: TextAlign.start,
                        ),
                      ),
                    ],
                  ),

                ],
              ),
            ),

            // Remove button
            Consumer<BookmarkProvider>(
              builder: (context, bookmarkProvider, child) {
                return  CustomeButtomTrasperant(
                  height: 90.w,
                  width: 90.w,
                  padding: EdgeInsets.all(10.h),
                  child: Image.asset("assets/home/bookmark_filled.png"),
                  onTap: () {
                    bookmarkProvider.removeBookmark(
                      bookmark.collectionName,
                      bookmark.documentId,
                    );
                    Fluttertoast.showToast(msg: 'Removed from bookmarks');
                  },
                );

                //   GestureDetector(
                //   onTap: () {
                //     bookmarkProvider.removeBookmark(
                //       bookmark.collectionName,
                //       bookmark.documentId,
                //     );
                //     Fluttertoast.showToast(msg: 'Removed from bookmarks');
                //
                //   },
                //   child: Container(
                //     width: 80.w,
                //     height: 80.w,
                //     decoration: BoxDecoration(
                //       color: Colors.blue.withOpacity(0.2),
                //       shape: BoxShape.circle,
                //     ),
                //     child: Image.asset(bookmarkProvider. ? "assets/home/bookmark_filled.png" :"assets/home/bookmark.png"),
                //   ),
                // );
              },
            ),
          ],
        ),
      ),
    );
  }
}