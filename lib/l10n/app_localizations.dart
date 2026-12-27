import 'dart:async';

import 'package:flutter/foundation.dart';
import 'package:flutter/widgets.dart';
import 'package:flutter_localizations/flutter_localizations.dart';
import 'package:intl/intl.dart' as intl;

import 'app_localizations_ar.dart';
import 'app_localizations_de.dart';
import 'app_localizations_en.dart';
import 'app_localizations_es.dart';
import 'app_localizations_fr.dart';
import 'app_localizations_hi.dart';
import 'app_localizations_it.dart';
import 'app_localizations_ja.dart';
import 'app_localizations_ko.dart';
import 'app_localizations_ms.dart';
import 'app_localizations_nl.dart';
import 'app_localizations_pa.dart';
import 'app_localizations_pt.dart';
import 'app_localizations_ru.dart';
import 'app_localizations_th.dart';
import 'app_localizations_tr.dart';
import 'app_localizations_vi.dart';
import 'app_localizations_zh.dart';

// ignore_for_file: type=lint

/// Callers can lookup localized strings with an instance of AppLocalizations
/// returned by `AppLocalizations.of(context)`.
///
/// Applications need to include `AppLocalizations.delegate()` in their app's
/// `localizationDelegates` list, and the locales they support in the app's
/// `supportedLocales` list. For example:
///
/// ```dart
/// import 'l10n/app_localizations.dart';
///
/// return MaterialApp(
///   localizationsDelegates: AppLocalizations.localizationsDelegates,
///   supportedLocales: AppLocalizations.supportedLocales,
///   home: MyApplicationHome(),
/// );
/// ```
///
/// ## Update pubspec.yaml
///
/// Please make sure to update your pubspec.yaml to include the following
/// packages:
///
/// ```yaml
/// dependencies:
///   # Internationalization support.
///   flutter_localizations:
///     sdk: flutter
///   intl: any # Use the pinned version from flutter_localizations
///
///   # Rest of dependencies
/// ```
///
/// ## iOS Applications
///
/// iOS applications define key application metadata, including supported
/// locales, in an Info.plist file that is built into the application bundle.
/// To configure the locales supported by your app, you’ll need to edit this
/// file.
///
/// First, open your project’s ios/Runner.xcworkspace Xcode workspace file.
/// Then, in the Project Navigator, open the Info.plist file under the Runner
/// project’s Runner folder.
///
/// Next, select the Information Property List item, select Add Item from the
/// Editor menu, then select Localizations from the pop-up menu.
///
/// Select and expand the newly-created Localizations item then, for each
/// locale your application supports, add a new item and select the locale
/// you wish to add from the pop-up menu in the Value field. This list should
/// be consistent with the languages listed in the AppLocalizations.supportedLocales
/// property.
abstract class AppLocalizations {
  AppLocalizations(String locale)
    : localeName = intl.Intl.canonicalizedLocale(locale.toString());

  final String localeName;

  static AppLocalizations? of(BuildContext context) {
    return Localizations.of<AppLocalizations>(context, AppLocalizations);
  }

  static const LocalizationsDelegate<AppLocalizations> delegate =
      _AppLocalizationsDelegate();

  /// A list of this localizations delegate along with the default localizations
  /// delegates.
  ///
  /// Returns a list of localizations delegates containing this delegate along with
  /// GlobalMaterialLocalizations.delegate, GlobalCupertinoLocalizations.delegate,
  /// and GlobalWidgetsLocalizations.delegate.
  ///
  /// Additional delegates can be added by appending to this list in
  /// MaterialApp. This list does not have to be used at all if a custom list
  /// of delegates is preferred or required.
  static const List<LocalizationsDelegate<dynamic>> localizationsDelegates =
      <LocalizationsDelegate<dynamic>>[
        delegate,
        GlobalMaterialLocalizations.delegate,
        GlobalCupertinoLocalizations.delegate,
        GlobalWidgetsLocalizations.delegate,
      ];

  /// A list of this localizations delegate's supported locales.
  static const List<Locale> supportedLocales = <Locale>[
    Locale('ar'),
    Locale('de'),
    Locale('en'),
    Locale('es'),
    Locale('fr'),
    Locale('hi'),
    Locale('it'),
    Locale('ja'),
    Locale('ko'),
    Locale('ms'),
    Locale('nl'),
    Locale('pa'),
    Locale('pt'),
    Locale('ru'),
    Locale('th'),
    Locale('tr'),
    Locale('vi'),
    Locale('zh'),
  ];

  /// No description provided for @cyberX.
  ///
  /// In en, this message translates to:
  /// **'CyberX'**
  String get cyberX;

