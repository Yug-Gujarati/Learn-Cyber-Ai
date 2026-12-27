import 'dart:async';
import 'dart:developer';

import 'package:flutter/foundation.dart';
import 'package:flutter/material.dart';
import 'package:flutter/services.dart';
import 'package:flutter_localization/flutter_localization.dart';
import 'package:flutter_screenutil_plus/flutter_screenutil_plus.dart';
import 'package:fluttertoast/fluttertoast.dart';
import 'package:learning_cyber_security/utils/custom_text.dart';
import 'package:learning_cyber_security/utils/custome_buttom.dart';
import 'package:learning_cyber_security/view/privacy_policy.dart';
import 'package:lottie/lottie.dart';
import 'package:provider/provider.dart';
import 'package:purchases_flutter/purchases_flutter.dart';
import 'package:shared_preferences/shared_preferences.dart';
import 'package:url_launcher/url_launcher.dart';
import '../ads/AdsVariable.dart';
import '../ads/AppLifeReactor.dart';
import '../ads/analytics_service.dart';
import '../ads/appOpenAdManager.dart';
import '../utils/app_colors.dart';
import '../utils/app_constants.dart';
import '../utils/constant.dart';
import '../utils/dialog.dart';
import '../utils/globalVariables.dart';
import '../view_model/provider_screen.dart';
import 'home_screen.dart';
import '../l10n/app_localizations.dart';
import 'iAmTester.dart';

class PremiumScreen extends StatefulWidget {
  final bool isFromSplash;
  String? from;
  final Function onDone;
  PremiumScreen({
    super.key,
    required this.isFromSplash,
    required this.onDone,
    this.from,
  });

  @override
  State<PremiumScreen> createState() => _PremiumScreenState();
}

class _PremiumScreenState extends State<PremiumScreen> {
  int selected = 0;
  bool isPresed = false;
  bool isPresedButton = false;
  int SelectPremium = 1;
  double perweekprice = 0;
  int selectedContainer = 0;
  //bool trialEligible = false;

  Offerings? _offerings;
  bool week = false;
  bool onemonth = true;
  bool threeweek = false;
  Map<String, Package>? availablePackages;
  Map<String, Package>? packageEntry;
  Package? selectedPackage;
  int index = 0;
  int coinIndex = 0;

  bool _isCloseVisible = false;
  Package? weeklyPackage;
  //Package? yearlyPackage;
  Package? monthlyPackage;

  AppOpenAdManager appOpenAdManager = AppOpenAdManager();
  late AppLifecycleReactor _appLifecycleReactor;

  @override
  void initState() {
    // AppLifecycleReactor appLifecycleListener =
    //     AppLifecycleReactor(appOpenAdManager: appOpenAdManager);
    // appLifecycleListener.listenToAppStateChanges(shouldShow: false);

    _appLifecycleReactor = AppLifecycleReactor(
      appOpenAdManager: appOpenAdManager,
    );
    _appLifecycleReactor.listenToAppStateChanges(shouldShow: false);
    WidgetsBinding.instance.addPostFrameCallback((callback) {
      fetchData();
      makeCloseVisible();
      print("AppLifecycleReactor premium Should Show false");
    });
    if (widget.isFromSplash) {
      FirebaseAnalyticsService.logEvent(
        eventName: "CS_PREMIUM_SCREEN_FROM_SPLASH",
      );
    } else {
      FirebaseAnalyticsService.logEvent(
        eventName: "CS_PREMIUM_SCREEN_FROM_FEATURE",
      );
    }

    super.initState();
  }

  void makeCloseVisible() {
    Timer(Duration(seconds: AdsVariable.cs_closebutton_visible_after), () {
      setState(() {
        _isCloseVisible = true;
      });
    });
  }

  MapEntry<String, Package>? getPackageByIdentifier(String identifier) {
    if (availablePackages != null) {
      try {
        // Retrieve the MapEntry for the package by identifier
        final packageEntry = availablePackages!.entries.firstWhere(
          (entry) => entry.value.storeProduct.identifier == identifier,
        );

        return packageEntry;
      } catch (e) {
        print("Error retrieving package: $e");
        return null;
      }
    }
    // Return null if the availablePackages is null
    return null;
  }

