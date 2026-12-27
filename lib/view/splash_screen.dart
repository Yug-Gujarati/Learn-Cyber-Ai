
import 'package:flutter/material.dart';
import 'package:flutter_screenutil_plus/flutter_screenutil_plus.dart';
import 'package:learning_cyber_security/utils/custom_text.dart';
import 'package:learning_cyber_security/view/home_screen.dart';
import 'package:learning_cyber_security/view/language_screen.dart';
import 'package:learning_cyber_security/view/premium_screen.dart';
import 'package:lottie/lottie.dart';
import 'package:provider/provider.dart';
import 'package:shared_preferences/shared_preferences.dart';

import '../ads/AdsVariable.dart';
import '../ads/ads_init_utils.dart';
import '../ads/ads_loading_util.dart';
import '../ads/analytics_service.dart';
import '../l10n/app_localizations.dart';
import '../utils/app_colors.dart';
import '../utils/app_constants.dart';
import '../utils/globalVariables.dart';
import '../utils/navigation.dart';
import '../view_model/image_provider.dart';

class SplashScreen extends StatefulWidget {
  const SplashScreen({super.key});

  @override
  State<SplashScreen> createState() => _SplashScreenState();
}

class _SplashScreenState extends State<SplashScreen> with SingleTickerProviderStateMixin {
  late AnimationController _animationController;
  late Animation<double> _scaleAnimation;
  late Animation<double> _fadeAnimation;
  late Animation<double> _rotationAnimation;

  @override
  void initState() {
    super.initState();

    // Initialize animation controller
    _animationController = AnimationController(
      vsync: this,
      duration: Duration(seconds: 3),
    );

    // Scale animation (zoom in effect)
    _scaleAnimation = Tween<double>(begin: 0.5, end: 1.0).animate(
      CurvedAnimation(
        parent: _animationController,
        curve: Curves.elasticOut,
      ),
    );

    // Fade animation
    _fadeAnimation = Tween<double>(begin: 0.0, end: 1.0).animate(
      CurvedAnimation(
        parent: _animationController,
        curve: Interval(0.0, 0.6, curve: Curves.easeIn),
      ),
    );

    // Rotation animation (optional - subtle rotation)
    _rotationAnimation = Tween<double>(begin: -0.1, end: 0.0).animate(
      CurvedAnimation(
        parent: _animationController,
        curve: Curves.easeOut,
      ),
    );

    // Start the animation
    _animationController.forward();

    WidgetsBinding.instance.addPostFrameCallback((callback) async {
      await AdsSplashUtils().getOnlineIds(
        preLoads: () {
          loadPreLoadAds();
        }, navigateScreen: () {
        navigation();
      },
      );
      FirebaseAnalyticsService.logEvent(eventName: "CS_SPLASH_SCREEN");
      loadImage();
    });
  }

  @override
  void dispose() {
    _animationController.dispose();
    super.dispose();
  }

  Future<void> loadImage() async {
  showLog("this is load image method");
    await Provider.of<ImageProviderService>(context, listen: false)
        .loadImages();

  }

  Future<void> navigation() async{
    final prefs = await SharedPreferences.getInstance();
    bool isFirstLaunch = prefs.getBool('isFirstLaunch') ?? true;
    if (isFirstLaunch) {
      AppNavigation.NavigationPushReplacement(
          context, LanguagePage(isFromHomeScreen: false)
      );

    } else {
      if (GlobalVariables.isPremiumUser) {
        AppNavigation.NavigationPushReplacement(
            context, HomeScreen()
        );
      } else {
        AppNavigation.NavigationPushReplacement(
            context, PremiumScreen(isFromSplash: true, onDone: (){})
        );

      }
    }
  }

  void loadPreLoadAds() async {
    showLog("Call Method loadPreLoadAds");
    final prefs = await SharedPreferences.getInstance();
    bool isFirstLaunch = prefs.getBool('isFirstLaunch') ?? true;
    showLog('isFirstLaunch Splash screen $isFirstLaunch');
    showLog("AdsVariable.isFirstTime ----> $isFirstLaunch");

    if (isFirstLaunch) {
      AdsVariable.languageAd = await AdsLoadUtil().loadNative(AdsVariable.cs_language_nativeAd, false);
      showLog("AdsVariable.nativeAdLanguage ---> ${AdsVariable.languageAd}");
     // AdsVariable.introFullAd = await AdsLoadUtil().loadIntroNative(AdsVariable.cs_full_nativeAd, false);
      showLog("AdsVariable.full_nativead ---> ${AdsVariable.languageAd}");
    } else {
      showLog("Pre-load another native ad if available");
    }
  }

  @override
  Widget build(BuildContext context) {
    return Scaffold(
      body: Container(
        height: 1920.h,
        width: 1080.w,
        decoration: BoxDecoration(
            image: DecorationImage(image: AssetImage("assets/splash/bg.png"), fit: BoxFit.fill)
        ),
        child: Center(
          child: Column(
            mainAxisAlignment: MainAxisAlignment.center,
            children: [
              SizedBox(height: 200.h,),
              Spacer(),

              // Animated App Icon
              AnimatedBuilder(
                animation: _animationController,
                builder: (context, child) {
                  return Transform.scale(
                    scale: _scaleAnimation.value,
                    child: Transform.rotate(
                      angle: _rotationAnimation.value,
                      child: Opacity(
                        opacity: _fadeAnimation.value,
                        child: Image.asset(
                          "assets/splash/app_icon2.png",
                          height: 450.h,
                        ),
                      ),
                    ),
                  );
                },
              ),

              Spacer(),
              CustomText(
                  text: AppLocalizations.of(context)?.cyberX ??"CyberX",
                  fontSize: 70,
                  textColor: AppColors.primaryText,
                  fontFamily: "obold",
                  width: 900,
                  align: TextAlign.center,
                  maxline: 1),
              CustomText(
                  text: AppLocalizations.of(context)?.aiCyberSecurity ??"AI Cyber Security Learner",
                  fontSize: 45,
                  textColor: AppColors.primaryText,
                  fontFamily: "obold",
                  width: 900,
                  align: TextAlign.center,
                  maxline: 1),
              Spacer(),


              SizedBox(height: 60.h,),
              Lottie.asset("assets/home/lodder2.json", height: 200.h),
              SizedBox(height: 10.h,),
              CustomText(
                  text: AppLocalizations.of(context)?.thisActionmay ??"This action may contain ads",
                  fontSize: 40,
                  fontFamily: 'sregular',
                  textColor: AppColors.secondaryText,
                  width: 900,
                  align: TextAlign.center,
                  maxline: 1
              ),
              SizedBox(height: 80.h,),

            ],
          ),
        ),
      ),
    );
  }
}