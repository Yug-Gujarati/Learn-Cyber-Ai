import 'package:google_mobile_ads/google_mobile_ads.dart';
import 'package:shared_preferences/shared_preferences.dart';

import '../utils/globalVariables.dart';


class AdsVariable {

  static bool isPrivacyOptionsRequired = false;

  static String cs_splash_interstitialAd = "11";
  static String cs_pre_interstitialAd = "11";

  static String cs_normal_openAd = "11";

  static String cs_language_nativeAd = "11";
  static String cs_full_nativeAd = "11";
  static String cs_subTopic_nativeAd = "11";
  static String cs_quiz_nativeAd = "11";
  static String cs_bookmark_nativeAd = "11";
  static String cs_rewardedAd = "11";
  static String cs_home_nativeAd = "11";
  //static String home_native_ad_id = "11";

  static String cs_facebookId = "11";
  static String cs_facebookToken = "11";

  static String cs_nativeBgColor = "000000";
  static String cs_headlineTxtColor = "FFFFFF";
  static String cs_bodyTxtColor = "FFFFFF";
  static String cs_buttonBgColor_start = "0477BF";
  static String cs_buttonBgColor_end = "0477BF";
  static String cs_buttonTextColor = "0477BF";
  static int cs_closebutton_visible_after = 5;
  static double cs_closebutton_opacity = 0.5;
  static double cs_unselected_plan_opacity = 0.5;
  static String cs_selected_plan = "week";
  static String cs_tester_email = "abc";
  static String cs_tester_password = "abc";
  static int cs_free_coin = 0;
  static int cs_rewared_credit = 0;
  static int cs_reduce_coin_on_apicall = 0;


  static int cs_click = 2;
  static int current_click = 0;

  static bool cs_showOpenAdInSplash = false;
 // static bool showSecondNativeInLanguage = false;
  //static bool showPreloadedAd = false;
  static String cs_gemini_api_key = "11";

 // static String year_plan_identifier = "weeklysubscription:weeklysubscription";
  static String week_plan_identifier = "cyberx_weekly_premium:weekly";
  static String month_plan_identifier = "cyberx_monthly_premium:monthly";
  static int cs_image_count = 0;

  //static NativeAd? homeAd;
  static NativeAd? languageAd;
  static NativeAd? subtopicNativeAd;
  static NativeAd? introFullAd;
  static NativeAd? quizNativeAd;
  static NativeAd? bookmarkNativeAd;
  static NativeAd? homeNativeAd;

  static AppOpenAd? appOpenAdInstance;
  static bool isShowingAd = false;

  static void getAdIdsFromLocal() async {
    SharedPreferences prefs = await SharedPreferences.getInstance();

    cs_splash_interstitialAd = prefs.getString("cs_splash_interstitialAd") ?? "11";
    cs_pre_interstitialAd = prefs.getString("cs_pre_interstitialAd") ?? "11";
    cs_normal_openAd = prefs.getString("cs_normal_openAd") ?? "11";
    cs_language_nativeAd = prefs.getString("cs_language_nativeAd") ?? "11";
    cs_full_nativeAd = prefs.getString("cs_full_nativeAd") ?? "11";
    cs_subTopic_nativeAd = prefs.getString("cs_subTopic_nativeAd") ?? "11";
    cs_quiz_nativeAd = prefs.getString("cs_quiz_nativeAd") ?? "11";
    cs_bookmark_nativeAd = prefs.getString("cs_bookmark_nativeAd") ?? "11";
    cs_rewardedAd = prefs.getString("cs_rewardedAd") ?? "11";
    //home_native_ad_id = prefs.getString("home_native_ad_id") ?? "11";
    cs_closebutton_opacity = prefs.getDouble("cs_closebutton_opacity") ?? 0.5;
    cs_closebutton_visible_after = prefs.getInt("cs_closebutton_visible_after") ?? 5;
    cs_unselected_plan_opacity = prefs.getDouble("cs_unselected_plan_opacity") ?? 0.9;
    cs_selected_plan = prefs.getString("cs_selected_plan") ?? "week";
    cs_tester_email = prefs.getString("cs_tester_email") ?? "abc";
    cs_tester_password = prefs.getString("cs_tester_password") ?? "abc";
    cs_free_coin = prefs.getInt("cs_free_coin") ?? 0;
    cs_rewared_credit = prefs.getInt("cs_rewared_credit") ?? 0;
    cs_reduce_coin_on_apicall = prefs.getInt("cs_reduce_coin_on_apicall") ?? 0;


    cs_click = prefs.getInt("cs_click") ?? 2;

    cs_showOpenAdInSplash = prefs.getBool("cs_showOpenAdInSplash") ?? false;
    cs_gemini_api_key = prefs.getString("cs_gemini_api_key") ?? "11";
    cs_home_nativeAd = prefs.getString("cs_home_nativeAd") ?? "11";
    //showSecondNativeInLanguage = prefs.getBool("showSecondNativeInLanguage") ?? false;
    //showPreloadedAd = prefs.getBool("showPreloadedAd") ?? false;

    cs_image_count = prefs.getInt("cs_image_count") ?? 0;
  }


  static void setAdIdsFromLocal() async {
    SharedPreferences prefs = await SharedPreferences.getInstance();

    prefs.setString("cs_splash_interstitialAd", cs_splash_interstitialAd);
    prefs.setString("cs_pre_interstitialAd", cs_pre_interstitialAd);
    prefs.setString("cs_normal_openAd", cs_normal_openAd);
    prefs.setString("cs_language_nativeAd", cs_language_nativeAd);
    prefs.setString("cs_full_nativeAd", cs_full_nativeAd);
    prefs.setString("cs_subTopic_nativeAd", cs_subTopic_nativeAd);
    prefs.setString("cs_quiz_nativeAd", cs_quiz_nativeAd);
    prefs.setString("cs_bookmark_nativeAd", cs_bookmark_nativeAd);
    prefs.setString("cs_rewardedAd", cs_rewardedAd);
    prefs.setInt("cs_free_coin", cs_free_coin);
    prefs.setString("cs_home_nativeAd", cs_home_nativeAd);
    //prefs.setString("home_native_ad_id", home_native_ad_id);

    prefs.setInt("cs_click", cs_click);
    prefs.setBool("cs_showOpenAdInSplash", cs_showOpenAdInSplash);
    //prefs.setBool("showSecondNativeInLanguage", showSecondNativeInLanguage);
    prefs.setString("cs_gemini_api_key", cs_gemini_api_key);
    prefs.setInt("cs_reduce_coin_on_apicall", cs_reduce_coin_on_apicall);
    prefs.setInt("cs_rewared_credit", cs_rewared_credit);
    prefs.setInt("cs_image_count", cs_image_count);


    //prefs.setBool("showPreloadedAd", showPreloadedAd);
  }


  static void resetAdIds() {

    cs_splash_interstitialAd = "11";
    cs_pre_interstitialAd = "11";
    cs_normal_openAd = "11";
    cs_language_nativeAd = "11";
    cs_full_nativeAd = "11";
    cs_subTopic_nativeAd = "11";
    cs_quiz_nativeAd = "11";
    cs_full_nativeAd = "11";
    cs_bookmark_nativeAd = "11";
    cs_rewardedAd = "11";
    cs_home_nativeAd = "11";
    //home_native_ad_id = "11";

    cs_click = 2;

    cs_showOpenAdInSplash = false;
    //showSecondNativeInLanguage = false;
    //showPreloadedAd = false;

    GlobalVariables.isPremiumUser = true;
  }

}