  Future<void> fetchData() async {
    Offerings? offerings;
    try {
      offerings = await Purchases.getOfferings();

      showLog("this is offerings $offerings");
      weeklyPackage = offerings.current!.availablePackages
          .where(
            (test) =>
                test.storeProduct.identifier ==
                AdsVariable.week_plan_identifier,
          )
          .first;

      // yearlyPackage =
      //     offerings.current!.availablePackages
      //         .where(
      //           (test) =>
      //       test.storeProduct.identifier ==
      //           AdsVariable.year_plan_identifier,
      //     )
      //         .first;

      monthlyPackage = offerings.current!.availablePackages
          .where(
            (test) =>
                test.storeProduct.identifier ==
                AdsVariable.month_plan_identifier,
          )
          .first;

      if (AdsVariable.cs_selected_plan == "week") {
        selectedPackage = weeklyPackage;
        index = 0;
        coinIndex = 0;
      }
      // else if (AdsVariable.cs_selected_plan == "year") {
      //   selectedPackage = yearlyPackage;
      //   coinIndex = 2;
      //   index = 2;
      // }
      else if (AdsVariable.cs_selected_plan == "month") {
        selectedPackage = monthlyPackage;
        index = 1;
        index = 1;
      }
      // if (AdsVariable.sg_week_plan_selected) {
      //   selectedPackage = weeklyPackage;
      //   index = 0;
      // } else if() {
      //   selectedPackage = yearlyPackage;
      //   index = 1;
      // }

      showLog("this is selected package $selectedPackage");
    } on PlatformException catch (e) {
      if (kDebugMode) {
        print(e);
      }
    }
    if (!mounted) return;
    setState(() {
      _offerings = offerings;
    });
  }

  void printJson(Map<String, dynamic>? json, [int indentation = 0]) {
    json?.forEach((key, value) {
      if (value is Map<String, dynamic>) {
        printJson(value, indentation + 2);
      }
    });
  }

  static void showProgressDialog(BuildContext context) {
    showDialog(
      context: context,
      barrierDismissible: false,
      builder: (BuildContext context) {
        return Container(
          color: Colors.black.withOpacity(0.2),
          child: Center(
            child: Lottie.asset("assets/home/lodder2.json", height: 200.h),
          ),
        );
      },
    );
  }

  static void hideProgressDialog(BuildContext context) {
    Navigator.of(context).pop();
  }

  //For iOS
  void _getPremiumVersion() async {
    try {
      showProgressDialog(context);
      final purchaseResult = await Purchases.purchase(
        PurchaseParams.package(selectedPackage!),
      );
      final customerInfo = purchaseResult.customerInfo;

      appData.entitlementIsActive =
          customerInfo.entitlements.all[entitlementKey]!.isActive;
      initPlatformState();
    } on PlatformException catch (e) {
      //Navigator.pop(context);
      hideProgressDialog(context);
      final errorCode = PurchasesErrorHelper.getErrorCode(e);
      if (errorCode == PurchasesErrorCode.purchaseCancelledError) {
        Fluttertoast.showToast(
          msg: "User cancelled",
          backgroundColor: Color(0xFF1C1D25),
        );
        if (kDebugMode) {
          print('User cancelled');
        }
      } else if (errorCode == PurchasesErrorCode.purchaseNotAllowedError) {
        Fluttertoast.showToast(
          msg: "You are not allowed to purchase",
          backgroundColor: Color(0xFF1C1D25),
        );
        print("You are not allowed to purchase");

        if (kDebugMode) {
          Fluttertoast.showToast(
            msg: "User not allowed to purchase",
            backgroundColor: Color(0xFF1C1D25),
          );
          print('User not allowed to purchase');
        }
      } else if (errorCode == PurchasesErrorCode.paymentPendingError) {
        Fluttertoast.showToast(
          msg: "Payment is Pending",
          backgroundColor: Color(0xFF1C1D25),
        );
        print("Payment is Pending");

        if (kDebugMode) {
          Fluttertoast.showToast(
            msg: "Payment is pending",
            backgroundColor: Color(0xFF1C1D25),
          );
          print('Payment is pending');
        }
      }
    }
  }

  double opacity = 1;