  /// No description provided for @aiCyberSecurity.
  ///
  /// In en, this message translates to:
  /// **'Learn cyber with AI'**
  String get aiCyberSecurity;

  /// No description provided for @thisActionmay.
  ///
  /// In en, this message translates to:
  /// **'This action may contain ads'**
  String get thisActionmay;

  /// No description provided for @selectelanguage.
  ///
  /// In en, this message translates to:
  /// **'Select Language'**
  String get selectelanguage;

  /// No description provided for @mastercybersecuritywithai.
  ///
  /// In en, this message translates to:
  /// **'Master Cybersecurity with AI Intelligence'**
  String get mastercybersecuritywithai;

  /// No description provided for @stepintoasmarterwayoflearning.
  ///
  /// In en, this message translates to:
  /// **'Step into a smarter way of learning. AI Cyber Learn adapts to your skill level, helping you explore digital defense through interactive lessons, real attacks, and smart AI insights.'**
  String get stepintoasmarterwayoflearning;

  /// No description provided for @dailyintelligencere.
  ///
  /// In en, this message translates to:
  /// **'Daily Intelligence, Real-Time Awareness'**
  String get dailyintelligencere;

  /// No description provided for @dayDailyUpdatesOn.
  ///
  /// In en, this message translates to:
  /// **'Get daily updates on new vulnerabilities, hacks, and trends — so you stay one step ahead in a fast-evolving digital world.'**
  String get dayDailyUpdatesOn;

  /// No description provided for @simulateDetectDefend.
  ///
  /// In en, this message translates to:
  /// **'Simulate. Detect. Defend.'**
  String get simulateDetectDefend;

  /// No description provided for @startyoujourney.
  ///
  /// In en, this message translates to:
  /// **'Start your journey into cybersecurity — guided by AI, fueled by curiosity, and built for the future of digital protection.'**
  String get startyoujourney;

  /// No description provided for @next.
  ///
  /// In en, this message translates to:
  /// **'Next'**
  String get next;

  /// No description provided for @done.
  ///
  /// In en, this message translates to:
  /// **'Done'**
  String get done;

  /// No description provided for @upgradeToPremium.
  ///
  /// In en, this message translates to:
  /// **'Upgrade to premium'**
  String get upgradeToPremium;

  /// No description provided for @unlockquizzesand.
  ///
  /// In en, this message translates to:
  /// **'Unlock quizzes and your AI mentor - completely ad-free'**
  String get unlockquizzesand;

  /// No description provided for @monthly.
  ///
  /// In en, this message translates to:
  /// **'Monthly'**
  String get monthly;

  /// No description provided for @weekly.
  ///
  /// In en, this message translates to:
  /// **'Weekly'**
  String get weekly;

  /// No description provided for @yearly.
  ///
  /// In en, this message translates to:
  /// **'Yearly'**
  String get yearly;

  /// No description provided for @mostpopular.
  ///
  /// In en, this message translates to:
  /// **'Most Popular'**
  String get mostpopular;

  /// No description provided for @bestvalue.
  ///
  /// In en, this message translates to:
  /// **'Best Value'**
  String get bestvalue;

  /// No description provided for @payofmonth.
  ///
  /// In en, this message translates to:
  /// **'Pay For 1 Month'**
  String get payofmonth;

  /// No description provided for @payforweek.
  ///
  /// In en, this message translates to:
  /// **'Pay For 1 Week'**
  String get payforweek;

  /// No description provided for @payforyear.
  ///
  /// In en, this message translates to:
  /// **'Pay For 1 Year'**
  String get payforyear;

  /// No description provided for @continuee.
  ///
  /// In en, this message translates to:
  /// **'Continue'**
  String get continuee;

  /// No description provided for @autoRenewWeekly.
  ///
  /// In en, this message translates to:
  /// **'Auto-renews after 1 week. Cancel anytime.'**
  String get autoRenewWeekly;

  /// No description provided for @autoRenewMonthly.
  ///
  /// In en, this message translates to:
  /// **'Auto-renews after 1 month. Cancel anytime.'**
  String get autoRenewMonthly;

  /// No description provided for @termsofuse.
  ///
  /// In en, this message translates to:
  /// **'Terms of use'**
  String get termsofuse;

  /// No description provided for @restore.
  ///
  /// In en, this message translates to:
  /// **'Restore'**
  String get restore;

  /// No description provided for @privacypolicy.
  ///
  /// In en, this message translates to:
  /// **'Privacy Policy'**
  String get privacypolicy;

  /// No description provided for @setting.
  ///
  /// In en, this message translates to:
  /// **'Setting'**
  String get setting;

