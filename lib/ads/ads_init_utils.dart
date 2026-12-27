import 'dart:async';
import 'dart:convert';
import 'dart:developer';
import 'dart:io';
import 'package:google_mobile_ads/google_mobile_ads.dart';
import 'package:app_tracking_transparency/app_tracking_transparency.dart';
import 'package:firebase_core/firebase_core.dart';
import 'package:firebase_crashlytics/firebase_crashlytics.dart';
import 'package:firebase_remote_config/firebase_remote_config.dart';
import 'package:flutter/material.dart';
import 'package:flutter/services.dart';
import 'package:provider/provider.dart';
import 'package:purchases_flutter/purchases_flutter.dart';
import 'package:shared_preferences/shared_preferences.dart';
import 'package:firebase_messaging/firebase_messaging.dart';
import '../utils/app_constants.dart';
import '../utils/constant.dart';
import '../utils/globalVariables.dart';
import '../utils/store_config.dart';
import '../view_model/coin_managment.dart';
import 'AdsVariable.dart';
import 'ads_loading_util.dart';


@pragma('vm:entry-point')
Future<void> _firebaseMessagingBackgroundHandler(RemoteMessage message) async {
  await Firebase.initializeApp();
  print("Background message: ${message.notification?.title}");
}


class AdsSplashUtils {
  late SharedPreferences prefs;

  getOnlineIds(
      {required Function() preLoads, required Function() navigateScreen}) async {
    log("In Get Ads");
    prefs = await SharedPreferences.getInstance();

    premiumInit();
    configureSDK();

    AdsVariable.getAdIdsFromLocal();

    try {
      if (await GlobalVariables.isInternetConnected()) {
        try {
          await Firebase.initializeApp(
            options: FirebaseOptions(
              apiKey: "AIzaSyBhsdL0RVkYz0Q_2CgjNJNPSCk8mHTo5c4",
              appId: "1:379091877737:android:893fd1e7e3f28800adc7f8",
              messagingSenderId: "XXX",
              projectId: "learningcyber-e4175",
            ),
          ).then((value) {
            /// add this line to enable firebase crashlytics
            FlutterError.onError =
                FirebaseCrashlytics.instance.recordFlutterFatalError;
            log("Firebase Initialized");
          });
          final remoteConfig = FirebaseRemoteConfig.instance;
          await remoteConfig.setConfigSettings(RemoteConfigSettings(
            fetchTimeout: const Duration(minutes: 1),
            minimumFetchInterval: const Duration(minutes: 5),
          ));



          FirebaseMessaging.onBackgroundMessage(_firebaseMessagingBackgroundHandler);


          await remoteConfig.fetchAndActivate();
          showLog("Map is ${remoteConfig.getValue("cyber_security_learn").asString()}");
          Map<String, dynamic> mapValues1 =
          jsonDecode(remoteConfig.getValue("cyber_security_learn").asString());
          showLog("map is $mapValues1");

          showLog("this is 1");

          AdsVariable.cs_splash_interstitialAd =
          mapValues1["cs_splash_interstitialAd"];
          AdsVariable.cs_pre_interstitialAd = mapValues1["cs_pre_interstitialAd"];
          AdsVariable.cs_normal_openAd = mapValues1["cs_normal_openAd"];
          AdsVariable.cs_language_nativeAd =
          mapValues1["cs_language_nativeAd"];
          AdsVariable.cs_full_nativeAd = mapValues1["cs_full_nativeAd"];
          AdsVariable.cs_rewardedAd = mapValues1["cs_rewardedAd"];
          showLog("this is 2");
          AdsVariable.cs_nativeBgColor = mapValues1["cs_nativeBgColor"];
          AdsVariable.cs_buttonTextColor =
          mapValues1["cs_buttonTextColor"];
          AdsVariable.cs_buttonBgColor_start = mapValues1["cs_buttonBgColor_start"];
          AdsVariable.cs_buttonBgColor_end =
          mapValues1["cs_buttonBgColor_end"];
          AdsVariable.cs_headlineTxtColor = mapValues1["cs_headlineTxtColor"];
          AdsVariable.cs_bodyTxtColor = mapValues1["cs_bodyTxtColor"];
          showLog("this is 3");
          AdsVariable.cs_facebookId = mapValues1["cs_facebookId"];
          AdsVariable.cs_facebookToken = mapValues1["cs_facebookToken"];

          AdsVariable.cs_showOpenAdInSplash = mapValues1["cs_showOpenAdInSplash"];
          //AdsVariable.showPreloadedAd = mapValues1["show_preloaded_ad"];
          AdsVariable.cs_closebutton_visible_after =
          mapValues1["cs_closebutton_visible_after"];
          showLog("this is 5");
          AdsVariable.cs_closebutton_opacity = mapValues1["cs_closebutton_opacity"];
          AdsVariable.cs_unselected_plan_opacity =
          mapValues1["cs_unselected_plan_opacity"];
          AdsVariable.cs_selected_plan = mapValues1["cs_selected_plan"];
          AdsVariable.cs_tester_email = mapValues1["cs_tester_email"];
          AdsVariable.cs_tester_password = mapValues1["cs_tester_password"];
          AdsVariable.cs_free_coin = mapValues1["cs_free_coin"];
          print("this is in splash util ${AdsVariable.cs_free_coin}");
          AdsVariable.cs_subTopic_nativeAd = mapValues1["cs_subTopic_nativeAd"];
          AdsVariable.cs_quiz_nativeAd = mapValues1["cs_quiz_nativeAd"];
          AdsVariable.cs_bookmark_nativeAd = mapValues1["cs_bookmark_nativeAd"];

          AdsVariable.cs_click = mapValues1["cs_click"];
          AdsVariable.cs_gemini_api_key = mapValues1["cs_gemini_api_key"];
          AdsVariable.cs_home_nativeAd = mapValues1["cs_home_nativeAd"];
          AdsVariable.cs_free_coin = mapValues1["cs_free_coin"];
          AdsVariable.cs_reduce_coin_on_apicall = mapValues1["cs_reduce_coin_on_apicall"];
          AdsVariable.cs_image_count = mapValues1["cs_image_count"];
          showLog("this is is update ${AdsVariable.cs_image_count}");


          showLog("this is 4");
          AdsVariable.setAdIdsFromLocal();

          await fetchPurchase();

          setupFbAdsId();

          if (GlobalVariables.isPremiumUser) {
            Future.delayed(const Duration(seconds: 3), () {
              navigateScreen();
            });
            return;
          }

          ///LOAD AND SHOW OPEN OR SPLASH AD BASED ON CONDITION
          if (AdsVariable.cs_showOpenAdInSplash) {
            showLog("this is open ad show");
            AdsLoadUtil().loadAndShowOpenAdInSplash(
                navigateScreen, AdsVariable.cs_normal_openAd, preLoads);
          } else {
            showLog("this is inter ad show");
            AdsLoadUtil().loadInterSplash(
                preLoads, navigateScreen, AdsVariable.cs_splash_interstitialAd);
          }
        } on PlatformException catch (exception) {
          Future.delayed(Duration(seconds: 3), () {
            navigateScreen();
          });
          showLog("Exception is $exception");
        } catch (exception) {
          Future.delayed(Duration(seconds: 3), () {
            navigateScreen();
          });
          showLog("Exception is $exception");
        }
      } else {
        print("Not Connected");

        Future.delayed(Duration(seconds: 3), () {
          navigateScreen();
        });

        /// Facebook id setup
      }
    } catch (e) {
      print(e);
      Future.delayed(Duration(seconds: 3), () {
        navigateScreen();
      });
    }
  }