  Future<void> initPlatformState() async {
    final customerInfo = await Purchases.getCustomerInfo();
    if (customerInfo.entitlements.all[entitlementKey] != null &&
        customerInfo.entitlements.all[entitlementKey]!.isActive == true) {
      hideProgressDialog(context);

      GlobalVariables.isPremiumUser = true;
      AdsVariable.resetAdIds();
      Provider.of<PremiumProvider>(context, listen: false).setIsPurchased(true);

      // final coinProvider = Provider.of<CoinProvider>(context, listen: false);

      // if (index == 0) {
      //   coinProvider.incrementCoins(AdsVariable.sg_week_bonus_coin);
      // } else {
      //   coinProvider.incrementCoins(AdsVariable.sg_year_bonus_coin);
      // }

      Fluttertoast.showToast(
        msg: "Your plan subscribe successfully",
        backgroundColor: Color(0xFF1C1D25),
      );
      print('Your plan subscribed successfully with bonus coins!');
      print('Your plan subscribe successfully');
      final prefs = await SharedPreferences.getInstance();
      bool isFirstLaunch = prefs.getBool('isFirstLaunch') ?? true;
      if (widget.isFromSplash == true || isFirstLaunch) {
        Navigator.pushReplacement(
          context,
          MaterialPageRoute(
            builder: (BuildContext context) {
              return HomeScreen();
            },
          ),
        );
        widget.onDone();
      } else {
        Navigator.pop(context);
        widget.onDone();
      }
    } else {
      hideProgressDialog(context);
      Fluttertoast.showToast(
        msg: "Failed To Purchase",
        backgroundColor: Color(0xFF1C1D25),
      );
      print('Failed To Purchase');
    }
  }

  final String subscriptionsUrl =
      "https://play.google.com/store/account/subscriptions";

  Future<void> _opensubscriptions() async {
    if (await canLaunch(subscriptionsUrl)) {
      await launch(subscriptionsUrl);
    } else {
      throw 'Could not launch $subscriptionsUrl';
    }
  }

  Future<bool> isFreeTrialOnPackage(Package package) async {
    if (package.storeProduct.introductoryPrice != null) {
      print("CURRENT PLAN HAS FREE TRIAL");
      print("TRIAL PACKAGE IS $package");
    } else {
      print("NO FREE TRIAL FOUND");
    }
    final StoreProduct product = package.storeProduct;

    Map<String, IntroEligibility> eligibilityMap =
        await Purchases.checkTrialOrIntroductoryPriceEligibility([
          product.identifier,
        ]);

    IntroEligibility? eligibility = eligibilityMap[product.identifier];

    print("eligible status ${eligibility?.status}");

    if (eligibility?.status ==
        IntroEligibilityStatus.introEligibilityStatusEligible) {
      print("User is eligible for a trial or introductory offer.");
      return true;
    } else if (eligibility?.status ==
        IntroEligibilityStatus.introEligibilityStatusIneligible) {
      print("User is not eligible for a trial or introductory offer.");
    } else {
      print("Unknown eligibility for a trial or introductory offer.");
    }
    return false;
  }

  Future<String> getRegularPrice(Package package) async {
    return package.storeProduct.priceString;
  }

  Future<String> getIntroductoryPriceOnPackage(Package package) async {
    if (package.storeProduct.introductoryPrice != null) {
      print("CURRENT PLAN HAS FREE TRIAL");
      print("TRIAL PACKAGE IS $package");
    } else {
      print("NO FREE TRIAL FOUND");
    }
    final StoreProduct product = package.storeProduct;

    Map<String, IntroEligibility> eligibilityMap =
        await Purchases.checkTrialOrIntroductoryPriceEligibility([
          product.identifier,
        ]);

    IntroEligibility? eligibility = eligibilityMap[product.identifier];

    print("eligible status ${eligibility?.status}");

    if (eligibility?.status ==
        IntroEligibilityStatus.introEligibilityStatusEligible) {
      print("User is eligible for a trial or introductory offer.");
      return package.storeProduct.introductoryPrice!.priceString;
    } else if (eligibility?.status ==
        IntroEligibilityStatus.introEligibilityStatusIneligible) {
      print("User is not eligible for a trial or introductory offer.");
    } else {
      print("Unknown eligibility for a trial or introductory offer.");
    }
    return '';
  }

  String calculateDiscount(Package? weekly, Package? monthly) {
    if (weekly == null || monthly == null) return "Offer";
    try {
      double weeklyPrice = weekly.storeProduct.price;
      double monthlyPrice = monthly.storeProduct.price;
      showLog("this is week price $weeklyPrice");
      showLog("this is month price $monthlyPrice");
      if (weeklyPrice <= 0 || monthlyPrice <= 0) return "Offer";

      double monthlyCostIfWeekly = weeklyPrice * 4;
      double discount =
          ((monthlyCostIfWeekly - monthlyPrice) / monthlyCostIfWeekly) * 100;


      if (discount <= 0) return "Offer";
      showLog("this is discount price $discount}");

      return "${discount.round()}% OFF";
    } catch (e) {
      return "Offer";
    }
  }

