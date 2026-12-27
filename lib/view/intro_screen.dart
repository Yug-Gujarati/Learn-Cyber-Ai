import 'package:flutter/material.dart';
import 'package:flutter_localization/flutter_localization.dart';
import 'package:flutter_screenutil_plus/flutter_screenutil_plus.dart';
import 'package:google_mobile_ads/google_mobile_ads.dart';
import 'package:learning_cyber_security/utils/custom_text.dart';
import 'package:learning_cyber_security/utils/custome_buttom.dart';
import 'package:learning_cyber_security/utils/navigation.dart';
import 'package:learning_cyber_security/view/premium_screen.dart';
import 'package:lottie/lottie.dart';
import 'package:provider/provider.dart';


import '../ads/AdsVariable.dart';
import '../ads/ads_loading_util.dart';
import '../ads/analytics_service.dart';
import '../l10n/app_localizations.dart';
import '../utils/app_colors.dart';
import '../utils/custom_appbar.dart';
import '../view_model/coin_managment.dart';


class IntroScreen extends StatefulWidget {
  const IntroScreen({super.key});

  @override
  State<IntroScreen> createState() => _IntroScreenState();
}

class _IntroScreenState extends State<IntroScreen> {
  final PageController _pageController = PageController();
  int _currentPage = 0;
  final bool _isPressed = false;

  //String adId = AdsVariable.wu_intro_bannerAd;
  final bool _isNativeAdLoaded = false;
  //bool _isSecondNativeAdLoaded = false;
  bool failedToLoad = false;
  bool failedToLoad2 = false;

  @override
  void initState() {
    super.initState();

    WidgetsBinding.instance.addPostFrameCallback((_) async{

      print("this is native ad $_isNativeAdLoaded");
      _checkFirstLaunch();
    });

    FirebaseAnalyticsService.logEvent(eventName: "SG_INTRO_SCREEN");
  }

  Future<void> _checkFirstLaunch() async {
    // Award coins to the user for the first launch
    await context.read<CoinProvider>().createNewStore();

    if (!mounted) return;

    String deviceId = await context.read<CoinProvider>().getRandomId();

    int? updatedCoins = await context.read<CoinProvider>().getCoins(deviceId);

    if (updatedCoins != null) {
      print("User awarded $updatedCoins credits for first launch.");
    } else {
      print("Failed to fetch the updated coins for the user.");
    }
  }

  @override
  Widget build(BuildContext context) {
    return PopScope(
      canPop: false,
      child: Scaffold(
        backgroundColor: Colors.black,
        body: Stack(
          children: [
            PageView(
              controller: _pageController,
              onPageChanged: (int page) {
                setState(() {
                  _currentPage = page;
                });
              },
              children: [
                Intro(
                  title:AppLocalizations.of(context)?.mastercybersecuritywithai ?? "Master Cybersecurity with AI Intelligence",
                  description: AppLocalizations.of(context)?.stepintoasmarterwayoflearning ??"Step into a smarter way of learning. AI Cyber Learn adapts to your skill level, helping you explore digital defense through interactive lessons, real attacks, and smart AI insights.",
                  image: "assets/intro/intro_1.png",
                  button: "assets/intro/button.png",
                  indicator: 'assets/intro/intro1.png',
                  pageController: _pageController,
                  currentPage: _currentPage,
                  isNativeloaded: _isNativeAdLoaded,
                ),
                Intro(
                  title:AppLocalizations.of(context)?.dailyintelligencere ??"Daily Intelligence, Real-Time Awareness",
                  description: AppLocalizations.of(context)?.dayDailyUpdatesOn ??"Get daily updates on new vulnerabilities, hacks, and trends — so you stay one step ahead in a fast-evolving digital world.",

                 image: "assets/intro/intro_3.png",
                  button: "assets/intro/button.png",
                  indicator: 'assets/intro/intro2.png',

                  pageController: _pageController,
                  currentPage: _currentPage,
                  isNativeloaded: _isNativeAdLoaded,
                ),
                // if (AdsLoadUtil.isNativeIntroAdLoaded.value)
                //   NativeIntroAdsWidget(showNativeAd: AdsVariable.introFullAd!),
                Intro(
                  title: AppLocalizations.of(context)?.simulateDetectDefend ??"Simulate. Detect. Defend.",
                  description:AppLocalizations.of(context)?.startyoujourney ??"Start your journey into cybersecurity — guided by AI, fueled by curiosity, and built for the future of digital protection.",
                  image: "assets/intro/intro_4.png",
                  button: "assets/intro/button.png",
                  indicator: 'assets/intro/intro3.png',
                  pageController: _pageController,
                  currentPage: _currentPage,
                  isNativeloaded: _isNativeAdLoaded,
                ),
                // if(_isSecondNativeAdLoaded) AdScreen2(),
                //PremiumScreen(isFromSplash: true, onDone: () {})
              ],
            ),
          ],
        ),
      ),
    );
  }
}