  fetchPurchase() async {
    try {
      final customerInfo = await Purchases.getCustomerInfo();
      print("CUSTOMER INFO $customerInfo");
      if (customerInfo.entitlements.all[entitlementKey] != null &&
          customerInfo.entitlements.all[entitlementKey]!.isActive == true) {
        GlobalVariables.isPremiumUser = true;
        AdsVariable.resetAdIds();
      } else {
        GlobalVariables.isPremiumUser = false;
      }

      if (GlobalVariables.isPremiumUser) {
        showLog("Purchase ----->${GlobalVariables.isPremiumUser}");
        AdsVariable.resetAdIds();
      }
    } catch (e) {
      showLog("PURCHASE_ERROR >> ${e.toString()}");
    }
  }

  static void onShowAds(BuildContext context, Function onDismiss) {
    if (AdsVariable.cs_pre_interstitialAd == "11") {
      onDismiss();
      return;
    }
    try {
      if (AdsVariable.current_click % AdsVariable.cs_click == 0) {
        AdsLoadUtil.loadAndShowOnceInterstitial(
            adId: AdsVariable.cs_pre_interstitialAd,
            onDismissed: () {
              onDismiss();
            }
        );
      }
      else {
        onDismiss();
      }
    } catch (e) {
      print("ERROR is $e");
      onDismiss();
    }
    AdsVariable.current_click++;
  }


  Future<void> rewardCredit(BuildContext context, int rewaredCredit) async{
    showLog("User earned reward: $rewaredCredit");

    try{
      final coinProvider = Provider.of<CoinProvider>(context, listen: false);
      coinProvider.incrementCoins(rewaredCredit);
      await context.read<CoinProvider>().fetchCoins();

      int currentCoins = context.read<CoinProvider>().coins;

      showLog("this is rewared after ad credits $currentCoins");

    }
    catch(e){
      showLog("this is error in rewared given $e");
    }

  }

}




premiumInit() {
  if (Platform.isIOS || Platform.isMacOS) {
    StoreConfig(
      store: Store.appStore,
      apiKey: appleApiKey,
    );
  } else if (Platform.isAndroid) {
    const useAmazon = bool.fromEnvironment("amazon");
    StoreConfig(
      store: useAmazon ? Store.amazon : Store.playStore,
      apiKey: useAmazon ? "amazonApiKey" : googleApiKey,
    );
  }
}