  Widget getPremiumWidget() {
    var heightof = MediaQuery.of(context).size.height;
    var widthof = MediaQuery.of(context).size.width;
    return Padding(
      padding: const EdgeInsets.only(left: 5.0, right: 5),
      child: Column(
        crossAxisAlignment: CrossAxisAlignment.center,
        children: [
          if (AdsVariable.cs_selected_plan == 'week') ...[
            buildContainer(
              weeklyPackage!,
              0,
              0,
              AppLocalizations.of(context)?.weekly ?? "Weekly",
              "Pay for 1 week",
            ),
            SizedBox(height: 50.h),
            buildContainer(
              monthlyPackage!,
              1,
              1,
              AppLocalizations.of(context)?.monthly ?? "Monthly",
              "Pay for 1 month",
            ),
          ] else ...[
            buildContainer(
              monthlyPackage!,
              1,
              1,
              AppLocalizations.of(context)?.monthly ?? "Monthly",
              "Pay for 1 month",
            ),
            SizedBox(height: 50.h),
            buildContainer(
              weeklyPackage!,
              0,
              0,
              AppLocalizations.of(context)?.weekly ?? "Weekly",
              "Pay for 1 week",
            ),
          ],
          SizedBox(height: 50.h),

          // Visibility(
          //   visible: selectedPackage != null,
          //   child: Container(
          //     height: 80.h,
          //     width: 600.w,
          //     child: FutureBuilder(
          //       future: isFreeTrialOnPackage(selectedPackage!),
          //       // Replace with your actual future
          //       builder: (context, outerSnapshot) {
          //         if (outerSnapshot.connectionState ==
          //             ConnectionState.waiting) {
          //           return Container(height: 80.h);
          //         } else if (outerSnapshot.hasError) {
          //           return Container(height: 80.h);
          //         } else if (!outerSnapshot.hasData ||
          //             outerSnapshot.data == false) {
          //           return Container(height: 80.h);
          //         }
          //
          //         return Padding(
          //           padding: EdgeInsets.symmetric(horizontal: 50.w),
          //           child: Center(
          //             child: Text(
          //               (outerSnapshot.hasData &&
          //                       (outerSnapshot.data ?? false) &&
          //                       selectedPackage!
          //                               .storeProduct
          //                               .introductoryPrice !=
          //                           null)
          //                   ? "${selectedPackage!.storeProduct.introductoryPrice!.priceString} for auto renewal. cancel anytime"
          //                   : '',
          //               style: TextStyle(
          //                 color: Colors.black,
          //                 fontFamily: 'regular',
          //                 fontSize: 24.sp,
          //               ),
          //             ),
          //           ),
          //         );
          //       },
          //     ),
          //   ),
          // ),
          CustomeButtomWithImage(
            width: 950.w,
            height: 150.h,
            isShowAd: false,
            image: "assets/premium/continue.png",
            onTap: () {
              _getPremiumVersion();
            },
            child: Center(
              child: CustomText(
                text: AppLocalizations.of(context)?.continuee ?? "Continue",
                fontSize: 60,
                textColor: AppColors.primaryText,
                fontFamily: 'obold',
                width: 600,
                maxline: 1,
                align: TextAlign.center,
              ),
            ),
          ),
        ],
      ),
    );
  }

  // FutureBuilder(
  // future: isFreeTrialOnPackage(selectedPackage!),
  // builder: (context, snapshot) {
  // return Text(
  // style: TextStyle(
  // color: Colors.white,
  // fontSize: 60.sp, // Adjust font size as needed
  // fontFamily: 'bold',
  // ),
  // (snapshot.hasData && (snapshot?.data ?? false))
  // ? "Get Free Trial"
  //     : AppLocalizations.of(context)?.continuee ?? "Continue",
  // );
  // },
  // ),