class Intro extends StatelessWidget {
  final String title;
  final String description;
  final String image;
  final String button;
  final String indicator;
  final PageController pageController;
  final int currentPage;
  final bool isNativeloaded;

  const Intro({
    super.key,
    required this.title,
    required this.description,
    required this.image,
    required this.button,
    required this.indicator,
    required this.pageController,
    required this.currentPage,
    required this.isNativeloaded,
  });

  @override
  Widget build(BuildContext context) {
    return Container(
      height: 1920.h,
      width: 1080.w,
      decoration: BoxDecoration(color: Colors.black),
      child: Column(
        children: [
          Container(
            width: 1080.w,
            height: 900.h,
            decoration: BoxDecoration(
              image: DecorationImage(image: AssetImage(image), fit: BoxFit.fill)
            ),
            child: Column(
              mainAxisAlignment: MainAxisAlignment.end,
              children: [
                Container(
                  height: 200.h,
                  width: 1080.w,
                  decoration: BoxDecoration(
                    gradient: LinearGradient(
                      begin: Alignment.topCenter,
                        end: Alignment.bottomCenter,
                        colors: [
                      AppColors.gradiantContainerTop,
                      AppColors.gradiantContainerbottom,

                    ])
                  ),
                ),
              ],
            ),
          ),
          SingleChildScrollView(
            scrollDirection: Axis.vertical,
            child: Column(
              children: [
                Container(
                  height: 550.h,
                  width: 1080.w,
                  padding: EdgeInsets.only(left: 30.w, right: 30.w),
                  child: Column(
                    mainAxisAlignment: MainAxisAlignment.start,
                    crossAxisAlignment: CrossAxisAlignment.center,
                    children: [
                      vSpace(80.h),
                      CustomText(
                        text: title,
                        fontSize: 60,
                        fontFamily: 'obold',
                        width: 800,
                        textColor: AppColors.primaryText,
                        maxline: 2,
                        align: TextAlign.center,
                      ),
                      vSpace(30.h),
                      CustomText(
                        text: description,
                        fontSize: 40,
                        fontFamily: 'sregular',
                        width: 1080,
                        textColor: AppColors.secondaryText,
                        maxline: 6,
                        align: TextAlign.center,
                      ),


                    ],
                  ),
                ),
                Row(
                  mainAxisAlignment: MainAxisAlignment.end,
                  crossAxisAlignment: CrossAxisAlignment.center,
                  children: [
                    SizedBox(
                      width: 230.w,
                    ),
                    Spacer(),
                    Image.asset(
                      indicator,
                      height: 20.h,
                      width: 210.w,
                    ),
                    Spacer(),
                    Transform.scale(
                      scale: 1.5,
                      child: SizedBox(
                        height: 100.h,
                        width: 150.w,
                        child: Image.asset(
                          'assets/intro/Flow 11@512p-25fps.gif',
                        ),
                      ),
                    ),
                    SizedBox(
                      width: 120.w,
                    )
                  ],
                ),
                SizedBox(height: 60.h),
                CustomeButtomWithImage(
                    height: 130.h,
                    width: 950.w,
                    image: button,
                    onTap: () async {
                      if(currentPage == (AdsLoadUtil.isNativeIntroAdLoaded.value ? 3 : 2)){
                        AppNavigation.NavigationPushReplacement(context, PremiumScreen(isFromSplash: true, onDone: (){}));
                        // Navigator.pushReplacement(
                        //   context,
                        //   MaterialPageRoute(
                        //       builder: (context) =>
                        //           PremiumScreen(isFromSplash: true, onDone: () {})),
                        // );
                      }
                      else {
                        pageController.nextPage(
                          duration: const Duration(milliseconds: 300),
                          curve: Curves.easeInOut,
                        );
                      }
                    },
                    isShowAd: false,
                    child: Container(
                      width: 275.w,
                      alignment: Alignment.center,
                      child: CustomText(
                        text:  currentPage == (isNativeloaded ? 3 : 2)
                            ? AppLocalizations.of(context)?.done ??"Done"
                            : AppLocalizations.of(context)?.next ?? "Next",
                        fontSize: 60,
                        fontFamily: 'obold',
                        width: 500,
                        textColor: AppColors.primaryText,
                        maxline: 1,
                        align: TextAlign.center,
                      ),

                    )
                ),

              ],
            ),
          ),
        ],
      ),
    );
  }
}