void setupFbAdsId() async {
  showLog("Call 1");
  const platformMethodChannel = MethodChannel('nativeChannel');
  showLog("Call 2");
  if (Platform.isIOS) {
    platformMethodChannel.invokeMethod('setToast', {
      'isPurchase': GlobalVariables.isPremiumUser.toString(),
      'facebookId': AdsVariable.cs_facebookId,
      'facebookToken': AdsVariable.cs_facebookToken,
      'nativeBGColor': AdsVariable.cs_nativeBgColor,
      'btnBgColor': AdsVariable.cs_buttonBgColor_start,
      'btnBgColor3': AdsVariable.cs_buttonBgColor_end,
      'btnTextColor': AdsVariable.cs_buttonTextColor,
      'headerTextColor': AdsVariable.cs_headlineTxtColor,
      'bodyTextColor': AdsVariable.cs_bodyTxtColor,
    });
  } else {
    platformMethodChannel.invokeMethod('setToast', {
      'fb_appid': AdsVariable.cs_facebookId,
      'fb_token': AdsVariable.cs_facebookToken,
      'btnBgColorG1': "#${AdsVariable.cs_buttonBgColor_start}",
      'btnBgColorG2': "#${AdsVariable.cs_buttonBgColor_end}",
      'nativeBGColor': "#${AdsVariable.cs_nativeBgColor}",
      'headerTextColor': "#${AdsVariable.cs_headlineTxtColor}",
      'bodyTextColor': "#${AdsVariable.cs_bodyTxtColor}",
      'btnTextColor': "#${AdsVariable.cs_buttonTextColor}",
    });
  }
  showLog("Call 3");
}

Future<void> configureSDK() async {
  await Purchases.setLogLevel(LogLevel.debug);
  showLog('==========setLogLevel=============');
  PurchasesConfiguration configuration;
  if (StoreConfig.isForAmazonAppstore()) {
    configuration = AmazonConfiguration(StoreConfig.instance.apiKey);
  } else {
    configuration = PurchasesConfiguration(StoreConfig.instance.apiKey);
  }
  configuration.entitlementVerificationMode = EntitlementVerificationMode.informational;
  await Purchases.configure(configuration);
  await Purchases.enableAdServicesAttributionTokenCollection();
}

Future<FormError?> initializeGDPR() async {
  final completer = Completer<FormError?>();
  final params = ConsentRequestParameters(
      // consentDebugSettings: ConsentDebugSettings(debugGeography: DebugGeography.debugGeographyEea, testIdentifiers: ['1D1F38988F68A750C4E81465BAA4D7FB']),
      );
  ConsentInformation.instance.requestConsentInfoUpdate(
    params,
    () async {
      if (await isPrivacyOptionsStatus()) {
        await loadConsentForm();
      } else {
        await initializeWithOutGDPR();
      }
      completer.complete();
    },
    (error) {
      completer.complete(error);
    },
  );

  return completer.future;
}

Future<TrackingStatus> initializeWithOutGDPR() async {
  final completer = Completer<TrackingStatus>();
  AppTrackingTransparency.requestTrackingAuthorization().then((value) async {
    final status = await AppTrackingTransparency.trackingAuthorizationStatus;
    if (status == TrackingStatus.authorized) {
      print("GDPR: TrackingStatus.required");
      await initializeMobileAds();
      completer.complete(TrackingStatus.authorized);
    } else {
      print("GDPR: TrackingStatus Not Required");
      await initializeMobileAds();
      completer.complete(TrackingStatus.denied);
    }
  });
  return completer.future;
}

void showPrivacyOptionsForm(OnConsentFormDismissedListener onConsentFormDismissedListener) {
  ConsentForm.showPrivacyOptionsForm(onConsentFormDismissedListener);
}

Future<FormError?> loadConsentForm() async {
  final completer = Completer<FormError?>();

  ConsentForm.loadConsentForm(
    (consentForm) async {
      final status = await ConsentInformation.instance.getConsentStatus();
      if (status == ConsentStatus.required) {
        consentForm.show((formError) {
          completer.complete(loadConsentForm());
        });
      } else {
        await initializeMobileAds();
        completer.complete();
      }
    },
    (FormError? error) {
      completer.complete(error);
    },
  );

  return completer.future;
}

Future<void> initializeMobileAds() async {
  if (await isPrivacyOptionsStatus()) {
    AdsVariable.isPrivacyOptionsRequired = true;
  } else {
    AdsVariable.isPrivacyOptionsRequired = false;
  }
  await MobileAds.instance.initialize();
}

Future<bool> isPrivacyOptionsStatus() async {
  return await ConsentInformation.instance.getPrivacyOptionsRequirementStatus() ==
      PrivacyOptionsRequirementStatus.required;
}