  @override
  Widget build(BuildContext context) {
    return PopScope(
      canPop: false,
      child: Scaffold(
        backgroundColor: Colors.black,
        body: SizedBox(
          height: 1920.h,
          width: 1080.w,
          child: SingleChildScrollView(
            child: Column(
              mainAxisAlignment: MainAxisAlignment.start,
              children: [
                Container(
                  height: 750.h,
                  width: 1080.w,
                  decoration: BoxDecoration(
                    image: DecorationImage(
                      image: AssetImage("assets/premium/premium.png"),
                      fit: BoxFit.fill,
                    ),
                  ),

                  child: Column(
                    crossAxisAlignment: CrossAxisAlignment.center,
                    children: [
                      SizedBox(height: 50.h),
                      Row(
                        children: [
                          Spacer(),
                          Visibility(
                            visible: _isCloseVisible,
                            child: Opacity(
                              opacity: AdsVariable.cs_closebutton_opacity,
                              child: CustomeButtomWithImage(
                                height: 100.h,
                                width: 100.w,
                                isShowAd: false,
                                image: "assets/premium/cancle.png",
                                onTap: () async {
                                  final prefs =
                                      await SharedPreferences.getInstance();
                                  prefs.setBool('isFirstLaunch', false);
                                  _appLifecycleReactor = AppLifecycleReactor(
                                    appOpenAdManager: appOpenAdManager,
                                  );
                                  _appLifecycleReactor.listenToAppStateChanges(
                                    shouldShow: true,
                                  );
                                  if (widget.isFromSplash) {
                                    Navigator.pushReplacement(
                                      context,
                                      MaterialPageRoute(
                                        builder: (context) => HomeScreen(),
                                      ),
                                    );
                                  } else {
                                    Navigator.pop(context);
                                  }
                                },
                                child: Container(),
                              ),
                            ),
                          ),
                          SizedBox(width: 70.w),
                        ],
                      ),
                      Spacer(),
                      Container(
                        width: 1080.w,
                        height: 150.h,
                        decoration: BoxDecoration(
                          gradient: LinearGradient(
                            begin: Alignment.topCenter,
                            end: Alignment.bottomCenter,
                            colors: [
                              AppColors.gradiantContainerTop,
                              AppColors.gradiantContainerbottom,
                            ],
                          ),
                        ),
                      ),
                    ],
                  ),
                ),

                CustomText(
                  text:
                      AppLocalizations.of(context)?.upgradeToPremium ??
                      "Upgrade to premium",
                  fontSize: 60,
                  fontFamily: 'obold',
                  textColor: Colors.white,
                  width: 800,
                  align: TextAlign.center,
                  maxline: 1,
                ),
                SizedBox(height: 20.h),
                CustomText(
                  text:
                      AppLocalizations.of(context)?.unlockquizzesand ??
                      "Unlock quizzes and your AI mentor — completely ad-free",
                  fontSize: 40,
                  fontFamily: 'sregular',
                  textColor: Colors.grey,
                  width: 800,
                  align: TextAlign.center,
                  maxline: 2,
                ),
                SizedBox(height: 40.h),

                // Padding(
                //   padding: const EdgeInsets.only(left: 5.0, right: 5),
                //   child: Row(
                //     mainAxisAlignment: MainAxisAlignment.spaceEvenly,
                //     children: [
                //       buildContainer(
                //         const MapEntry("key", null),
                //         1,
                //         1,
                //         AppLocalizations.of(context)?.monthly ?? "Monthly",
                //         "Pay for 1 month",
                //       ),
                //       buildContainer(
                //         const MapEntry("key", null),
                //         0,
                //         0,
                //         AppLocalizations.of(context)?.weekly ?? "Weekly",
                //         "Pay for 1 week",
                //       ),
                //       buildContainer(
                //         const MapEntry("key", null),
                //         2,
                //         2,
                //         AppLocalizations.of(context)?.monthly ??
                //             "Monthly"
                //                 "yearly",
                //         "Pay for 1 year",
                //       ),
                //     ],
                //   ),
                // ),
                Container(
                  alignment: Alignment.center,

                  child: Stack(
                    children: [
                      selectedPackage != null
                          ? getPremiumWidget()
                          : Lottie.asset(
                              "assets/home/lodder2.json",
                              height: 300.h,
                            ),

                      Positioned(
                        top: 195.h,
                        right: 100.w,
                        child: Container(
                          height: 50.h,
                          width: 280.w,
                          decoration: BoxDecoration(
                            image: DecorationImage(
                              image: AssetImage("assets/premium/continue.png"),
                              fit: BoxFit.fill,
                            ),
                            borderRadius: BorderRadius.circular(60.r),
                          ),
                          child: Center(
                            child: CustomText(
                              text: calculateDiscount(
                                weeklyPackage,
                                monthlyPackage,
                              ),
                              fontSize: 35,
                              textColor: AppColors.primaryText,
                              fontFamily: 'obold',
                              width: 200,
                              maxline: 1,
                              align: TextAlign.center,
                            ),
                          ),
                        ),
                      ),
                    ],
                  ),
                ),
                SizedBox(height: 40.h),

                Visibility(
                  visible: !(widget.from == "home" || widget.isFromSplash),
                  child: TextButton(
                    onPressed: () {
                      print("this is testter method");
                      Navigator.pushReplacement(
                        context,
                        MaterialPageRoute(
                          builder: (context) => Iamtestr(
                            onDone: () async {
                              await widget.onDone();
                            },
                          ),
                        ),
                      );
                    },
                    child: CustomText(
                      text: "I Am Tester",
                      fontSize: 50,
                      fontFamily: 'obold',
                      textColor: Colors.white,
                      width: 700,
                      maxline: 1,
                      align: TextAlign.center,
                    ),
                  ),
                ),

                Row(
                  mainAxisAlignment: MainAxisAlignment.spaceEvenly,
                  children: [
                    Container(
                      width: 280.w,
                      alignment: Alignment.center,
                      child: GestureDetector(
                        onTap: () {
                          Navigator.push(
                            context,
                            MaterialPageRoute(
                              builder: (context) =>
                                  PrivacyPolicyPage('privacy'),
                            ),
                          );
                        },
                        child: CustomText(
                          text:
                              AppLocalizations.of(context)?.privacypolicy ??
                              "Privacy Policy",
                          fontSize: 35,
                          textColor: AppColors.primaryText,
                          fontFamily: 'sregular',
                          width: 650,
                          maxline: 1,
                        ),
                      ),
                    ),
                    Container(height: 60.h, width: 5.w, color: Colors.white),
                    Container(
                      width: 340.w,
                      alignment: Alignment.center,
                      child: GestureDetector(
                        onTap: () {
                          _opensubscriptions();
                        },
                        child: CustomText(
                          text:
                              AppLocalizations.of(context)?.subscription ??
                              "Subscription",
                          fontSize: 35,
                          textColor: AppColors.primaryText,
                          fontFamily: 'sregular',
                          width: 650,
                          maxline: 1,
                        ),
                      ),
                    ),
                  ],
                ),
                SizedBox(height: 50.h),
              ],
            ),
          ),
        ),
      ),
    );
  }