  /// No description provided for @rateup.
  ///
  /// In en, this message translates to:
  /// **'Rate Us'**
  String get rateup;

  /// No description provided for @shareapp.
  ///
  /// In en, this message translates to:
  /// **'Share app'**
  String get shareapp;

  /// No description provided for @language.
  ///
  /// In en, this message translates to:
  /// **'Select Language'**
  String get language;

  /// No description provided for @startLearning.
  ///
  /// In en, this message translates to:
  /// **'Start Learning'**
  String get startLearning;

  /// No description provided for @takequiz.
  ///
  /// In en, this message translates to:
  /// **'Take Quiz'**
  String get takequiz;

  /// No description provided for @aiAssistant.
  ///
  /// In en, this message translates to:
  /// **'AI Assistant'**
  String get aiAssistant;

  /// No description provided for @dailyBoost.
  ///
  /// In en, this message translates to:
  /// **'Daily Boost'**
  String get dailyBoost;

  /// No description provided for @bookmark.
  ///
  /// In en, this message translates to:
  /// **'Bookmark'**
  String get bookmark;

  /// No description provided for @advanceTopics.
  ///
  /// In en, this message translates to:
  /// **'Advance Topics'**
  String get advanceTopics;

  /// No description provided for @topic.
  ///
  /// In en, this message translates to:
  /// **'Topic'**
  String get topic;

  /// No description provided for @explore.
  ///
  /// In en, this message translates to:
  /// **'Explore all content'**
  String get explore;

  /// No description provided for @content.
  ///
  /// In en, this message translates to:
  /// **'Content'**
  String get content;

  /// No description provided for @startquiz.
  ///
  /// In en, this message translates to:
  /// **'Start Quiz'**
  String get startquiz;

  /// No description provided for @addedtobookmark.
  ///
  /// In en, this message translates to:
  /// **'Added to bookmark'**
  String get addedtobookmark;

  /// No description provided for @quizlevels.
  ///
  /// In en, this message translates to:
  /// **'Quiz Levels'**
  String get quizlevels;

  /// No description provided for @level.
  ///
  /// In en, this message translates to:
  /// **'Levels'**
  String get level;

  /// No description provided for @keeplearning.
  ///
  /// In en, this message translates to:
  /// **'Keep Learning'**
  String get keeplearning;

  /// No description provided for @yourscore.
  ///
  /// In en, this message translates to:
  /// **'Your Score'**
  String get yourscore;

  /// No description provided for @out.
  ///
  /// In en, this message translates to:
  /// **'Out'**
  String get out;

  /// No description provided for @correct.
  ///
  /// In en, this message translates to:
  /// **'Correct'**
  String get correct;

  /// No description provided for @youranswer.
  ///
  /// In en, this message translates to:
  /// **'Your Answer'**
  String get youranswer;

  /// No description provided for @correctanswer.
  ///
  /// In en, this message translates to:
  /// **'Correct answer'**
  String get correctanswer;

  /// No description provided for @retakequiz.
  ///
  /// In en, this message translates to:
  /// **'Retake Quiz'**
  String get retakequiz;

  /// No description provided for @finish.
  ///
  /// In en, this message translates to:
  /// **'Finish'**
  String get finish;

  /// No description provided for @congratulations.
  ///
  /// In en, this message translates to:
  /// **'Congratulations!'**
  String get congratulations;

  /// No description provided for @reviewanswers.
  ///
  /// In en, this message translates to:
  /// **'Review Answers'**
  String get reviewanswers;

  /// No description provided for @cyberAIAssistant.
  ///
  /// In en, this message translates to:
  /// **'Cyber AI Assistant'**
  String get cyberAIAssistant;

  /// No description provided for @startaconversation.
  ///
  /// In en, this message translates to:
  /// **'Start a conversation'**
  String get startaconversation;

  /// No description provided for @askmeanything.
  ///
  /// In en, this message translates to:
  /// **'Ask me anything about cybersecurity!'**
  String get askmeanything;

  /// No description provided for @askaaboutcyber.
  ///
  /// In en, this message translates to:
  /// **'Ask about cybersecurity...'**
  String get askaaboutcyber;

  /// No description provided for @dailycyber.
  ///
  /// In en, this message translates to:
  /// **'Daily Cyber Update'**
  String get dailycyber;

  /// No description provided for @bookmarks.
  ///
  /// In en, this message translates to:
  /// **'Bookmarks'**
  String get bookmarks;

  /// No description provided for @exitquiz.
  ///
  /// In en, this message translates to:
  /// **'Exit Quiz'**
  String get exitquiz;

