import 'package:flutter/material.dart';
import 'package:flutter/services.dart';
import 'package:flutter_screenutil_plus/flutter_screenutil_plus.dart';
import 'package:get/get.dart';
import 'package:learning_cyber_security/utils/app_colors.dart';
import 'package:learning_cyber_security/utils/app_constants.dart';
import 'package:learning_cyber_security/view/splash_screen.dart';
import 'package:learning_cyber_security/view_model/ai_chat_provider.dart';
import 'package:learning_cyber_security/view_model/bookmark_provider.dart';
import 'package:learning_cyber_security/view_model/coin_managment.dart';
import 'package:learning_cyber_security/view_model/daily_update_provider.dart';
import 'package:learning_cyber_security/view_model/fetch_data_provider.dart';
import 'package:learning_cyber_security/view_model/image_provider.dart';
import 'package:learning_cyber_security/view_model/level_quiz_provider.dart';
import 'package:learning_cyber_security/view_model/progress_provider.dart';
import 'package:learning_cyber_security/view_model/provider_screen.dart';
import 'package:provider/provider.dart';
import 'package:shared_preferences/shared_preferences.dart';
import 'package:google_mobile_ads/google_mobile_ads.dart';
import 'package:flutter_localizations/flutter_localizations.dart';
import 'ads/AppLifeReactor.dart';
import 'ads/appOpenAdManager.dart';
import 'l10n/app_localizations.dart';

void main() async {

  WidgetsFlutterBinding.ensureInitialized();
  final prefs = await SharedPreferences.getInstance();
  await MobileAds.instance.initialize();
  showLog("this is after mobile ads initlize");
  final localeCode = prefs.getString('locale') ?? 'en';
  final locale = Locale(localeCode);
  bool firstLaunch = prefs.getBool('isFirstLaunch') ?? true;
  SystemChrome.setPreferredOrientations([DeviceOrientation.portraitUp]);
  SystemChrome.setEnabledSystemUIMode(SystemUiMode.manual, overlays: []);
  SystemChrome.setPreferredOrientations([DeviceOrientation.portraitUp]);
  SystemChrome.setEnabledSystemUIMode(SystemUiMode.immersiveSticky);


  runApp(
    MultiProvider(
      providers: [
        ChangeNotifierProvider<PremiumProvider>(
          create: (_) => PremiumProvider(),
        ),
        ChangeNotifierProvider<FetchDataProvider>(
          create: (_) => FetchDataProvider(),
        ),
        ChangeNotifierProvider<LevelQuizProvider>(
          create: (_) => LevelQuizProvider(),
        ),
        ChangeNotifierProvider<AIChatProvider>(
          create: (_) => AIChatProvider(),
        ),
        ChangeNotifierProvider<DailyUpdateProvider>(
          create: (_) => DailyUpdateProvider(),
        ),
        ChangeNotifierProvider<BookmarkProvider>(
          create: (_) => BookmarkProvider(),
        ),
        ChangeNotifierProvider<CoinProvider>(
          create: (_) => CoinProvider(),
        ),

        ChangeNotifierProvider<ImageProviderService>(
          create: (_) => ImageProviderService(),
        ),
        ChangeNotifierProvider<ProgressProvider>(
          create: (_) => ProgressProvider(),
        ),
      ],
      child: MyApp(initialLocale: locale,),
    ),
  );
}

class MyApp extends StatefulWidget {
  final Locale initialLocale;
  const MyApp({super.key, required this.initialLocale});

  @override
  State<MyApp> createState() => _MyAppState();
  static void setLocale(BuildContext context, Locale locale) {
    _MyAppState state = context.findAncestorStateOfType<_MyAppState>()!;
    state.setLocale(locale);
  }
}

class _MyAppState extends State<MyApp> {
  AppOpenAdManager appOpenAdManager = AppOpenAdManager();
  late AppLifecycleReactor _appLifecycleReactor;
  Locale? _locale;

  @override
  void initState() {
    print("this is main screen log");
    super.initState();
    _locale = widget.initialLocale;
    WidgetsBinding.instance.addPostFrameCallback((timeStamp) {
      _appLifecycleReactor =
          AppLifecycleReactor(appOpenAdManager: appOpenAdManager);
      _appLifecycleReactor.listenToAppStateChanges();
    });
  }

  void setLocale(Locale locale) async {
    final prefs = await SharedPreferences.getInstance();
    await prefs.setString('locale', locale.languageCode); // Save the new locale
    Get.updateLocale(locale);
    setState(() {
      _locale = locale; // Update the locale
    });
  }


  @override
  Widget build(BuildContext context) {
    return ScreenUtilPlusInit(
      designSize: const Size(1080, 1920),
      minTextAdapt: true,
      splitScreenMode: true,
      child: GetMaterialApp(
        debugShowCheckedModeBanner: false,
        locale: _locale,
        localizationsDelegates: [
          GlobalMaterialLocalizations.delegate,
          GlobalWidgetsLocalizations.delegate,
          GlobalCupertinoLocalizations.delegate,
          AppLocalizations.delegate,
        ],
        supportedLocales: AppLocalizations.supportedLocales,
        title: 'CyberX',
        theme: ThemeData(
          useMaterial3: true,
          scaffoldBackgroundColor: AppColors.backgroundColor,
          colorScheme: ColorScheme.fromSeed(seedColor: Colors.deepPurple),
        ),
        home: SplashScreen(),
      ),
    );
  }
}