  Widget buildContainer(
    Package packageEntry,
    int setIndex,
    int myIndex,
    String title,
    String Description,
  ) {
    int currentIndex = 0;
    List<MapEntry<String, Package>> entries =
        availablePackages?.entries.toList() ?? [];

    final priceUnit = packageEntry.storeProduct.priceString[0];
    final perWeekPrice = myIndex == 1
        ? ((packageEntry.storeProduct.price ?? 0) / 52).toStringAsFixed(2)
        : packageEntry.storeProduct.price.toStringAsFixed(2);
    print("PER WEEK $perWeekPrice");

    String introductoryPrice = "0";

    introductoryPrice =
        packageEntry.storeProduct.introductoryPrice?.priceString ?? "0";
    showLog("INTRO PRICE IS $introductoryPrice");

    return GestureDetector(
      onTap: () {
        setState(() {
          index = setIndex;
          coinIndex = index;
          selectedPackage = packageEntry;
        });
      },
      child: Opacity(
        opacity: index == myIndex ? 1 : 1,
        child: Container(
          width: 1000.w,
          height: 170.h,
          decoration: BoxDecoration(
            image: DecorationImage(
              image: AssetImage(
                index == myIndex
                    ? "assets/premium/selected.png"
                    : "assets/premium/unselected.png",
              ),
              fit: BoxFit.fill,
            ),
          ),
          child: Padding(
            padding: EdgeInsets.only(left: 10.h, right: 10.h),
            child: Row(
              mainAxisAlignment: MainAxisAlignment.start,
              crossAxisAlignment: CrossAxisAlignment.center,
              children: [
                SizedBox(width: 100.w),

                CustomText(
                  text: title,
                  fontSize: 50,
                  fontFamily: "obold",
                  textColor: Colors.white,
                  width: 350,
                  align: TextAlign.start,
                  maxline: 1,
                ),
                Spacer(),

                Container(
                  width: 270.w,
                  height: 100.h,
                  alignment: Alignment.center,
                  child: FittedBox(
                    fit: BoxFit.fill,
                    child: Text(
                      packageEntry.storeProduct.priceString ?? "\$ 00",
                      style: TextStyle(
                        color: Colors.white,
                        fontSize: 50.sp,
                        fontFamily: "obold",
                      ),
                    ),
                  ),
                ),

                // Text(
                //   Description,
                //   style: TextStyle(
                //     fontSize: 30.sp,
                //     fontFamily: "medium",
                //     color: Colors.white,
                //   ),
                // ),
                SizedBox(width: 20.w),
              ],
            ),
          ),
        ),
      ),
    );
  }