  /// No description provided for @youprogresswillbelost.
  ///
  /// In en, this message translates to:
  /// **'Your progress will be lost. Are you sure you want to exit?'**
  String get youprogresswillbelost;

  /// No description provided for @previous.
  ///
  /// In en, this message translates to:
  /// **'Previous'**
  String get previous;

  /// No description provided for @howdidyouliketogeneratelyrice.
  ///
  /// In en, this message translates to:
  /// **'Choose how you\'d like to continue.'**
  String get howdidyouliketogeneratelyrice;

  /// No description provided for @showad.
  ///
  /// In en, this message translates to:
  /// **'Watch Ad'**
  String get showad;

  /// No description provided for @upgradeTo.
  ///
  /// In en, this message translates to:
  /// **'Upgrade'**
  String get upgradeTo;

  /// No description provided for @cancel.
  ///
  /// In en, this message translates to:
  /// **'Cancel'**
  String get cancel;

  /// No description provided for @subscription.
  ///
  /// In en, this message translates to:
  /// **'Subscription'**
  String get subscription;

  /// No description provided for @somthingwentwrong.
  ///
  /// In en, this message translates to:
  /// **'Somthing went wrong'**
  String get somthingwentwrong;

  /// No description provided for @yourprogresswillbe.
  ///
  /// In en, this message translates to:
  /// **'Your progress will be lost. Are you sure you want to exit?'**
  String get yourprogresswillbe;

  /// No description provided for @exit.
  ///
  /// In en, this message translates to:
  /// **'Exit'**
  String get exit;

  /// No description provided for @incorrect.
  ///
  /// In en, this message translates to:
  /// **'Incorrect'**
  String get incorrect;

  /// No description provided for @loadingQuiz.
  ///
  /// In en, this message translates to:
  /// **'Loading Quiz...'**
  String get loadingQuiz;

  /// No description provided for @loadingTopic.
  ///
  /// In en, this message translates to:
  /// **' Topics...'**
  String get loadingTopic;

  /// No description provided for @loadingContent.
  ///
  /// In en, this message translates to:
  /// **'Loading Content...'**
  String get loadingContent;

  /// No description provided for @pleaseWait.
  ///
  /// In en, this message translates to:
  /// **'Please Wait...'**
  String get pleaseWait;

  /// No description provided for @retry.
  ///
  /// In en, this message translates to:
  /// **'Retry'**
  String get retry;

  /// No description provided for @iamtester.
  ///
  /// In en, this message translates to:
  /// **'I Am Tester'**
  String get iamtester;

  /// No description provided for @aiisthinking.
  ///
  /// In en, this message translates to:
  /// **'AI is thinking...'**
  String get aiisthinking;

  /// No description provided for @youhave.
  ///
  /// In en, this message translates to:
  /// **'You have'**
  String get youhave;

  /// No description provided for @freechat.
  ///
  /// In en, this message translates to:
  /// **'free chat'**
  String get freechat;

  /// No description provided for @nobookmarkyet.
  ///
  /// In en, this message translates to:
  /// **'No Bookmarks Yet'**
  String get nobookmarkyet;

  /// No description provided for @bookmarkdocuments.
  ///
  /// In en, this message translates to:
  /// **'Bookmark documents to access them quickly'**
  String get bookmarkdocuments;

  /// No description provided for @enteruserid.
  ///
  /// In en, this message translates to:
  /// **'Enter the user ID'**
  String get enteruserid;

  /// No description provided for @enterthepassword.
  ///
  /// In en, this message translates to:
  /// **'Enter the password'**
  String get enterthepassword;

  /// No description provided for @calculatingProgress.
  ///
  /// In en, this message translates to:
  /// **'Calculating your progress...'**
  String get calculatingProgress;

  /// No description provided for @myProgress.
  ///
  /// In en, this message translates to:
  /// **'My Progress'**
  String get myProgress;

  /// No description provided for @doneStatus.
  ///
  /// In en, this message translates to:
  /// **'DONE'**
  String get doneStatus;

  /// No description provided for @overallMastery.
  ///
  /// In en, this message translates to:
  /// **'Overall Mastery'**
  String get overallMastery;

  /// No description provided for @topicQuizzes.
  ///
  /// In en, this message translates to:
  /// **'Topic Quizzes'**
  String get topicQuizzes;

  /// No description provided for @levelQuizzes.
  ///
  /// In en, this message translates to:
  /// **'Level Quizzes'**
  String get levelQuizzes;

  /// No description provided for @noLevelsYet.
  ///
  /// In en, this message translates to:
  /// **'No levels yet'**
  String get noLevelsYet;

  /// No description provided for @avgBestScore.
  ///
  /// In en, this message translates to:
  /// **'Avg Best Score'**
  String get avgBestScore;

