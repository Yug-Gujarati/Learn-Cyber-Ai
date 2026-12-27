import 'dart:io';

import 'package:flutter/material.dart';
import 'package:flutter_screenutil_plus/flutter_screenutil_plus.dart';
import 'package:lottie/lottie.dart';

import 'globalVariables.dart';

class DialogService {
  static void showLoading(BuildContext context) {
    if (Platform.isIOS) {
      showDialog(
        context: context,
        barrierDismissible: false,
        builder: (BuildContext context) {
          return SizedBox(
            height: 220.h,
            width: 250.w,
            child: Center(
                child: Image.asset("assets/splash/gif.gif", height: 150.h)),
          );
        },
      );
    } else {
      showDialog(
        context: context,
        builder: (BuildContext context) {
          return AlertDialog(
            shape: RoundedRectangleBorder(
              borderRadius: BorderRadius.circular(25),
            ),
            title: Center(
                child: Image.asset("assets/splash/gif.gif", height: 150.h)),
          );
        },
      );
    }
  }

  static void restorePurchasesDialog(BuildContext context) {
    if (Platform.isIOS) {
      showDialog(
        context: context,
        builder: (context) {
          return Dialog(
            shape: RoundedRectangleBorder(
              borderRadius: BorderRadius.circular(10), // Rounded corners
            ),
            backgroundColor: Color(0XFF000000), // Custom background color
            child: Padding(
              padding: const EdgeInsets.all(16.0), // Padding inside the dialog
              child: SizedBox(
                height: 300.h,
                child: Column(
                  mainAxisAlignment: MainAxisAlignment.center,
                  children: [
                    Text(
                      "No Purchases Found",
                      style: TextStyle(
                        color: Colors.white,
                        fontSize: 45.sp, // Title font size
                        fontWeight: FontWeight.bold,
                      ),
                      textAlign: TextAlign.center,
                    ),
                    SizedBox(height: 10), // Space between title and content
                    Text(
                      "You've no active subscriptions. Kindly purchase any of the given subscriptions.",
                      maxLines: 3,
                      overflow: TextOverflow.ellipsis,
                      style: TextStyle(
                        color: Colors.white,
                        fontSize: 43.sp, // Content font size
                      ),
                      textAlign: TextAlign.center,
                    ),
                    SizedBox(height: 20.h), // Space before the button
                    Align(
                      alignment: Alignment.center,
                      child: TextButton(
                        onPressed: () {
                          Navigator.of(context).pop();
                          Navigator.of(context).pop();
                        },
                        style: TextButton.styleFrom(
                          backgroundColor: Color(0XFF000000),
                          shape: RoundedRectangleBorder(
                            borderRadius: BorderRadius.circular(8),
                          ),
                        ),
                        child: Text(
                          "Ok",
                          style: TextStyle(
                            color: Colors.white, // Button text color
                            fontSize: 50.sp,
                          ),
                        ),
                      ),
                    ),
                  ],
                ),
              ),
            ),
          );
        },
      );
    } else {
      showDialog(
        context: context,
        builder: (BuildContext context) {
          return AlertDialog(
            shape: RoundedRectangleBorder(
              borderRadius: BorderRadius.circular(25),
            ),
            title: Center(
                child: Image.asset("assets/splash/gif.gif", height: 150.h)),
          );
        },
      );
    }
  }

  static void successRestoreDialog(BuildContext context) {
    if (Platform.isIOS) {
      showDialog(
        context: context,
        builder: (context) {
          return Dialog(
            shape: RoundedRectangleBorder(
              borderRadius: BorderRadius.circular(10),
            ),
            backgroundColor: Color(0XFF000000),
            child: Padding(
              padding: const EdgeInsets.all(16.0),
              child: SizedBox(
                height: 280.h,
                child: Column(
                  mainAxisAlignment: MainAxisAlignment.center,
                  children: [
                    Text(
                      "Restore Successful",
                      style: TextStyle(
                        color: Colors.white,
                        fontSize: 45.sp, // Title font size
                        fontWeight: FontWeight.bold,
                      ),
                      textAlign: TextAlign.center,
                    ),
                    SizedBox(height: 10), // Space between title and content
                    Text(
                      "Your plan subscribe successfully",
                      maxLines: 3,
                      overflow: TextOverflow.ellipsis,
                      style: TextStyle(
                        color: Colors.white,
                        fontSize: 43.sp, // Content font size
                      ),
                      textAlign: TextAlign.center,
                    ),
                    SizedBox(height: 30.h), // Space before the button
                    Align(
                      alignment: Alignment.center,
                      child: TextButton(
                        onPressed: () {
                          GlobalVariables.isPremiumUser = true;
                          Navigator.of(context).pop();
                          Navigator.of(context).pop();
                          Navigator.of(context).pop();
                        },
                        style: TextButton.styleFrom(
                          backgroundColor: Color(0XFF000000),
                          shape: RoundedRectangleBorder(
                            borderRadius: BorderRadius.circular(8),
                          ),
                        ),
                        child: Text(
                          "Ok",
                          style: TextStyle(
                            color: Colors.white, // Button text color
                            fontSize: 50.sp,
                          ),
                        ),
                      ),
                    ),
                  ],
                ),
              ),
            ),
          );
        },
      );
    } else {
      showDialog(
        context: context,
        builder: (BuildContext context) {
          return AlertDialog(
            shape: RoundedRectangleBorder(
              borderRadius: BorderRadius.circular(25),
            ),
            title: Center(
                child: Image.asset("assets/splash/gif.gif", height: 150.h)),
          );
        },
      );
    }
  }
}