  // Widget buildContainerYealy(Package packageEntry, int setIndex, int myIndex) {
  //   if (packageEntry == null) {
  //     return Container();
  //   }
  //   final priceUnit = packageEntry.storeProduct.priceString[0];
  //   print('UNIT $priceUnit');
  //
  //   final perWeekPrice = (packageEntry.storeProduct.price / 52).toStringAsFixed(
  //     2,
  //   );
  //   print("PER WEEK $perWeekPrice");
  //
  //   return GestureDetector(
  //     onTap: () {
  //       setState(() {
  //         index = setIndex;
  //         selectedPackage = packageEntry;
  //       });
  //     },
  //     child: Opacity(
  //       opacity: index == myIndex ? 1 : 1,
  //       child: Container(
  //         width: 250.w,
  //         height: 200.h,
  //         decoration: BoxDecoration(
  //           image: DecorationImage(
  //             image: AssetImage(
  //               index == myIndex
  //                   ? "assets/Premium/pressed_bg.png"
  //                   : "assets/Premium/unpressed_bg.png",
  //             ),
  //             fit: BoxFit.fill,
  //           ),
  //         ),
  //         child: Padding(
  //           padding: EdgeInsets.only(left: 50.h, right: 8.0),
  //           child: Stack(
  //             children: [
  //               Column(
  //                 mainAxisAlignment: MainAxisAlignment.start,
  //                 crossAxisAlignment: CrossAxisAlignment.center,
  //                 children: [
  //                   SizedBox(width: 20.w),
  //                   Column(
  //                     mainAxisAlignment: MainAxisAlignment.center,
  //                     crossAxisAlignment: CrossAxisAlignment.start,
  //                     children: [
  //                       Text(
  //                         AppLocalizations.of(context)?.yearly ?? "Yearly",
  //                         style: TextStyle(
  //                           fontSize: 45.sp,
  //                           fontFamily: "bold",
  //                           color: Colors.white,
  //                         ),
  //                       ),
  //                       FutureBuilder(
  //                         future: isFreeTrialOnPackage(packageEntry),
  //                         builder: (context, data) {
  //                           if (data.hasData) {
  //                             if (data.data ?? false) {
  //                               return Text(
  //                                 textAlign: TextAlign.left,
  //                                 "${packageEntry.storeProduct.introductoryPrice!.periodNumberOfUnits}",
  //                                 style: TextStyle(
  //                                   fontFamily: 'regular',
  //                                   color: Colors.white,
  //                                   fontSize: 32.sp,
  //                                 ),
  //                               );
  //                             } else {
  //                               return Row(
  //                                 children: [
  //                                   Text(
  //                                     textAlign: TextAlign.left,
  //                                     "${packageEntry.storeProduct.priceString}",
  //                                     style: TextStyle(
  //                                       fontFamily: 'regular',
  //                                       color: Colors.white,
  //                                       fontSize: 32.sp,
  //                                     ),
  //                                   ),
  //                                   Text(
  //                                     textAlign: TextAlign.left,
  //                                     " ${"per year"}",
  //                                     style: TextStyle(
  //                                       fontFamily: 'regular',
  //                                       color: Colors.white,
  //                                       fontSize: 32.sp,
  //                                     ),
  //                                   ),
  //                                   SizedBox(width: 20.w),
  //                                   // Container(
  //                                   //   decoration: BoxDecoration(
  //                                   //       color: Color(0xFFFE761c),
  //                                   //       borderRadius: BorderRadius.circular(15.r)
  //                                   //   ),
  //                                   //   child: Padding(
  //                                   //     padding: EdgeInsets.only(left: 20.w, right: 20.w, top: 10.h, bottom: 10.h),
  //                                   //     child: Text(
  //                                   //       AdsVariable.discount_percentage,
  //                                   //       maxLines: 1,
  //                                   //       overflow: TextOverflow.ellipsis,
  //                                   //       style: TextStyle(
  //                                   //           fontFamily: 'bold',
  //                                   //           color: Colors.white,
  //                                   //           fontSize: 35.sp),
  //                                   //     ),
  //                                   //   ),
  //                                   // )
  //                                 ],
  //                               );
  //                             }
  //                           } else {
  //                             return Row(
  //                               children: [
  //                                 Text(
  //                                   textAlign: TextAlign.left,
  //                                   "${packageEntry.storeProduct.priceString}",
  //                                   style: TextStyle(
  //                                     fontFamily: 'regular',
  //                                     fontWeight: FontWeight.w400,
  //                                     color: Colors.white,
  //                                     fontSize: 32.sp,
  //                                   ),
  //                                 ),
  //                                 Text(
  //                                   textAlign: TextAlign.left,
  //                                   "per year",
  //                                   style: TextStyle(
  //                                     fontFamily: 'regular',
  //                                     color: Colors.white,
  //                                     fontSize: 32.sp,
  //                                   ),
  //                                 ),
  //                                 SizedBox(width: 20.w),
  //                                 // Container(
  //                                 //   decoration: BoxDecoration(
  //                                 //       color: Color(0xFFFE761c),
  //                                 //       borderRadius: BorderRadius.circular(15.r)
  //                                 //   ),
  //                                 //   child: Padding(
  //                                 //     padding: EdgeInsets.only(left: 20.w, right: 20.w, top: 10.h, bottom: 10.h),
  //                                 //     child: Text(
  //                                 //       AdsVariable.discount_percentage,
  //                                 //       maxLines: 1,
  //                                 //       overflow: TextOverflow.ellipsis,
  //                                 //       style: TextStyle(
  //                                 //           fontFamily: 'bold',
  //                                 //           color: Colors.white,
  //                                 //           fontSize: 35.sp),
  //                                 //     ),
  //                                 //   ),
  //                                 // )
  //                               ],
  //                             );
  //                           }
  //                         },
  //                       ),
  //                     ],
  //                   ),
  //                   Spacer(),
  //                 ],
  //               ),
  //               Center(
  //                 child: Row(
  //                   mainAxisAlignment: MainAxisAlignment.end,
  //                   crossAxisAlignment: CrossAxisAlignment.center,
  //                   children: [
  //                     Container(
  //                       width: 270.w,
  //                       height: 100.h,
  //                       alignment: Alignment.centerRight,
  //                       child: FittedBox(
  //                         fit: BoxFit.fill,
  //                         child:
  //                             !AdsVariable.sg_show_weekprice_inyear
  //                                 ? Text(
  //                                   packageEntry.storeProduct.priceString,
  //                                   style: TextStyle(
  //                                     fontFamily: 'bold',
  //                                     color: Colors.white,
  //                                     fontSize: 60.sp,
  //                                   ),
  //                                 )
  //                                 : Row(
  //                                   crossAxisAlignment: CrossAxisAlignment.end,
  //                                   children: [
  //                                     Text(
  //                                       "$priceUnit $perWeekPrice",
  //                                       style: TextStyle(
  //                                         fontFamily: 'bold',
  //                                         color: Colors.white,
  //                                         fontSize: 60.sp,
  //                                       ),
  //                                     ),
  //                                   ],
  //                                 ),
  //                       ),
  //                     ),
  //
  //                     Text(
  //                       AdsVariable.sg_show_weekprice_inyear
  //                           ? AppLocalizations.of(context)?.weekly ?? "Week"
  //                           : AppLocalizations.of(context)?.yearly ?? "Yearr",
  //                       textAlign: TextAlign.center,
  //                       style: TextStyle(
  //                         fontSize: 40.sp,
  //                         fontFamily: "medium",
  //                         color: Colors.white,
  //                       ),
  //                     ),
  //
  //                     SizedBox(width: 20.w),
  //                   ],
  //                 ),
  //               ),
  //             ],
  //           ),
  //         ),
  //       ),
  //     ),
  //   );
  // }
}

class PrivacyTexts extends StatelessWidget {
  String label;
  Function onTap;
  double? width;

  PrivacyTexts(this.label, this.onTap, {super.key, this.width});

  @override
  Widget build(BuildContext context) {
    return SizedBox(
      width: width ?? 300.w,
      height: 100.h,
      child: GestureDetector(
        onTap: () {
          onTap();
        },
        child: Center(
          child: Text(
            label,
            maxLines: 2,
            overflow: TextOverflow.visible,
            style: TextStyle(color: Colors.white, fontWeight: FontWeight.bold),
          ),
        ),
      ),
    );
  }
}