  /// No description provided for @passMark.
  ///
  /// In en, this message translates to:
  /// **'Pass mark: 70%'**
  String get passMark;

  /// No description provided for @quizAttempts.
  ///
  /// In en, this message translates to:
  /// **'Quiz Attempts'**
  String get quizAttempts;

  /// No description provided for @progressBreakdown.
  ///
  /// In en, this message translates to:
  /// **'Progress Breakdown'**
  String get progressBreakdown;

  /// No description provided for @liveSync.
  ///
  /// In en, this message translates to:
  /// **'LIVE SYNC'**
  String get liveSync;

  /// No description provided for @topicQuizzesWeight.
  ///
  /// In en, this message translates to:
  /// **'Topic Quizzes (60%)'**
  String get topicQuizzesWeight;

  /// No description provided for @levelQuizzesWeight.
  ///
  /// In en, this message translates to:
  /// **'Level Quizzes (40%)'**
  String get levelQuizzesWeight;

  /// No description provided for @noTopicsLoadedYet.
  ///
  /// In en, this message translates to:
  /// **'No Topics Loaded Yet'**
  String get noTopicsLoadedYet;

  /// No description provided for @pullDownSyncTopics.
  ///
  /// In en, this message translates to:
  /// **'Pull down to sync the latest topics from Firebase.'**
  String get pullDownSyncTopics;

  /// No description provided for @noLevelQuizzesYet.
  ///
  /// In en, this message translates to:
  /// **'No Level Quizzes Yet'**
  String get noLevelQuizzesYet;

  /// No description provided for @pullDownSyncLevels.
  ///
  /// In en, this message translates to:
  /// **'Pull down to check for newly uploaded level quizzes.'**
  String get pullDownSyncLevels;

  /// No description provided for @resetProgress.
  ///
  /// In en, this message translates to:
  /// **'Reset Progress'**
  String get resetProgress;

  /// No description provided for @resetAllProgressQuestion.
  ///
  /// In en, this message translates to:
  /// **'Reset All Progress?'**
  String get resetAllProgressQuestion;

  /// No description provided for @resetProgressWarning.
  ///
  /// In en, this message translates to:
  /// **'This will clear your saved topic quiz and level quiz scores on this device. This action cannot be undone.'**
  String get resetProgressWarning;

  /// No description provided for @reset.
  ///
  /// In en, this message translates to:
  /// **'Reset'**
  String get reset;
}

class _AppLocalizationsDelegate
    extends LocalizationsDelegate<AppLocalizations> {
  const _AppLocalizationsDelegate();

  @override
  Future<AppLocalizations> load(Locale locale) {
    return SynchronousFuture<AppLocalizations>(lookupAppLocalizations(locale));
  }

  @override
  bool isSupported(Locale locale) => <String>[
    'ar',
    'de',
    'en',
    'es',
    'fr',
    'hi',
    'it',
    'ja',
    'ko',
    'ms',
    'nl',
    'pa',
    'pt',
    'ru',
    'th',
    'tr',
    'vi',
    'zh',
  ].contains(locale.languageCode);

  @override
  bool shouldReload(_AppLocalizationsDelegate old) => false;
}

AppLocalizations lookupAppLocalizations(Locale locale) {
  // Lookup logic when only language code is specified.
  switch (locale.languageCode) {
    case 'ar':
      return AppLocalizationsAr();
    case 'de':
      return AppLocalizationsDe();
    case 'en':
      return AppLocalizationsEn();
    case 'es':
      return AppLocalizationsEs();
    case 'fr':
      return AppLocalizationsFr();
    case 'hi':
      return AppLocalizationsHi();
    case 'it':
      return AppLocalizationsIt();
    case 'ja':
      return AppLocalizationsJa();
    case 'ko':
      return AppLocalizationsKo();
    case 'ms':
      return AppLocalizationsMs();
    case 'nl':
      return AppLocalizationsNl();
    case 'pa':
      return AppLocalizationsPa();
    case 'pt':
      return AppLocalizationsPt();
    case 'ru':
      return AppLocalizationsRu();
    case 'th':
      return AppLocalizationsTh();
    case 'tr':
      return AppLocalizationsTr();
    case 'vi':
      return AppLocalizationsVi();
    case 'zh':
      return AppLocalizationsZh();
  }

  throw FlutterError(
    'AppLocalizations.delegate failed to load unsupported locale "$locale". This is likely '
    'an issue with the localizations generation tool. Please file an issue '
    'on GitHub with a reproducible sample app and the gen-l10n configuration '
    'that was used.',
  );
}
