import 'dart:async';

import 'package:flutter/foundation.dart';
import 'package:flutter/widgets.dart';
import 'package:flutter_localizations/flutter_localizations.dart';
import 'package:intl/intl.dart' as intl;

import 'app_localizations_en.dart';
import 'app_localizations_hi.dart';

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

  static AppLocalizations of(BuildContext context) {
    return Localizations.of<AppLocalizations>(context, AppLocalizations)!;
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
    Locale('en'),
    Locale('hi'),
  ];

  /// No description provided for @appName.
  ///
  /// In en, this message translates to:
  /// **'ExamGenius AI'**
  String get appName;

  /// No description provided for @appTagline.
  ///
  /// In en, this message translates to:
  /// **'Your Bridge to Government Success'**
  String get appTagline;

  /// No description provided for @skip.
  ///
  /// In en, this message translates to:
  /// **'Skip'**
  String get skip;

  /// No description provided for @next.
  ///
  /// In en, this message translates to:
  /// **'Next'**
  String get next;

  /// No description provided for @getStarted.
  ///
  /// In en, this message translates to:
  /// **'Get Started'**
  String get getStarted;

  /// No description provided for @chooseLanguage.
  ///
  /// In en, this message translates to:
  /// **'Choose your language'**
  String get chooseLanguage;

  /// No description provided for @chooseLanguageSubtitle.
  ///
  /// In en, this message translates to:
  /// **'You can change this anytime from your profile.'**
  String get chooseLanguageSubtitle;

  /// No description provided for @onboarding1Title.
  ///
  /// In en, this message translates to:
  /// **'AI-Powered Practice'**
  String get onboarding1Title;

  /// No description provided for @onboarding1Body.
  ///
  /// In en, this message translates to:
  /// **'Get exam-level questions instantly with the power of AI'**
  String get onboarding1Body;

  /// No description provided for @onboarding2Title.
  ///
  /// In en, this message translates to:
  /// **'Mock Tests'**
  String get onboarding2Title;

  /// No description provided for @onboarding2Body.
  ///
  /// In en, this message translates to:
  /// **'Full-length and topic-wise tests with real exam pattern'**
  String get onboarding2Body;

  /// No description provided for @onboarding3Title.
  ///
  /// In en, this message translates to:
  /// **'Performance Analytics'**
  String get onboarding3Title;

  /// No description provided for @onboarding3Body.
  ///
  /// In en, this message translates to:
  /// **'Track accuracy, find weak chapters and improve every day'**
  String get onboarding3Body;

  /// No description provided for @welcomeBack.
  ///
  /// In en, this message translates to:
  /// **'Welcome Back'**
  String get welcomeBack;

  /// No description provided for @loginSubtitle.
  ///
  /// In en, this message translates to:
  /// **'Login to continue your preparation'**
  String get loginSubtitle;

  /// No description provided for @mobileNumber.
  ///
  /// In en, this message translates to:
  /// **'Mobile Number'**
  String get mobileNumber;

  /// No description provided for @password.
  ///
  /// In en, this message translates to:
  /// **'Password'**
  String get password;

  /// No description provided for @forgotPassword.
  ///
  /// In en, this message translates to:
  /// **'Forgot Password?'**
  String get forgotPassword;

  /// No description provided for @login.
  ///
  /// In en, this message translates to:
  /// **'Login'**
  String get login;

  /// No description provided for @loginWithOtp.
  ///
  /// In en, this message translates to:
  /// **'Continue with OTP'**
  String get loginWithOtp;

  /// No description provided for @noAccount.
  ///
  /// In en, this message translates to:
  /// **'Don\'t have an account?'**
  String get noAccount;

  /// No description provided for @register.
  ///
  /// In en, this message translates to:
  /// **'Register'**
  String get register;

  /// No description provided for @createAccount.
  ///
  /// In en, this message translates to:
  /// **'Create account'**
  String get createAccount;

  /// No description provided for @registerSubtitle.
  ///
  /// In en, this message translates to:
  /// **'Start your journey to a government job'**
  String get registerSubtitle;

  /// No description provided for @fullName.
  ///
  /// In en, this message translates to:
  /// **'Full name'**
  String get fullName;

  /// No description provided for @email.
  ///
  /// In en, this message translates to:
  /// **'Email (optional)'**
  String get email;

  /// No description provided for @confirmPassword.
  ///
  /// In en, this message translates to:
  /// **'Confirm password'**
  String get confirmPassword;

  /// No description provided for @targetExam.
  ///
  /// In en, this message translates to:
  /// **'Target exam'**
  String get targetExam;

  /// No description provided for @alreadyHaveAccount.
  ///
  /// In en, this message translates to:
  /// **'Already have an account?'**
  String get alreadyHaveAccount;

  /// No description provided for @agreeTerms.
  ///
  /// In en, this message translates to:
  /// **'I agree to the Terms of Service and Privacy Policy'**
  String get agreeTerms;

  /// No description provided for @errorRequired.
  ///
  /// In en, this message translates to:
  /// **'This field is required'**
  String get errorRequired;

  /// No description provided for @errorMobile.
  ///
  /// In en, this message translates to:
  /// **'Enter a valid 10-digit Indian mobile number'**
  String get errorMobile;

  /// No description provided for @errorPassword.
  ///
  /// In en, this message translates to:
  /// **'Password must be at least 8 characters'**
  String get errorPassword;

  /// No description provided for @errorPasswordMatch.
  ///
  /// In en, this message translates to:
  /// **'Passwords do not match'**
  String get errorPasswordMatch;

  /// No description provided for @errorEmail.
  ///
  /// In en, this message translates to:
  /// **'Enter a valid email address'**
  String get errorEmail;

  /// No description provided for @errorName.
  ///
  /// In en, this message translates to:
  /// **'Enter your full name'**
  String get errorName;

  /// No description provided for @errorTerms.
  ///
  /// In en, this message translates to:
  /// **'Please accept the terms to continue'**
  String get errorTerms;

  /// No description provided for @errorGeneric.
  ///
  /// In en, this message translates to:
  /// **'Something went wrong. Please try again.'**
  String get errorGeneric;

  /// No description provided for @errorInvalidCredentials.
  ///
  /// In en, this message translates to:
  /// **'Invalid email/mobile or password'**
  String get errorInvalidCredentials;

  /// No description provided for @errorNetwork.
  ///
  /// In en, this message translates to:
  /// **'Cannot reach the ExamGenius server. Check your internet connection and try again.'**
  String get errorNetwork;

  /// No description provided for @errorMobileTaken.
  ///
  /// In en, this message translates to:
  /// **'This mobile number is already registered. Please log in.'**
  String get errorMobileTaken;

  /// No description provided for @errorEmailTaken.
  ///
  /// In en, this message translates to:
  /// **'This email is already registered. Please log in.'**
  String get errorEmailTaken;

  /// No description provided for @errorAiBusy.
  ///
  /// In en, this message translates to:
  /// **'AI is busy right now. Please try again in a minute.'**
  String get errorAiBusy;

  /// No description provided for @errorSessionExpired.
  ///
  /// In en, this message translates to:
  /// **'Your session expired. Please log in again.'**
  String get errorSessionExpired;

  /// No description provided for @proName.
  ///
  /// In en, this message translates to:
  /// **'ExamGenius Pro'**
  String get proName;

  /// No description provided for @proTagline.
  ///
  /// In en, this message translates to:
  /// **'Unlimited practice with AI explanations'**
  String get proTagline;

  /// No description provided for @planFree.
  ///
  /// In en, this message translates to:
  /// **'Free'**
  String get planFree;

  /// No description provided for @planPro.
  ///
  /// In en, this message translates to:
  /// **'Pro'**
  String get planPro;

  /// No description provided for @myPlan.
  ///
  /// In en, this message translates to:
  /// **'My Plan'**
  String get myPlan;

  /// No description provided for @seePlans.
  ///
  /// In en, this message translates to:
  /// **'See Pro plans'**
  String get seePlans;

  /// No description provided for @upgradeToPro.
  ///
  /// In en, this message translates to:
  /// **'Upgrade to Pro'**
  String get upgradeToPro;

  /// No description provided for @maybeLater.
  ///
  /// In en, this message translates to:
  /// **'Maybe later'**
  String get maybeLater;

  /// No description provided for @startTrial.
  ///
  /// In en, this message translates to:
  /// **'Start {days}-day free trial'**
  String startTrial(int days);

  /// No description provided for @trialStarted.
  ///
  /// In en, this message translates to:
  /// **'Your Pro trial has started. Enjoy unlimited practice!'**
  String get trialStarted;

  /// No description provided for @trialFailed.
  ///
  /// In en, this message translates to:
  /// **'Could not start the trial. Please try again.'**
  String get trialFailed;

  /// No description provided for @proUntil.
  ///
  /// In en, this message translates to:
  /// **'Pro until {date}'**
  String proUntil(String date);

  /// No description provided for @trialUntil.
  ///
  /// In en, this message translates to:
  /// **'Free trial until {date}'**
  String trialUntil(String date);

  /// No description provided for @freeSetsLeft.
  ///
  /// In en, this message translates to:
  /// **'{left} of {total} free sets left today'**
  String freeSetsLeft(int left, int total);

  /// No description provided for @perMonth.
  ///
  /// In en, this message translates to:
  /// **'₹{price}/month'**
  String perMonth(int price);

  /// No description provided for @planMonths.
  ///
  /// In en, this message translates to:
  /// **'{months, plural, =1{1 Month} other{{months} Months}}'**
  String planMonths(int months);

  /// No description provided for @priceInr.
  ///
  /// In en, this message translates to:
  /// **'₹{price}'**
  String priceInr(int price);

  /// No description provided for @savePercent.
  ///
  /// In en, this message translates to:
  /// **'Save {percent}%'**
  String savePercent(int percent);

  /// No description provided for @mostPopular.
  ///
  /// In en, this message translates to:
  /// **'Most Popular'**
  String get mostPopular;

  /// No description provided for @choosePlan.
  ///
  /// In en, this message translates to:
  /// **'Choose {plan}'**
  String choosePlan(String plan);

  /// No description provided for @paymentsComingSoon.
  ///
  /// In en, this message translates to:
  /// **'Online payment is coming soon. Start the free trial to use Pro now.'**
  String get paymentsComingSoon;

  /// No description provided for @featureCompare.
  ///
  /// In en, this message translates to:
  /// **'Free vs Pro'**
  String get featureCompare;

  /// No description provided for @featurePracticeSets.
  ///
  /// In en, this message translates to:
  /// **'Practice sets'**
  String get featurePracticeSets;

  /// No description provided for @featureFreeSets.
  ///
  /// In en, this message translates to:
  /// **'{count} per day'**
  String featureFreeSets(int count);

  /// No description provided for @featureUnlimited.
  ///
  /// In en, this message translates to:
  /// **'Unlimited'**
  String get featureUnlimited;

  /// No description provided for @featureQuestionsPerSet.
  ///
  /// In en, this message translates to:
  /// **'Questions per set'**
  String get featureQuestionsPerSet;

  /// No description provided for @featureUpTo.
  ///
  /// In en, this message translates to:
  /// **'Up to {count}'**
  String featureUpTo(int count);

  /// No description provided for @featureReview.
  ///
  /// In en, this message translates to:
  /// **'Scorecard & explanations'**
  String get featureReview;

  /// No description provided for @featureSaved.
  ///
  /// In en, this message translates to:
  /// **'Saved practice'**
  String get featureSaved;

  /// No description provided for @featureFreshAi.
  ///
  /// In en, this message translates to:
  /// **'Brand-new AI questions'**
  String get featureFreshAi;

  /// No description provided for @pricesIncludeGst.
  ///
  /// In en, this message translates to:
  /// **'Prices include GST. Cancel anytime.'**
  String get pricesIncludeGst;

  /// No description provided for @limitDailySetsTitle.
  ///
  /// In en, this message translates to:
  /// **'You have used today\'s free sets'**
  String get limitDailySetsTitle;

  /// No description provided for @limitDailySetsBody.
  ///
  /// In en, this message translates to:
  /// **'Free plan includes {max} practice sets per day. New sets unlock at midnight, or go Pro for unlimited practice.'**
  String limitDailySetsBody(int max);

  /// No description provided for @limitDailyQuestionsTitle.
  ///
  /// In en, this message translates to:
  /// **'Daily limit reached'**
  String get limitDailyQuestionsTitle;

  /// No description provided for @limitDailyQuestionsBody.
  ///
  /// In en, this message translates to:
  /// **'You have practised {max} questions today. Great work! More unlock at midnight.'**
  String limitDailyQuestionsBody(int max);

  /// No description provided for @limitSetSizeTitle.
  ///
  /// In en, this message translates to:
  /// **'Bigger sets are a Pro feature'**
  String get limitSetSizeTitle;

  /// No description provided for @limitSetSizeBody.
  ///
  /// In en, this message translates to:
  /// **'Free plan allows up to {max} questions per set. Go Pro for sets of up to 30.'**
  String limitSetSizeBody(int max);

  /// No description provided for @limitSavedTitle.
  ///
  /// In en, this message translates to:
  /// **'Saved practice is full'**
  String get limitSavedTitle;

  /// No description provided for @limitSavedBody.
  ///
  /// In en, this message translates to:
  /// **'Free plan keeps {max} saved sets. Delete one or go Pro for unlimited saved practice.'**
  String limitSavedBody(int max);

  /// No description provided for @limitFreshTitle.
  ///
  /// In en, this message translates to:
  /// **'Brand-new AI questions are Pro'**
  String get limitFreshTitle;

  /// No description provided for @limitFreshBody.
  ///
  /// In en, this message translates to:
  /// **'Free plan uses our question bank. Go Pro to get freshly generated AI questions every time.'**
  String get limitFreshBody;

  /// No description provided for @freshAiToggle.
  ///
  /// In en, this message translates to:
  /// **'Brand-new AI questions'**
  String get freshAiToggle;

  /// No description provided for @freshAiToggleHint.
  ///
  /// In en, this message translates to:
  /// **'Skip the question bank and generate new ones (Pro)'**
  String get freshAiToggleHint;

  /// No description provided for @proLocked.
  ///
  /// In en, this message translates to:
  /// **'Pro'**
  String get proLocked;

  /// No description provided for @createPractice.
  ///
  /// In en, this message translates to:
  /// **'Create Practice'**
  String get createPractice;

  /// No description provided for @changeExam.
  ///
  /// In en, this message translates to:
  /// **'Change exam'**
  String get changeExam;

  /// No description provided for @stepSubject.
  ///
  /// In en, this message translates to:
  /// **'Subject'**
  String get stepSubject;

  /// No description provided for @stepTopics.
  ///
  /// In en, this message translates to:
  /// **'Topics'**
  String get stepTopics;

  /// No description provided for @stepLevel.
  ///
  /// In en, this message translates to:
  /// **'Level'**
  String get stepLevel;

  /// No description provided for @stepQuestions.
  ///
  /// In en, this message translates to:
  /// **'Questions'**
  String get stepQuestions;

  /// No description provided for @selectedCount.
  ///
  /// In en, this message translates to:
  /// **'{count} selected'**
  String selectedCount(int count);

  /// No description provided for @subjectWithCount.
  ///
  /// In en, this message translates to:
  /// **'{name} ({count})'**
  String subjectWithCount(String name, int count);

  /// No description provided for @practiceSummary.
  ///
  /// In en, this message translates to:
  /// **'{subjects} · {topics, plural, =1{1 topic} other{{topics} topics}} · {level} · {count} Qs'**
  String practiceSummary(String subjects, int topics, String level, int count);

  /// No description provided for @selectAtLeastOneTopic.
  ///
  /// In en, this message translates to:
  /// **'Select at least 1 topic to start'**
  String get selectAtLeastOneTopic;

  /// No description provided for @quick10.
  ///
  /// In en, this message translates to:
  /// **'Quick 10'**
  String get quick10;

  /// No description provided for @quick10Hint.
  ///
  /// In en, this message translates to:
  /// **'Mixed from the whole exam'**
  String get quick10Hint;

  /// No description provided for @lastPractice.
  ///
  /// In en, this message translates to:
  /// **'Last practice'**
  String get lastPractice;

  /// No description provided for @lastPracticeHint.
  ///
  /// In en, this message translates to:
  /// **'Repeat your last setup'**
  String get lastPracticeHint;

  /// No description provided for @weakTopics.
  ///
  /// In en, this message translates to:
  /// **'Weak Topics'**
  String get weakTopics;

  /// No description provided for @weakTopicsHint.
  ///
  /// In en, this message translates to:
  /// **'Focus where you lose marks'**
  String get weakTopicsHint;

  /// No description provided for @noLastPractice.
  ///
  /// In en, this message translates to:
  /// **'No previous practice for this exam yet.'**
  String get noLastPractice;

  /// No description provided for @noWeakTopics.
  ///
  /// In en, this message translates to:
  /// **'Practise a few sets first. We will then find your weak topics.'**
  String get noWeakTopics;

  /// No description provided for @quickStart.
  ///
  /// In en, this message translates to:
  /// **'Quick start'**
  String get quickStart;

  /// No description provided for @orBuildYourOwn.
  ///
  /// In en, this message translates to:
  /// **'Or build your own'**
  String get orBuildYourOwn;

  /// No description provided for @retry.
  ///
  /// In en, this message translates to:
  /// **'Retry'**
  String get retry;

  /// No description provided for @comingSoon.
  ///
  /// In en, this message translates to:
  /// **'Coming soon'**
  String get comingSoon;

  /// No description provided for @comingSoonBody.
  ///
  /// In en, this message translates to:
  /// **'This feature is being built and will be available in the next update.'**
  String get comingSoonBody;

  /// No description provided for @greeting.
  ///
  /// In en, this message translates to:
  /// **'Hello, {name}'**
  String greeting(String name);

  /// No description provided for @preparingFor.
  ///
  /// In en, this message translates to:
  /// **'Preparing for {exam}'**
  String preparingFor(String exam);

  /// No description provided for @dailyGoal.
  ///
  /// In en, this message translates to:
  /// **'Today\'s goal'**
  String get dailyGoal;

  /// No description provided for @dailyGoalProgress.
  ///
  /// In en, this message translates to:
  /// **'{done} of {total} questions'**
  String dailyGoalProgress(int done, int total);

  /// No description provided for @streakDays.
  ///
  /// In en, this message translates to:
  /// **'{count} day streak'**
  String streakDays(int count);

  /// No description provided for @continuePreparation.
  ///
  /// In en, this message translates to:
  /// **'Continue preparation'**
  String get continuePreparation;

  /// No description provided for @resume.
  ///
  /// In en, this message translates to:
  /// **'Resume'**
  String get resume;

  /// No description provided for @aiGeneratorTitle.
  ///
  /// In en, this message translates to:
  /// **'AI Question Generator'**
  String get aiGeneratorTitle;

  /// No description provided for @aiGeneratorSubtitle.
  ///
  /// In en, this message translates to:
  /// **'Generate exam-level questions instantly'**
  String get aiGeneratorSubtitle;

  /// No description provided for @generateNow.
  ///
  /// In en, this message translates to:
  /// **'Generate Now'**
  String get generateNow;

  /// No description provided for @quickActions.
  ///
  /// In en, this message translates to:
  /// **'Quick actions'**
  String get quickActions;

  /// No description provided for @mockTests.
  ///
  /// In en, this message translates to:
  /// **'Mock Tests'**
  String get mockTests;

  /// No description provided for @dailyPractice.
  ///
  /// In en, this message translates to:
  /// **'Daily Practice'**
  String get dailyPractice;

  /// No description provided for @previousYear.
  ///
  /// In en, this message translates to:
  /// **'Previous Year Questions'**
  String get previousYear;

  /// No description provided for @analytics.
  ///
  /// In en, this message translates to:
  /// **'Analytics'**
  String get analytics;

  /// No description provided for @examCategories.
  ///
  /// In en, this message translates to:
  /// **'Exam categories'**
  String get examCategories;

  /// No description provided for @seeAll.
  ///
  /// In en, this message translates to:
  /// **'See all'**
  String get seeAll;

  /// No description provided for @railwayExams.
  ///
  /// In en, this message translates to:
  /// **'Railway Exams'**
  String get railwayExams;

  /// No description provided for @sscExams.
  ///
  /// In en, this message translates to:
  /// **'SSC Exams'**
  String get sscExams;

  /// No description provided for @bankingExams.
  ///
  /// In en, this message translates to:
  /// **'Banking Exams'**
  String get bankingExams;

  /// No description provided for @examsCount.
  ///
  /// In en, this message translates to:
  /// **'{count} exams'**
  String examsCount(int count);

  /// No description provided for @performance.
  ///
  /// In en, this message translates to:
  /// **'Performance'**
  String get performance;

  /// No description provided for @accuracy.
  ///
  /// In en, this message translates to:
  /// **'Accuracy'**
  String get accuracy;

  /// No description provided for @testsTaken.
  ///
  /// In en, this message translates to:
  /// **'Tests taken'**
  String get testsTaken;

  /// No description provided for @avgScore.
  ///
  /// In en, this message translates to:
  /// **'Avg score'**
  String get avgScore;

  /// No description provided for @recentResults.
  ///
  /// In en, this message translates to:
  /// **'Recent results'**
  String get recentResults;

  /// No description provided for @noResultsYet.
  ///
  /// In en, this message translates to:
  /// **'No tests attempted yet'**
  String get noResultsYet;

  /// No description provided for @noResultsBody.
  ///
  /// In en, this message translates to:
  /// **'Take your first mock test to see results here.'**
  String get noResultsBody;

  /// No description provided for @subscriptionFree.
  ///
  /// In en, this message translates to:
  /// **'Free plan'**
  String get subscriptionFree;

  /// No description provided for @subscriptionFreeBody.
  ///
  /// In en, this message translates to:
  /// **'{left} AI questions left today'**
  String subscriptionFreeBody(int left);

  /// No description provided for @upgrade.
  ///
  /// In en, this message translates to:
  /// **'Upgrade'**
  String get upgrade;

  /// No description provided for @navHome.
  ///
  /// In en, this message translates to:
  /// **'Home'**
  String get navHome;

  /// No description provided for @navSaved.
  ///
  /// In en, this message translates to:
  /// **'Library'**
  String get navSaved;

  /// No description provided for @navPractice.
  ///
  /// In en, this message translates to:
  /// **'Practice'**
  String get navPractice;

  /// No description provided for @navAnalytics.
  ///
  /// In en, this message translates to:
  /// **'Analytics'**
  String get navAnalytics;

  /// No description provided for @navProfile.
  ///
  /// In en, this message translates to:
  /// **'Profile'**
  String get navProfile;

  /// No description provided for @notifications.
  ///
  /// In en, this message translates to:
  /// **'Notifications'**
  String get notifications;

  /// No description provided for @profile.
  ///
  /// In en, this message translates to:
  /// **'Profile'**
  String get profile;

  /// No description provided for @language.
  ///
  /// In en, this message translates to:
  /// **'Language'**
  String get language;

  /// No description provided for @theme.
  ///
  /// In en, this message translates to:
  /// **'Theme'**
  String get theme;

  /// No description provided for @themeSystem.
  ///
  /// In en, this message translates to:
  /// **'System'**
  String get themeSystem;

  /// No description provided for @themeLight.
  ///
  /// In en, this message translates to:
  /// **'Light'**
  String get themeLight;

  /// No description provided for @themeDark.
  ///
  /// In en, this message translates to:
  /// **'Dark'**
  String get themeDark;

  /// No description provided for @logout.
  ///
  /// In en, this message translates to:
  /// **'Log out'**
  String get logout;

  /// No description provided for @english.
  ///
  /// In en, this message translates to:
  /// **'English'**
  String get english;

  /// No description provided for @hindi.
  ///
  /// In en, this message translates to:
  /// **'हिन्दी'**
  String get hindi;

  /// No description provided for @orDivider.
  ///
  /// In en, this message translates to:
  /// **'or'**
  String get orDivider;

  /// No description provided for @greetingSubtitle.
  ///
  /// In en, this message translates to:
  /// **'Let\'s prepare smart for your dream job!'**
  String get greetingSubtitle;

  /// No description provided for @bookmarks.
  ///
  /// In en, this message translates to:
  /// **'Bookmarks'**
  String get bookmarks;

  /// No description provided for @subscription.
  ///
  /// In en, this message translates to:
  /// **'Subscription'**
  String get subscription;

  /// No description provided for @changeLanguage.
  ///
  /// In en, this message translates to:
  /// **'Change language'**
  String get changeLanguage;

  /// No description provided for @aiPowered.
  ///
  /// In en, this message translates to:
  /// **'AI Powered'**
  String get aiPowered;

  /// No description provided for @startNow.
  ///
  /// In en, this message translates to:
  /// **'Start Now'**
  String get startNow;

  /// No description provided for @chooseYourExam.
  ///
  /// In en, this message translates to:
  /// **'Choose Your Exam'**
  String get chooseYourExam;

  /// No description provided for @viewAll.
  ///
  /// In en, this message translates to:
  /// **'View All'**
  String get viewAll;

  /// No description provided for @myProgress.
  ///
  /// In en, this message translates to:
  /// **'My Progress'**
  String get myProgress;

  /// No description provided for @prepProgressTitle.
  ///
  /// In en, this message translates to:
  /// **'Your Preparation Progress'**
  String get prepProgressTitle;

  /// No description provided for @prepProgressBody.
  ///
  /// In en, this message translates to:
  /// **'Keep going! You are doing great.'**
  String get prepProgressBody;

  /// No description provided for @recentTestResults.
  ///
  /// In en, this message translates to:
  /// **'Recent Test Results'**
  String get recentTestResults;

  /// No description provided for @questionsCount.
  ///
  /// In en, this message translates to:
  /// **'{count} Questions'**
  String questionsCount(int count);

  /// No description provided for @goPremium.
  ///
  /// In en, this message translates to:
  /// **'Go Premium'**
  String get goPremium;

  /// No description provided for @goPremiumBody.
  ///
  /// In en, this message translates to:
  /// **'Unlock unlimited AI questions, full mock tests & more'**
  String get goPremiumBody;

  /// No description provided for @upgradeNow.
  ///
  /// In en, this message translates to:
  /// **'Upgrade Now'**
  String get upgradeNow;

  /// No description provided for @menu.
  ///
  /// In en, this message translates to:
  /// **'Menu'**
  String get menu;

  /// No description provided for @selectExam.
  ///
  /// In en, this message translates to:
  /// **'Select exam'**
  String get selectExam;

  /// No description provided for @dailyPrepTitle.
  ///
  /// In en, this message translates to:
  /// **'Today\'s Preparation'**
  String get dailyPrepTitle;

  /// No description provided for @premiumActive.
  ///
  /// In en, this message translates to:
  /// **'Premium active'**
  String get premiumActive;

  /// No description provided for @premiumActiveBody.
  ///
  /// In en, this message translates to:
  /// **'Unlimited AI questions and full mock tests'**
  String get premiumActiveBody;

  /// No description provided for @selectedExam.
  ///
  /// In en, this message translates to:
  /// **'Selected exam'**
  String get selectedExam;

  /// No description provided for @goalComplete.
  ///
  /// In en, this message translates to:
  /// **'Goal complete! Great work.'**
  String get goalComplete;

  /// No description provided for @chooseExamPrompt.
  ///
  /// In en, this message translates to:
  /// **'Choose an exam and start your preparation'**
  String get chooseExamPrompt;

  /// No description provided for @generateQuestions.
  ///
  /// In en, this message translates to:
  /// **'Generate Questions'**
  String get generateQuestions;

  /// No description provided for @quickAccess.
  ///
  /// In en, this message translates to:
  /// **'Quick access'**
  String get quickAccess;

  /// No description provided for @selectExamBody.
  ///
  /// In en, this message translates to:
  /// **'Select the exam you are preparing for'**
  String get selectExamBody;

  /// No description provided for @currentTarget.
  ///
  /// In en, this message translates to:
  /// **'Current target'**
  String get currentTarget;

  /// No description provided for @syllabusTitle.
  ///
  /// In en, this message translates to:
  /// **'Syllabus'**
  String get syllabusTitle;

  /// No description provided for @selectTopics.
  ///
  /// In en, this message translates to:
  /// **'Select topics'**
  String get selectTopics;

  /// No description provided for @clear.
  ///
  /// In en, this message translates to:
  /// **'Clear'**
  String get clear;

  /// No description provided for @subjectsCount.
  ///
  /// In en, this message translates to:
  /// **'{count} subjects'**
  String subjectsCount(int count);

  /// No description provided for @topicsCount.
  ///
  /// In en, this message translates to:
  /// **'{count} topics'**
  String topicsCount(int count);

  /// No description provided for @topicsSelected.
  ///
  /// In en, this message translates to:
  /// **'{count} selected'**
  String topicsSelected(int count);

  /// No description provided for @difficultyLevel.
  ///
  /// In en, this message translates to:
  /// **'Difficulty level'**
  String get difficultyLevel;

  /// No description provided for @difficultyEasy.
  ///
  /// In en, this message translates to:
  /// **'Easy'**
  String get difficultyEasy;

  /// No description provided for @difficultyMedium.
  ///
  /// In en, this message translates to:
  /// **'Medium'**
  String get difficultyMedium;

  /// No description provided for @difficultyHard.
  ///
  /// In en, this message translates to:
  /// **'Hard'**
  String get difficultyHard;

  /// No description provided for @numberOfQuestions.
  ///
  /// In en, this message translates to:
  /// **'Number of questions'**
  String get numberOfQuestions;

  /// No description provided for @generatorIncomplete.
  ///
  /// In en, this message translates to:
  /// **'Select topics, difficulty and number of questions'**
  String get generatorIncomplete;

  /// No description provided for @generatedQuestionsTitle.
  ///
  /// In en, this message translates to:
  /// **'Practice Questions'**
  String get generatedQuestionsTitle;

  /// No description provided for @generatingQuestions.
  ///
  /// In en, this message translates to:
  /// **'AI is preparing exam-level questions…'**
  String get generatingQuestions;

  /// No description provided for @noQuestionsForSelection.
  ///
  /// In en, this message translates to:
  /// **'No questions available for this selection yet. Try another topic or level.'**
  String get noQuestionsForSelection;

  /// No description provided for @sampleQuestionsNote.
  ///
  /// In en, this message translates to:
  /// **'Preview mode: these are sample exam-level questions. Live AI generation starts once the ExamGenius server is connected.'**
  String get sampleQuestionsNote;

  /// No description provided for @fewerQuestionsNote.
  ///
  /// In en, this message translates to:
  /// **'{available} of {requested} questions available for this selection'**
  String fewerQuestionsNote(int available, int requested);

  /// No description provided for @scoreSoFar.
  ///
  /// In en, this message translates to:
  /// **'Score: {correct}/{attempted}'**
  String scoreSoFar(int correct, int attempted);

  /// No description provided for @questionNumber.
  ///
  /// In en, this message translates to:
  /// **'Q{number}'**
  String questionNumber(int number);

  /// No description provided for @correctAnswer.
  ///
  /// In en, this message translates to:
  /// **'Correct!'**
  String get correctAnswer;

  /// No description provided for @incorrectAnswer.
  ///
  /// In en, this message translates to:
  /// **'Incorrect'**
  String get incorrectAnswer;

  /// No description provided for @explanation.
  ///
  /// In en, this message translates to:
  /// **'Explanation'**
  String get explanation;

  /// No description provided for @greetingMorning.
  ///
  /// In en, this message translates to:
  /// **'Good Morning, {name}!'**
  String greetingMorning(String name);

  /// No description provided for @greetingAfternoon.
  ///
  /// In en, this message translates to:
  /// **'Good Afternoon, {name}!'**
  String greetingAfternoon(String name);

  /// No description provided for @greetingEvening.
  ///
  /// In en, this message translates to:
  /// **'Good Evening, {name}!'**
  String greetingEvening(String name);

  /// No description provided for @defaultStudentName.
  ///
  /// In en, this message translates to:
  /// **'Aspirant'**
  String get defaultStudentName;

  /// No description provided for @keepLearning.
  ///
  /// In en, this message translates to:
  /// **'Keep learning, keep improving!'**
  String get keepLearning;

  /// No description provided for @homeChooseExam.
  ///
  /// In en, this message translates to:
  /// **'Choose Your Exam'**
  String get homeChooseExam;

  /// No description provided for @railway.
  ///
  /// In en, this message translates to:
  /// **'Railway'**
  String get railway;

  /// No description provided for @ssc.
  ///
  /// In en, this message translates to:
  /// **'SSC'**
  String get ssc;

  /// No description provided for @banking.
  ///
  /// In en, this message translates to:
  /// **'Banking'**
  String get banking;

  /// No description provided for @mockTestsSub.
  ///
  /// In en, this message translates to:
  /// **'Full-length & Topic-wise'**
  String get mockTestsSub;

  /// No description provided for @dailyPracticeSub.
  ///
  /// In en, this message translates to:
  /// **'Small sets, big progress'**
  String get dailyPracticeSub;

  /// No description provided for @previousYearPapers.
  ///
  /// In en, this message translates to:
  /// **'Previous Year Papers'**
  String get previousYearPapers;

  /// No description provided for @previousYearSub.
  ///
  /// In en, this message translates to:
  /// **'Real Exam Questions (PYQs)'**
  String get previousYearSub;

  /// No description provided for @more.
  ///
  /// In en, this message translates to:
  /// **'More'**
  String get more;

  /// No description provided for @aiLabel.
  ///
  /// In en, this message translates to:
  /// **'AI'**
  String get aiLabel;

  /// No description provided for @doneButton.
  ///
  /// In en, this message translates to:
  /// **'Done'**
  String get doneButton;

  /// No description provided for @singleSelection.
  ///
  /// In en, this message translates to:
  /// **'Single'**
  String get singleSelection;

  /// No description provided for @multipleSelection.
  ///
  /// In en, this message translates to:
  /// **'Multiple'**
  String get multipleSelection;

  /// No description provided for @selectionType.
  ///
  /// In en, this message translates to:
  /// **'Selection type'**
  String get selectionType;

  /// No description provided for @singleSelectionHint.
  ///
  /// In en, this message translates to:
  /// **'Choose one topic'**
  String get singleSelectionHint;

  /// No description provided for @multipleSelectionHint.
  ///
  /// In en, this message translates to:
  /// **'Choose one or more topics'**
  String get multipleSelectionHint;

  /// No description provided for @selectAll.
  ///
  /// In en, this message translates to:
  /// **'Select all'**
  String get selectAll;

  /// No description provided for @emailOrMobile.
  ///
  /// In en, this message translates to:
  /// **'Email or Mobile Number'**
  String get emailOrMobile;

  /// No description provided for @errorEmailOrMobile.
  ///
  /// In en, this message translates to:
  /// **'Enter a valid email or 10-digit mobile number'**
  String get errorEmailOrMobile;

  /// No description provided for @rememberMe.
  ///
  /// In en, this message translates to:
  /// **'Remember Me'**
  String get rememberMe;

  /// No description provided for @showPassword.
  ///
  /// In en, this message translates to:
  /// **'Show password'**
  String get showPassword;

  /// No description provided for @hidePassword.
  ///
  /// In en, this message translates to:
  /// **'Hide password'**
  String get hidePassword;

  /// No description provided for @loginHeadlinePrepare.
  ///
  /// In en, this message translates to:
  /// **'Prepare'**
  String get loginHeadlinePrepare;

  /// No description provided for @loginHeadlineSmarter.
  ///
  /// In en, this message translates to:
  /// **'smarter.'**
  String get loginHeadlineSmarter;

  /// No description provided for @loginHeadlineAchieve.
  ///
  /// In en, this message translates to:
  /// **'Achieve'**
  String get loginHeadlineAchieve;

  /// No description provided for @loginHeadlineMore.
  ///
  /// In en, this message translates to:
  /// **'more.'**
  String get loginHeadlineMore;

  /// No description provided for @loginTagline.
  ///
  /// In en, this message translates to:
  /// **'Your Railway, SSC & Banking preparation starts here.'**
  String get loginTagline;

  /// No description provided for @signUp.
  ///
  /// In en, this message translates to:
  /// **'Sign Up'**
  String get signUp;

  /// No description provided for @continueWithMobileOtp.
  ///
  /// In en, this message translates to:
  /// **'Continue with Mobile OTP'**
  String get continueWithMobileOtp;

  /// No description provided for @forgotTitle.
  ///
  /// In en, this message translates to:
  /// **'Forgot Password?'**
  String get forgotTitle;

  /// No description provided for @forgotSubtitle.
  ///
  /// In en, this message translates to:
  /// **'Enter your registered email or mobile number. We will send you a reset link or OTP.'**
  String get forgotSubtitle;

  /// No description provided for @sendResetLink.
  ///
  /// In en, this message translates to:
  /// **'Send Reset Link'**
  String get sendResetLink;

  /// No description provided for @rememberPassword.
  ///
  /// In en, this message translates to:
  /// **'Remember your password?'**
  String get rememberPassword;

  /// No description provided for @resetSentTitle.
  ///
  /// In en, this message translates to:
  /// **'Check your inbox'**
  String get resetSentTitle;

  /// No description provided for @resetSentBody.
  ///
  /// In en, this message translates to:
  /// **'We have sent password reset instructions to {target}'**
  String resetSentBody(String target);

  /// No description provided for @backToLogin.
  ///
  /// In en, this message translates to:
  /// **'Back to Login'**
  String get backToLogin;

  /// No description provided for @didntReceive.
  ///
  /// In en, this message translates to:
  /// **'Didn\'t receive it?'**
  String get didntReceive;

  /// No description provided for @resend.
  ///
  /// In en, this message translates to:
  /// **'Resend'**
  String get resend;

  /// No description provided for @resetSecureNote.
  ///
  /// In en, this message translates to:
  /// **'For your security, the link expires in 15 minutes.'**
  String get resetSecureNote;

  /// No description provided for @questionOfTotal.
  ///
  /// In en, this message translates to:
  /// **'Question {current} of {total}'**
  String questionOfTotal(int current, int total);

  /// No description provided for @answeredOfTotal.
  ///
  /// In en, this message translates to:
  /// **'{answered}/{total} answered'**
  String answeredOfTotal(int answered, int total);

  /// No description provided for @previousQuestion.
  ///
  /// In en, this message translates to:
  /// **'Previous'**
  String get previousQuestion;

  /// No description provided for @nextQuestion.
  ///
  /// In en, this message translates to:
  /// **'Next'**
  String get nextQuestion;

  /// No description provided for @clearAnswer.
  ///
  /// In en, this message translates to:
  /// **'Clear Answer'**
  String get clearAnswer;

  /// No description provided for @questionPalette.
  ///
  /// In en, this message translates to:
  /// **'Question Palette'**
  String get questionPalette;

  /// No description provided for @paletteAnswered.
  ///
  /// In en, this message translates to:
  /// **'Answered'**
  String get paletteAnswered;

  /// No description provided for @paletteNotAnswered.
  ///
  /// In en, this message translates to:
  /// **'Not Answered'**
  String get paletteNotAnswered;

  /// No description provided for @paletteCurrent.
  ///
  /// In en, this message translates to:
  /// **'Current'**
  String get paletteCurrent;

  /// No description provided for @submitTest.
  ///
  /// In en, this message translates to:
  /// **'Submit Test'**
  String get submitTest;

  /// No description provided for @answerAllToSubmit.
  ///
  /// In en, this message translates to:
  /// **'Answer all questions to enable Submit ({left} left)'**
  String answerAllToSubmit(int left);

  /// No description provided for @allAnsweredReady.
  ///
  /// In en, this message translates to:
  /// **'All questions answered. You can submit now.'**
  String get allAnsweredReady;

  /// No description provided for @timeLeftLabel.
  ///
  /// In en, this message translates to:
  /// **'Time left {time}'**
  String timeLeftLabel(String time);

  /// No description provided for @timeUpSubmitting.
  ///
  /// In en, this message translates to:
  /// **'Time is up! Submitting your test…'**
  String get timeUpSubmitting;

  /// No description provided for @leaveTestTitle.
  ///
  /// In en, this message translates to:
  /// **'Leave this test?'**
  String get leaveTestTitle;

  /// No description provided for @leaveTestBody.
  ///
  /// In en, this message translates to:
  /// **'Your answers will not be saved.'**
  String get leaveTestBody;

  /// No description provided for @leaveTest.
  ///
  /// In en, this message translates to:
  /// **'Leave'**
  String get leaveTest;

  /// No description provided for @continueTest.
  ///
  /// In en, this message translates to:
  /// **'Continue Test'**
  String get continueTest;

  /// No description provided for @selectOptionHint.
  ///
  /// In en, this message translates to:
  /// **'Select one option'**
  String get selectOptionHint;

  /// No description provided for @submitConfirmTitle.
  ///
  /// In en, this message translates to:
  /// **'Submit Test'**
  String get submitConfirmTitle;

  /// No description provided for @submitConfirmBody.
  ///
  /// In en, this message translates to:
  /// **'Are you sure you want to submit your test?'**
  String get submitConfirmBody;

  /// No description provided for @totalQuestions.
  ///
  /// In en, this message translates to:
  /// **'Total Questions'**
  String get totalQuestions;

  /// No description provided for @answeredQuestions.
  ///
  /// In en, this message translates to:
  /// **'Answered'**
  String get answeredQuestions;

  /// No description provided for @unansweredQuestions.
  ///
  /// In en, this message translates to:
  /// **'Unanswered'**
  String get unansweredQuestions;

  /// No description provided for @timeRemaining.
  ///
  /// In en, this message translates to:
  /// **'Time Remaining'**
  String get timeRemaining;

  /// No description provided for @submitWarningUnanswered.
  ///
  /// In en, this message translates to:
  /// **'Unanswered questions get 0 marks.'**
  String get submitWarningUnanswered;

  /// No description provided for @submitNoChanges.
  ///
  /// In en, this message translates to:
  /// **'You cannot change answers after submitting.'**
  String get submitNoChanges;

  /// No description provided for @cancel.
  ///
  /// In en, this message translates to:
  /// **'Cancel'**
  String get cancel;

  /// No description provided for @submittingTest.
  ///
  /// In en, this message translates to:
  /// **'Submitting your test…'**
  String get submittingTest;

  /// No description provided for @submitFailed.
  ///
  /// In en, this message translates to:
  /// **'Could not submit your test. Check your connection and try again.'**
  String get submitFailed;

  /// No description provided for @testCompleted.
  ///
  /// In en, this message translates to:
  /// **'Test Completed'**
  String get testCompleted;

  /// No description provided for @finalScore.
  ///
  /// In en, this message translates to:
  /// **'Final Score'**
  String get finalScore;

  /// No description provided for @correctAnswers.
  ///
  /// In en, this message translates to:
  /// **'Correct'**
  String get correctAnswers;

  /// No description provided for @incorrectAnswers.
  ///
  /// In en, this message translates to:
  /// **'Incorrect'**
  String get incorrectAnswers;

  /// No description provided for @backToDashboard.
  ///
  /// In en, this message translates to:
  /// **'Back to Dashboard'**
  String get backToDashboard;

  /// No description provided for @autoSubmittedNote.
  ///
  /// In en, this message translates to:
  /// **'Time ran out, so your test was submitted automatically.'**
  String get autoSubmittedNote;

  /// No description provided for @congratulations.
  ///
  /// In en, this message translates to:
  /// **'Congratulations!'**
  String get congratulations;

  /// No description provided for @completedOn.
  ///
  /// In en, this message translates to:
  /// **'Completed on {date}'**
  String completedOn(String date);

  /// No description provided for @unattempted.
  ///
  /// In en, this message translates to:
  /// **'Unattempted'**
  String get unattempted;

  /// No description provided for @accuracyLabel.
  ///
  /// In en, this message translates to:
  /// **'Accuracy'**
  String get accuracyLabel;

  /// No description provided for @scoreOutOf.
  ///
  /// In en, this message translates to:
  /// **'out of {max}'**
  String scoreOutOf(String max);

  /// No description provided for @markingScheme.
  ///
  /// In en, this message translates to:
  /// **'+1 correct · −0.25 incorrect · 0 unattempted'**
  String get markingScheme;

  /// No description provided for @answerBreakdown.
  ///
  /// In en, this message translates to:
  /// **'Correct vs Incorrect'**
  String get answerBreakdown;

  /// No description provided for @timeTaken.
  ///
  /// In en, this message translates to:
  /// **'Time Taken'**
  String get timeTaken;

  /// No description provided for @avgPerQuestion.
  ///
  /// In en, this message translates to:
  /// **'Avg per Question'**
  String get avgPerQuestion;

  /// No description provided for @performanceAnalysis.
  ///
  /// In en, this message translates to:
  /// **'Performance Analysis'**
  String get performanceAnalysis;

  /// No description provided for @strongTopics.
  ///
  /// In en, this message translates to:
  /// **'Strong Topics'**
  String get strongTopics;

  /// No description provided for @quickWeakTopics.
  ///
  /// In en, this message translates to:
  /// **'Weak topics'**
  String get quickWeakTopics;

  /// No description provided for @noneYet.
  ///
  /// In en, this message translates to:
  /// **'None yet'**
  String get noneYet;

  /// No description provided for @topicWiseAccuracy.
  ///
  /// In en, this message translates to:
  /// **'Topic-wise Accuracy'**
  String get topicWiseAccuracy;

  /// No description provided for @topicScore.
  ///
  /// In en, this message translates to:
  /// **'{correct}/{total} correct'**
  String topicScore(int correct, int total);

  /// No description provided for @recommendedPractice.
  ///
  /// In en, this message translates to:
  /// **'Recommended Practice'**
  String get recommendedPractice;

  /// No description provided for @recommendRevise.
  ///
  /// In en, this message translates to:
  /// **'Revise {topic}: you got {correct} of {total} right. Practise it again at the same level.'**
  String recommendRevise(String topic, int correct, int total);

  /// No description provided for @recommendNextLevel.
  ///
  /// In en, this message translates to:
  /// **'Great work! Try the next difficulty level to keep improving.'**
  String get recommendNextLevel;

  /// No description provided for @recommendKeepGoing.
  ///
  /// In en, this message translates to:
  /// **'Good effort! Review the explanations and practise your mistakes once more.'**
  String get recommendKeepGoing;

  /// No description provided for @reviewAnswers.
  ///
  /// In en, this message translates to:
  /// **'Review Answers'**
  String get reviewAnswers;

  /// No description provided for @savePractice.
  ///
  /// In en, this message translates to:
  /// **'Save Practice'**
  String get savePractice;

  /// No description provided for @retryWrong.
  ///
  /// In en, this message translates to:
  /// **'Retry Wrong Questions'**
  String get retryWrong;

  /// No description provided for @reviewTitle.
  ///
  /// In en, this message translates to:
  /// **'Answer Review'**
  String get reviewTitle;

  /// No description provided for @filterAll.
  ///
  /// In en, this message translates to:
  /// **'All'**
  String get filterAll;

  /// No description provided for @filterWithCount.
  ///
  /// In en, this message translates to:
  /// **'{label} ({count})'**
  String filterWithCount(String label, int count);

  /// No description provided for @yourAnswer.
  ///
  /// In en, this message translates to:
  /// **'Your answer'**
  String get yourAnswer;

  /// No description provided for @correctAnswerLabel.
  ///
  /// In en, this message translates to:
  /// **'Correct answer'**
  String get correctAnswerLabel;

  /// No description provided for @notAnswered.
  ///
  /// In en, this message translates to:
  /// **'Not answered'**
  String get notAnswered;

  /// No description provided for @statusCorrect.
  ///
  /// In en, this message translates to:
  /// **'Correct'**
  String get statusCorrect;

  /// No description provided for @statusIncorrect.
  ///
  /// In en, this message translates to:
  /// **'Incorrect'**
  String get statusIncorrect;

  /// No description provided for @statusUnattempted.
  ///
  /// In en, this message translates to:
  /// **'Unattempted'**
  String get statusUnattempted;

  /// No description provided for @whyCorrect.
  ///
  /// In en, this message translates to:
  /// **'Why this is correct'**
  String get whyCorrect;

  /// No description provided for @whyWrong.
  ///
  /// In en, this message translates to:
  /// **'Why your answer was wrong'**
  String get whyWrong;

  /// No description provided for @wrongChoiceNote.
  ///
  /// In en, this message translates to:
  /// **'You chose {yours}, but the correct answer is {correct}.'**
  String wrongChoiceNote(String yours, String correct);

  /// No description provided for @unattemptedNote.
  ///
  /// In en, this message translates to:
  /// **'You skipped this question. The correct answer is {correct}.'**
  String unattemptedNote(String correct);

  /// No description provided for @explanationTitle.
  ///
  /// In en, this message translates to:
  /// **'Explanation'**
  String get explanationTitle;

  /// No description provided for @stepByStep.
  ///
  /// In en, this message translates to:
  /// **'Step-by-step Solution'**
  String get stepByStep;

  /// No description provided for @formulaTitle.
  ///
  /// In en, this message translates to:
  /// **'Formula'**
  String get formulaTitle;

  /// No description provided for @conceptTitle.
  ///
  /// In en, this message translates to:
  /// **'Short Concept'**
  String get conceptTitle;

  /// No description provided for @tipTitle.
  ///
  /// In en, this message translates to:
  /// **'Learning Tip'**
  String get tipTitle;

  /// No description provided for @stepLabel.
  ///
  /// In en, this message translates to:
  /// **'Step {n}'**
  String stepLabel(int n);

  /// No description provided for @noReviewItems.
  ///
  /// In en, this message translates to:
  /// **'No questions in this filter.'**
  String get noReviewItems;

  /// No description provided for @optionCorrectLabel.
  ///
  /// In en, this message translates to:
  /// **'Option {letter}, correct answer: {text}'**
  String optionCorrectLabel(String letter, String text);

  /// No description provided for @optionWrongLabel.
  ///
  /// In en, this message translates to:
  /// **'Option {letter}, your wrong answer: {text}'**
  String optionWrongLabel(String letter, String text);

  /// No description provided for @noWrongToRetry.
  ///
  /// In en, this message translates to:
  /// **'No wrong answers to retry. Great job!'**
  String get noWrongToRetry;

  /// No description provided for @savingPractice.
  ///
  /// In en, this message translates to:
  /// **'Saving…'**
  String get savingPractice;

  /// No description provided for @practiceSaved.
  ///
  /// In en, this message translates to:
  /// **'Saved to My Practice'**
  String get practiceSaved;

  /// No description provided for @saveSuccess.
  ///
  /// In en, this message translates to:
  /// **'Practice saved with all questions, answers, explanations and your scorecard.'**
  String get saveSuccess;

  /// No description provided for @saveFailed.
  ///
  /// In en, this message translates to:
  /// **'Could not save your practice. Check your connection and try again.'**
  String get saveFailed;

  /// No description provided for @mySavedPractice.
  ///
  /// In en, this message translates to:
  /// **'My Saved Practice'**
  String get mySavedPractice;

  /// No description provided for @viewAction.
  ///
  /// In en, this message translates to:
  /// **'View'**
  String get viewAction;

  /// No description provided for @savedEmptyTitle.
  ///
  /// In en, this message translates to:
  /// **'Your Library is empty'**
  String get savedEmptyTitle;

  /// No description provided for @savedEmptyBody.
  ///
  /// In en, this message translates to:
  /// **'After a test, tap Save Practice on the scorecard to keep it here for revision.'**
  String get savedEmptyBody;

  /// No description provided for @savedOn.
  ///
  /// In en, this message translates to:
  /// **'Saved {date}'**
  String savedOn(String date);

  /// No description provided for @questionsShort.
  ///
  /// In en, this message translates to:
  /// **'{count} Qs'**
  String questionsShort(int count);

  /// No description provided for @reviewPractice.
  ///
  /// In en, this message translates to:
  /// **'Review'**
  String get reviewPractice;

  /// No description provided for @practiceAgain.
  ///
  /// In en, this message translates to:
  /// **'Practice Again'**
  String get practiceAgain;

  /// No description provided for @retryWrongShort.
  ///
  /// In en, this message translates to:
  /// **'Retry Wrong'**
  String get retryWrongShort;

  /// No description provided for @deletePractice.
  ///
  /// In en, this message translates to:
  /// **'Delete'**
  String get deletePractice;

  /// No description provided for @deletePracticeTitle.
  ///
  /// In en, this message translates to:
  /// **'Delete this practice?'**
  String get deletePracticeTitle;

  /// No description provided for @deletePracticeBody.
  ///
  /// In en, this message translates to:
  /// **'This practice set, its attempt history, bookmarks and notes will be permanently removed.'**
  String get deletePracticeBody;

  /// No description provided for @practiceDeleted.
  ///
  /// In en, this message translates to:
  /// **'Practice deleted.'**
  String get practiceDeleted;

  /// No description provided for @deleteFailed.
  ///
  /// In en, this message translates to:
  /// **'Could not delete. Check your connection and try again.'**
  String get deleteFailed;

  /// No description provided for @scoreLabel.
  ///
  /// In en, this message translates to:
  /// **'Score'**
  String get scoreLabel;

  /// No description provided for @moreActions.
  ///
  /// In en, this message translates to:
  /// **'More actions'**
  String get moreActions;

  /// No description provided for @accuracyChartLabel.
  ///
  /// In en, this message translates to:
  /// **'Accuracy {percent}'**
  String accuracyChartLabel(String percent);

  /// No description provided for @optionLabel.
  ///
  /// In en, this message translates to:
  /// **'Option {letter}: {text}'**
  String optionLabel(String letter, String text);

  /// No description provided for @orUpper.
  ///
  /// In en, this message translates to:
  /// **'OR'**
  String get orUpper;

  /// No description provided for @myLibrary.
  ///
  /// In en, this message translates to:
  /// **'My Learning Library'**
  String get myLibrary;

  /// No description provided for @libraryStatSets.
  ///
  /// In en, this message translates to:
  /// **'Practice sets'**
  String get libraryStatSets;

  /// No description provided for @libraryStatQuestions.
  ///
  /// In en, this message translates to:
  /// **'Questions'**
  String get libraryStatQuestions;

  /// No description provided for @libraryStatNotes.
  ///
  /// In en, this message translates to:
  /// **'Notes'**
  String get libraryStatNotes;

  /// No description provided for @libraryCategories.
  ///
  /// In en, this message translates to:
  /// **'Your libraries'**
  String get libraryCategories;

  /// No description provided for @librarySetsCount.
  ///
  /// In en, this message translates to:
  /// **'{count, plural, =0{No sets yet} =1{1 set} other{{count} sets}}'**
  String librarySetsCount(int count);

  /// No description provided for @recentPracticeSets.
  ///
  /// In en, this message translates to:
  /// **'Recently generated'**
  String get recentPracticeSets;

  /// No description provided for @libraryEmptyTitle.
  ///
  /// In en, this message translates to:
  /// **'Your Library is empty'**
  String get libraryEmptyTitle;

  /// No description provided for @libraryEmptyBody.
  ///
  /// In en, this message translates to:
  /// **'Every practice set you generate is saved here automatically, with its questions, answers and explanations.'**
  String get libraryEmptyBody;

  /// No description provided for @categoryLibraryTitle.
  ///
  /// In en, this message translates to:
  /// **'{category} Library'**
  String categoryLibraryTitle(String category);

  /// No description provided for @categoryEmptyTitle.
  ///
  /// In en, this message translates to:
  /// **'No {category} practice yet'**
  String categoryEmptyTitle(String category);

  /// No description provided for @categoryEmptyBody.
  ///
  /// In en, this message translates to:
  /// **'Generate a practice set for an exam in this category and it will appear here.'**
  String get categoryEmptyBody;

  /// No description provided for @noMatchingSets.
  ///
  /// In en, this message translates to:
  /// **'No practice sets match these filters'**
  String get noMatchingSets;

  /// No description provided for @clearFilters.
  ///
  /// In en, this message translates to:
  /// **'Clear filters'**
  String get clearFilters;

  /// No description provided for @searchSetsHint.
  ///
  /// In en, this message translates to:
  /// **'Search exam, subject or topic'**
  String get searchSetsHint;

  /// No description provided for @filterExam.
  ///
  /// In en, this message translates to:
  /// **'Exam'**
  String get filterExam;

  /// No description provided for @filterSubject.
  ///
  /// In en, this message translates to:
  /// **'Subject'**
  String get filterSubject;

  /// No description provided for @filterTopic.
  ///
  /// In en, this message translates to:
  /// **'Topic'**
  String get filterTopic;

  /// No description provided for @filterDifficulty.
  ///
  /// In en, this message translates to:
  /// **'Difficulty'**
  String get filterDifficulty;

  /// No description provided for @filterLanguage.
  ///
  /// In en, this message translates to:
  /// **'Language'**
  String get filterLanguage;

  /// No description provided for @filterDate.
  ///
  /// In en, this message translates to:
  /// **'Date'**
  String get filterDate;

  /// No description provided for @filterAny.
  ///
  /// In en, this message translates to:
  /// **'All'**
  String get filterAny;

  /// No description provided for @sortLatest.
  ///
  /// In en, this message translates to:
  /// **'Latest first'**
  String get sortLatest;

  /// No description provided for @sortOldest.
  ///
  /// In en, this message translates to:
  /// **'Oldest first'**
  String get sortOldest;

  /// No description provided for @dateLast7.
  ///
  /// In en, this message translates to:
  /// **'Last 7 days'**
  String get dateLast7;

  /// No description provided for @dateLast30.
  ///
  /// In en, this message translates to:
  /// **'Last 30 days'**
  String get dateLast30;

  /// No description provided for @dateCustom.
  ///
  /// In en, this message translates to:
  /// **'Choose dates…'**
  String get dateCustom;

  /// No description provided for @dateAny.
  ///
  /// In en, this message translates to:
  /// **'Any time'**
  String get dateAny;

  /// No description provided for @notAttempted.
  ///
  /// In en, this message translates to:
  /// **'Not attempted'**
  String get notAttempted;

  /// No description provided for @attemptsCount.
  ///
  /// In en, this message translates to:
  /// **'{count, plural, =1{1 attempt} other{{count} attempts}}'**
  String attemptsCount(int count);

  /// No description provided for @latestScore.
  ///
  /// In en, this message translates to:
  /// **'Latest score'**
  String get latestScore;

  /// No description provided for @viewHistory.
  ///
  /// In en, this message translates to:
  /// **'History'**
  String get viewHistory;

  /// No description provided for @attemptFirstToReview.
  ///
  /// In en, this message translates to:
  /// **'Attempt this set first — answers and explanations unlock after you submit.'**
  String get attemptFirstToReview;

  /// No description provided for @loadMore.
  ///
  /// In en, this message translates to:
  /// **'Load more'**
  String get loadMore;

  /// No description provided for @savedToLibrary.
  ///
  /// In en, this message translates to:
  /// **'Saved to your Library automatically'**
  String get savedToLibrary;

  /// No description provided for @openLibrary.
  ///
  /// In en, this message translates to:
  /// **'Open Library'**
  String get openLibrary;

  /// No description provided for @openingPractice.
  ///
  /// In en, this message translates to:
  /// **'Opening practice…'**
  String get openingPractice;

  /// No description provided for @aiStudyNotes.
  ///
  /// In en, this message translates to:
  /// **'AI Study Notes'**
  String get aiStudyNotes;

  /// No description provided for @aiStudyNotesSub.
  ///
  /// In en, this message translates to:
  /// **'Detailed Notes with Examples'**
  String get aiStudyNotesSub;

  /// No description provided for @notesChooseCategory.
  ///
  /// In en, this message translates to:
  /// **'Choose a category'**
  String get notesChooseCategory;

  /// No description provided for @notesChooseCategoryBody.
  ///
  /// In en, this message translates to:
  /// **'Pick your exam category, then an exam and a topic to study.'**
  String get notesChooseCategoryBody;

  /// No description provided for @notesChooseTopic.
  ///
  /// In en, this message translates to:
  /// **'Choose a topic'**
  String get notesChooseTopic;

  /// No description provided for @notesChooseTopicBody.
  ///
  /// In en, this message translates to:
  /// **'Pick one topic from the {exam} syllabus to create notes.'**
  String notesChooseTopicBody(String exam);

  /// No description provided for @createNotesTitle.
  ///
  /// In en, this message translates to:
  /// **'Create Notes'**
  String get createNotesTitle;

  /// No description provided for @notesExam.
  ///
  /// In en, this message translates to:
  /// **'Exam'**
  String get notesExam;

  /// No description provided for @notesSubject.
  ///
  /// In en, this message translates to:
  /// **'Subject'**
  String get notesSubject;

  /// No description provided for @notesTopic.
  ///
  /// In en, this message translates to:
  /// **'Topic'**
  String get notesTopic;

  /// No description provided for @notesLevel.
  ///
  /// In en, this message translates to:
  /// **'Explanation level'**
  String get notesLevel;

  /// No description provided for @noteLevelBasic.
  ///
  /// In en, this message translates to:
  /// **'Basic'**
  String get noteLevelBasic;

  /// No description provided for @noteLevelExam.
  ///
  /// In en, this message translates to:
  /// **'Exam Standard'**
  String get noteLevelExam;

  /// No description provided for @noteLevelAdvanced.
  ///
  /// In en, this message translates to:
  /// **'Advanced'**
  String get noteLevelAdvanced;

  /// No description provided for @notesSections.
  ///
  /// In en, this message translates to:
  /// **'Include in your notes'**
  String get notesSections;

  /// No description provided for @notesSectionsReset.
  ///
  /// In en, this message translates to:
  /// **'Reset'**
  String get notesSectionsReset;

  /// No description provided for @secExplanation.
  ///
  /// In en, this message translates to:
  /// **'Detailed concept explanation'**
  String get secExplanation;

  /// No description provided for @secDefinitions.
  ///
  /// In en, this message translates to:
  /// **'Definitions'**
  String get secDefinitions;

  /// No description provided for @secExamples.
  ///
  /// In en, this message translates to:
  /// **'Real-life examples'**
  String get secExamples;

  /// No description provided for @secStepByStep.
  ///
  /// In en, this message translates to:
  /// **'Step-by-step explanations'**
  String get secStepByStep;

  /// No description provided for @secDiagrams.
  ///
  /// In en, this message translates to:
  /// **'Diagrams & flowcharts'**
  String get secDiagrams;

  /// No description provided for @secGraphs.
  ///
  /// In en, this message translates to:
  /// **'Graphs (where useful)'**
  String get secGraphs;

  /// No description provided for @secFormulas.
  ///
  /// In en, this message translates to:
  /// **'Formulas & tables'**
  String get secFormulas;

  /// No description provided for @secTips.
  ///
  /// In en, this message translates to:
  /// **'Exam tips & tricks'**
  String get secTips;

  /// No description provided for @secMistakes.
  ///
  /// In en, this message translates to:
  /// **'Common mistakes'**
  String get secMistakes;

  /// No description provided for @secKeyPoints.
  ///
  /// In en, this message translates to:
  /// **'Important exam points'**
  String get secKeyPoints;

  /// No description provided for @secRevision.
  ///
  /// In en, this message translates to:
  /// **'Quick revision notes'**
  String get secRevision;

  /// No description provided for @secMcqs.
  ///
  /// In en, this message translates to:
  /// **'Topic MCQs with explanations'**
  String get secMcqs;

  /// No description provided for @notesPickOneSection.
  ///
  /// In en, this message translates to:
  /// **'Select at least one section.'**
  String get notesPickOneSection;

  /// No description provided for @generateNotes.
  ///
  /// In en, this message translates to:
  /// **'Generate Complete Notes'**
  String get generateNotes;

  /// No description provided for @generatingNotes.
  ///
  /// In en, this message translates to:
  /// **'Writing your notes… this can take up to a minute.'**
  String get generatingNotes;

  /// No description provided for @notesFailed.
  ///
  /// In en, this message translates to:
  /// **'Notes could not be generated. Nothing was saved.'**
  String get notesFailed;

  /// No description provided for @notesSaved.
  ///
  /// In en, this message translates to:
  /// **'Saved to your Library'**
  String get notesSaved;

  /// No description provided for @notesContents.
  ///
  /// In en, this message translates to:
  /// **'Contents'**
  String get notesContents;

  /// No description provided for @nOverview.
  ///
  /// In en, this message translates to:
  /// **'Topic Overview'**
  String get nOverview;

  /// No description provided for @nDetailed.
  ///
  /// In en, this message translates to:
  /// **'Detailed Explanation'**
  String get nDetailed;

  /// No description provided for @nConcepts.
  ///
  /// In en, this message translates to:
  /// **'Important Concepts'**
  String get nConcepts;

  /// No description provided for @nExamples.
  ///
  /// In en, this message translates to:
  /// **'Examples'**
  String get nExamples;

  /// No description provided for @nDiagrams.
  ///
  /// In en, this message translates to:
  /// **'Diagrams, Flowcharts & Graphs'**
  String get nDiagrams;

  /// No description provided for @nFormulas.
  ///
  /// In en, this message translates to:
  /// **'Formulas & Tables'**
  String get nFormulas;

  /// No description provided for @nTips.
  ///
  /// In en, this message translates to:
  /// **'Exam Tips & Tricks'**
  String get nTips;

  /// No description provided for @nMistakes.
  ///
  /// In en, this message translates to:
  /// **'Common Mistakes'**
  String get nMistakes;

  /// No description provided for @nKeyPoints.
  ///
  /// In en, this message translates to:
  /// **'Important Exam Points'**
  String get nKeyPoints;

  /// No description provided for @nRevision.
  ///
  /// In en, this message translates to:
  /// **'Quick Revision'**
  String get nRevision;

  /// No description provided for @nMcqs.
  ///
  /// In en, this message translates to:
  /// **'Important Questions & MCQs'**
  String get nMcqs;

  /// No description provided for @nNext.
  ///
  /// In en, this message translates to:
  /// **'What to Study Next'**
  String get nNext;

  /// No description provided for @noteStep.
  ///
  /// In en, this message translates to:
  /// **'Step {n}'**
  String noteStep(int n);

  /// No description provided for @noteAnswer.
  ///
  /// In en, this message translates to:
  /// **'Answer: {answer}'**
  String noteAnswer(String answer);

  /// No description provided for @noteShowAnswer.
  ///
  /// In en, this message translates to:
  /// **'Show answer'**
  String get noteShowAnswer;

  /// No description provided for @noteHideAnswer.
  ///
  /// In en, this message translates to:
  /// **'Hide answer'**
  String get noteHideAnswer;

  /// No description provided for @noteNotFound.
  ///
  /// In en, this message translates to:
  /// **'This note could not be opened.'**
  String get noteNotFound;

  /// No description provided for @noteExpandAll.
  ///
  /// In en, this message translates to:
  /// **'Expand all'**
  String get noteExpandAll;

  /// No description provided for @noteCollapseAll.
  ///
  /// In en, this message translates to:
  /// **'Collapse all'**
  String get noteCollapseAll;

  /// No description provided for @myPracticeSets.
  ///
  /// In en, this message translates to:
  /// **'My Practice Sets'**
  String get myPracticeSets;

  /// No description provided for @myStudyNotes.
  ///
  /// In en, this message translates to:
  /// **'My Study Notes'**
  String get myStudyNotes;

  /// No description provided for @notesLibraryTitle.
  ///
  /// In en, this message translates to:
  /// **'{category} Notes'**
  String notesLibraryTitle(String category);

  /// No description provided for @notesCount.
  ///
  /// In en, this message translates to:
  /// **'{count, plural, =0{No notes yet} =1{1 note} other{{count} notes}}'**
  String notesCount(int count);

  /// No description provided for @searchNotesHint.
  ///
  /// In en, this message translates to:
  /// **'Search by topic, subject or exam'**
  String get searchNotesHint;

  /// No description provided for @notesEmptyTitle.
  ///
  /// In en, this message translates to:
  /// **'No {category} notes yet'**
  String notesEmptyTitle(String category);

  /// No description provided for @notesEmptyBody.
  ///
  /// In en, this message translates to:
  /// **'Create AI Study Notes for any topic and they are saved here automatically.'**
  String get notesEmptyBody;

  /// No description provided for @noMatchingNotes.
  ///
  /// In en, this message translates to:
  /// **'No notes match these filters'**
  String get noMatchingNotes;

  /// No description provided for @createNotesCta.
  ///
  /// In en, this message translates to:
  /// **'Create notes'**
  String get createNotesCta;

  /// No description provided for @noteCreatedOn.
  ///
  /// In en, this message translates to:
  /// **'Created {date}'**
  String noteCreatedOn(String date);

  /// No description provided for @noteBookmark.
  ///
  /// In en, this message translates to:
  /// **'Bookmark'**
  String get noteBookmark;

  /// No description provided for @noteRemoveBookmark.
  ///
  /// In en, this message translates to:
  /// **'Remove bookmark'**
  String get noteRemoveBookmark;

  /// No description provided for @noteBookmarked.
  ///
  /// In en, this message translates to:
  /// **'Note bookmarked'**
  String get noteBookmarked;

  /// No description provided for @noteUnbookmarked.
  ///
  /// In en, this message translates to:
  /// **'Bookmark removed'**
  String get noteUnbookmarked;

  /// No description provided for @noteMoreActions.
  ///
  /// In en, this message translates to:
  /// **'More actions'**
  String get noteMoreActions;

  /// No description provided for @personalNote.
  ///
  /// In en, this message translates to:
  /// **'Personal note'**
  String get personalNote;

  /// No description provided for @personalNoteHint.
  ///
  /// In en, this message translates to:
  /// **'Write your own points, shortcuts or doubts…'**
  String get personalNoteHint;

  /// No description provided for @personalNoteAdd.
  ///
  /// In en, this message translates to:
  /// **'Add personal note'**
  String get personalNoteAdd;

  /// No description provided for @personalNoteEdit.
  ///
  /// In en, this message translates to:
  /// **'Edit'**
  String get personalNoteEdit;

  /// No description provided for @personalNoteSaved.
  ///
  /// In en, this message translates to:
  /// **'Personal note saved'**
  String get personalNoteSaved;

  /// No description provided for @noteSave.
  ///
  /// In en, this message translates to:
  /// **'Save'**
  String get noteSave;

  /// No description provided for @noteDelete.
  ///
  /// In en, this message translates to:
  /// **'Delete note'**
  String get noteDelete;

  /// No description provided for @noteDeleteTitle.
  ///
  /// In en, this message translates to:
  /// **'Delete this note?'**
  String get noteDeleteTitle;

  /// No description provided for @noteDeleteBody.
  ///
  /// In en, this message translates to:
  /// **'This note and your personal note on it will be permanently removed.'**
  String get noteDeleteBody;

  /// No description provided for @noteDeleted.
  ///
  /// In en, this message translates to:
  /// **'Note deleted'**
  String get noteDeleted;

  /// No description provided for @quickRevision.
  ///
  /// In en, this message translates to:
  /// **'Quick revision'**
  String get quickRevision;

  /// No description provided for @flashcards.
  ///
  /// In en, this message translates to:
  /// **'Flashcards'**
  String get flashcards;

  /// No description provided for @flashcardTapToFlip.
  ///
  /// In en, this message translates to:
  /// **'Tap the card to see the answer'**
  String get flashcardTapToFlip;

  /// No description provided for @flashcardCount.
  ///
  /// In en, this message translates to:
  /// **'{n} / {total}'**
  String flashcardCount(int n, int total);

  /// No description provided for @flashcardPrev.
  ///
  /// In en, this message translates to:
  /// **'Previous'**
  String get flashcardPrev;

  /// No description provided for @flashcardNext.
  ///
  /// In en, this message translates to:
  /// **'Next'**
  String get flashcardNext;

  /// No description provided for @noFlashcards.
  ///
  /// In en, this message translates to:
  /// **'This note has no concepts or formulas to turn into flashcards.'**
  String get noFlashcards;

  /// No description provided for @noRevision.
  ///
  /// In en, this message translates to:
  /// **'This note has no revision points.'**
  String get noRevision;

  /// No description provided for @notesViewAll.
  ///
  /// In en, this message translates to:
  /// **'All'**
  String get notesViewAll;

  /// No description provided for @notesViewBookmarked.
  ///
  /// In en, this message translates to:
  /// **'Bookmarked'**
  String get notesViewBookmarked;

  /// No description provided for @notesViewPersonal.
  ///
  /// In en, this message translates to:
  /// **'Personal notes'**
  String get notesViewPersonal;

  /// No description provided for @noBookmarkedNotes.
  ///
  /// In en, this message translates to:
  /// **'No bookmarked notes here yet'**
  String get noBookmarkedNotes;

  /// No description provided for @noBookmarkedNotesBody.
  ///
  /// In en, this message translates to:
  /// **'Tap the bookmark icon on a note to keep it here.'**
  String get noBookmarkedNotesBody;

  /// No description provided for @noPersonalNotes.
  ///
  /// In en, this message translates to:
  /// **'No personal notes here yet'**
  String get noPersonalNotes;

  /// No description provided for @noPersonalNotesBody.
  ///
  /// In en, this message translates to:
  /// **'Open a note and add your own points — they will appear here.'**
  String get noPersonalNotesBody;

  /// No description provided for @historyTitle.
  ///
  /// In en, this message translates to:
  /// **'Practice history'**
  String get historyTitle;

  /// No description provided for @historyEmpty.
  ///
  /// In en, this message translates to:
  /// **'No attempts yet. Practise this set to build its history.'**
  String get historyEmpty;

  /// No description provided for @historyAttempt.
  ///
  /// In en, this message translates to:
  /// **'Attempt {n}'**
  String historyAttempt(int n);

  /// No description provided for @historyLine.
  ///
  /// In en, this message translates to:
  /// **'Score {score}/{max} · Accuracy {percent}'**
  String historyLine(String score, String max, String percent);

  /// No description provided for @learningPath.
  ///
  /// In en, this message translates to:
  /// **'Learning path'**
  String get learningPath;

  /// No description provided for @openLearningPath.
  ///
  /// In en, this message translates to:
  /// **'Learning path'**
  String get openLearningPath;

  /// No description provided for @learningPathProgress.
  ///
  /// In en, this message translates to:
  /// **'{done} of {total} topics completed'**
  String learningPathProgress(int done, int total);

  /// No description provided for @learningTopicPosition.
  ///
  /// In en, this message translates to:
  /// **'Topic {n} of {total}'**
  String learningTopicPosition(int n, int total);

  /// No description provided for @markCompleted.
  ///
  /// In en, this message translates to:
  /// **'Mark as completed'**
  String get markCompleted;

  /// No description provided for @markedCompleted.
  ///
  /// In en, this message translates to:
  /// **'Marked as completed'**
  String get markedCompleted;

  /// No description provided for @markedNotCompleted.
  ///
  /// In en, this message translates to:
  /// **'Marked as not completed'**
  String get markedNotCompleted;

  /// No description provided for @continueNextTopic.
  ///
  /// In en, this message translates to:
  /// **'Continue to Next Topic'**
  String get continueNextTopic;

  /// No description provided for @statusCompleted.
  ///
  /// In en, this message translates to:
  /// **'Completed'**
  String get statusCompleted;

  /// No description provided for @statusCurrent.
  ///
  /// In en, this message translates to:
  /// **'Current'**
  String get statusCurrent;

  /// No description provided for @statusUpcoming.
  ///
  /// In en, this message translates to:
  /// **'Upcoming'**
  String get statusUpcoming;

  /// No description provided for @notesReady.
  ///
  /// In en, this message translates to:
  /// **'Notes ready'**
  String get notesReady;

  /// No description provided for @allTopicsCompleted.
  ///
  /// In en, this message translates to:
  /// **'All topics completed — great work!'**
  String get allTopicsCompleted;

  /// No description provided for @nextTopicHint.
  ///
  /// In en, this message translates to:
  /// **'Tap a topic to create its notes'**
  String get nextTopicHint;

  /// No description provided for @errorAiQuota.
  ///
  /// In en, this message translates to:
  /// **'Today\'s AI limit has been reached. Your selection is kept — please try again later.'**
  String get errorAiQuota;

  /// No description provided for @sampleContentLabel.
  ///
  /// In en, this message translates to:
  /// **'Development sample — placeholder content. Not AI-generated, not verified study material.'**
  String get sampleContentLabel;

  /// No description provided for @outlineDraft.
  ///
  /// In en, this message translates to:
  /// **'Draft outline — under review'**
  String get outlineDraft;

  /// No description provided for @outlineProgress.
  ///
  /// In en, this message translates to:
  /// **'{done} of {total} sections completed'**
  String outlineProgress(int done, int total);

  /// No description provided for @outlineContinue.
  ///
  /// In en, this message translates to:
  /// **'Continue'**
  String get outlineContinue;

  /// No description provided for @outlineCoverageComplete.
  ///
  /// In en, this message translates to:
  /// **'All sections completed'**
  String get outlineCoverageComplete;

  /// No description provided for @learningModeQuick.
  ///
  /// In en, this message translates to:
  /// **'Quick revision'**
  String get learningModeQuick;

  /// No description provided for @learningModeDetailed.
  ///
  /// In en, this message translates to:
  /// **'Detailed'**
  String get learningModeDetailed;

  /// No description provided for @learningModeComplete.
  ///
  /// In en, this message translates to:
  /// **'Complete prep'**
  String get learningModeComplete;

  /// No description provided for @sectionStatePending.
  ///
  /// In en, this message translates to:
  /// **'Not started'**
  String get sectionStatePending;

  /// No description provided for @sectionStateGenerated.
  ///
  /// In en, this message translates to:
  /// **'Ready to read'**
  String get sectionStateGenerated;

  /// No description provided for @sectionStateCompleted.
  ///
  /// In en, this message translates to:
  /// **'Completed'**
  String get sectionStateCompleted;

  /// No description provided for @sectionStateFailed.
  ///
  /// In en, this message translates to:
  /// **'Could not load — tap to retry'**
  String get sectionStateFailed;

  /// No description provided for @sectionRecommended.
  ///
  /// In en, this message translates to:
  /// **'Recommended'**
  String get sectionRecommended;

  /// No description provided for @sectionAiSuggested.
  ///
  /// In en, this message translates to:
  /// **'AI-suggested'**
  String get sectionAiSuggested;

  /// No description provided for @sectionOftenTested.
  ///
  /// In en, this message translates to:
  /// **'Often tested'**
  String get sectionOftenTested;

  /// No description provided for @sectionPreparing.
  ///
  /// In en, this message translates to:
  /// **'Preparing this section…'**
  String get sectionPreparing;

  /// No description provided for @sectionMarkComplete.
  ///
  /// In en, this message translates to:
  /// **'Mark complete'**
  String get sectionMarkComplete;

  /// No description provided for @sectionMarkedComplete.
  ///
  /// In en, this message translates to:
  /// **'Completed'**
  String get sectionMarkedComplete;

  /// No description provided for @sectionPrevious.
  ///
  /// In en, this message translates to:
  /// **'Previous'**
  String get sectionPrevious;

  /// No description provided for @sectionNext.
  ///
  /// In en, this message translates to:
  /// **'Next'**
  String get sectionNext;

  /// No description provided for @sectionOf.
  ///
  /// In en, this message translates to:
  /// **'Section {index} of {total}'**
  String sectionOf(int index, int total);

  /// No description provided for @limitDailyAiTitle.
  ///
  /// In en, this message translates to:
  /// **'Today\'s AI set is used'**
  String get limitDailyAiTitle;

  /// No description provided for @limitDailyAiBody.
  ///
  /// In en, this message translates to:
  /// **'Your plan includes {max} AI-generated practice set(s) per day. You can still practise from the Question Bank, or go Premium for more AI sets.'**
  String limitDailyAiBody(int max);

  /// No description provided for @limitAiNotInPlanTitle.
  ///
  /// In en, this message translates to:
  /// **'AI questions are a Premium feature'**
  String get limitAiNotInPlanTitle;

  /// No description provided for @limitAiNotInPlanBody.
  ///
  /// In en, this message translates to:
  /// **'Your plan uses the Question Bank. Go Premium for freshly generated AI questions.'**
  String get limitAiNotInPlanBody;

  /// No description provided for @planBadgeFree.
  ///
  /// In en, this message translates to:
  /// **'FREE'**
  String get planBadgeFree;

  /// No description provided for @planBadgePro.
  ///
  /// In en, this message translates to:
  /// **'PREMIUM'**
  String get planBadgePro;

  /// No description provided for @practiceTypeTitle.
  ///
  /// In en, this message translates to:
  /// **'Practice type'**
  String get practiceTypeTitle;

  /// No description provided for @practiceTypeQuick.
  ///
  /// In en, this message translates to:
  /// **'Quick Practice'**
  String get practiceTypeQuick;

  /// No description provided for @practiceTypeQuickHint.
  ///
  /// In en, this message translates to:
  /// **'Mixed questions across this exam\'s subjects'**
  String get practiceTypeQuickHint;

  /// No description provided for @practiceTypeTopics.
  ///
  /// In en, this message translates to:
  /// **'Topic-wise'**
  String get practiceTypeTopics;

  /// No description provided for @practiceTypeTopicsHint.
  ///
  /// In en, this message translates to:
  /// **'Choose subjects and topics'**
  String get practiceTypeTopicsHint;

  /// No description provided for @questionSourceTitle.
  ///
  /// In en, this message translates to:
  /// **'Question source'**
  String get questionSourceTitle;

  /// No description provided for @sourceBank.
  ///
  /// In en, this message translates to:
  /// **'Question Bank'**
  String get sourceBank;

  /// No description provided for @sourceBankHint.
  ///
  /// In en, this message translates to:
  /// **'Stored practice questions'**
  String get sourceBankHint;

  /// No description provided for @sourceAi.
  ///
  /// In en, this message translates to:
  /// **'AI-Generated'**
  String get sourceAi;

  /// No description provided for @sourceAiHint.
  ///
  /// In en, this message translates to:
  /// **'Fresh questions for you'**
  String get sourceAiHint;

  /// No description provided for @sourceAiNote.
  ///
  /// In en, this message translates to:
  /// **'AI-generated practice questions — not previous-year papers.'**
  String get sourceAiNote;

  /// No description provided for @usageSetsLeft.
  ///
  /// In en, this message translates to:
  /// **'{left} of {total} practice sets left today'**
  String usageSetsLeft(int left, int total);

  /// No description provided for @usageQuestionsLeft.
  ///
  /// In en, this message translates to:
  /// **'{left} questions left today (fair use)'**
  String usageQuestionsLeft(int left);

  /// No description provided for @aiCreditsLeft.
  ///
  /// In en, this message translates to:
  /// **'AI sets left today: {left}'**
  String aiCreditsLeft(int left);

  /// No description provided for @aiCreditsIncluded.
  ///
  /// In en, this message translates to:
  /// **'AI sets included'**
  String get aiCreditsIncluded;

  /// No description provided for @startPracticeCount.
  ///
  /// In en, this message translates to:
  /// **'Start Practice – {count} Questions'**
  String startPracticeCount(int count);

  /// No description provided for @generateAiCount.
  ///
  /// In en, this message translates to:
  /// **'Generate AI Questions – {count} Questions'**
  String generateAiCount(int count);

  /// No description provided for @searchTopics.
  ///
  /// In en, this message translates to:
  /// **'Search topics'**
  String get searchTopics;

  /// No description provided for @noTopicsMatch.
  ///
  /// In en, this message translates to:
  /// **'No topics match your search'**
  String get noTopicsMatch;

  /// No description provided for @customCount.
  ///
  /// In en, this message translates to:
  /// **'Custom'**
  String get customCount;

  /// No description provided for @customCountTitle.
  ///
  /// In en, this message translates to:
  /// **'Number of questions'**
  String get customCountTitle;

  /// No description provided for @customCountHint.
  ///
  /// In en, this message translates to:
  /// **'Between 1 and {max}'**
  String customCountHint(int max);

  /// No description provided for @apply.
  ///
  /// In en, this message translates to:
  /// **'Apply'**
  String get apply;

  /// No description provided for @bankInsufficientTitle.
  ///
  /// In en, this message translates to:
  /// **'Not enough stored questions'**
  String get bankInsufficientTitle;

  /// No description provided for @bankInsufficientBody.
  ///
  /// In en, this message translates to:
  /// **'Only {available} stored questions match your selection. You asked for {requested}.'**
  String bankInsufficientBody(int available, int requested);

  /// No description provided for @bankNoneBody.
  ///
  /// In en, this message translates to:
  /// **'No stored questions match your selection yet.'**
  String get bankNoneBody;

  /// No description provided for @bankUseAvailable.
  ///
  /// In en, this message translates to:
  /// **'Practise {available} questions'**
  String bankUseAvailable(int available);

  /// No description provided for @bankUseAi.
  ///
  /// In en, this message translates to:
  /// **'Use AI-generated questions'**
  String get bankUseAi;

  /// No description provided for @changeSelection.
  ///
  /// In en, this message translates to:
  /// **'Change selection'**
  String get changeSelection;

  /// No description provided for @lastPracticeDetails.
  ///
  /// In en, this message translates to:
  /// **'{count} questions · {level}'**
  String lastPracticeDetails(int count, String level);

  /// No description provided for @questionsLabel.
  ///
  /// In en, this message translates to:
  /// **'Questions'**
  String get questionsLabel;

  /// No description provided for @aiQuestionsBadge.
  ///
  /// In en, this message translates to:
  /// **'AI-generated'**
  String get aiQuestionsBadge;

  /// No description provided for @bankQuestionsBadge.
  ///
  /// In en, this message translates to:
  /// **'Question Bank'**
  String get bankQuestionsBadge;

  /// No description provided for @nObjectives.
  ///
  /// In en, this message translates to:
  /// **'Learning Objectives'**
  String get nObjectives;

  /// No description provided for @nTimeline.
  ///
  /// In en, this message translates to:
  /// **'Timeline'**
  String get nTimeline;

  /// No description provided for @nSql.
  ///
  /// In en, this message translates to:
  /// **'SQL Examples'**
  String get nSql;

  /// No description provided for @nSqlOutput.
  ///
  /// In en, this message translates to:
  /// **'Expected output'**
  String get nSqlOutput;

  /// No description provided for @nDerivations.
  ///
  /// In en, this message translates to:
  /// **'Derivations'**
  String get nDerivations;

  /// No description provided for @nKeyFacts.
  ///
  /// In en, this message translates to:
  /// **'Important Facts'**
  String get nKeyFacts;

  /// No description provided for @nPractice.
  ///
  /// In en, this message translates to:
  /// **'Practice Exercises'**
  String get nPractice;

  /// No description provided for @nRelated.
  ///
  /// In en, this message translates to:
  /// **'Related Concepts'**
  String get nRelated;

  /// No description provided for @nFurther.
  ///
  /// In en, this message translates to:
  /// **'Further learning'**
  String get nFurther;

  /// No description provided for @showAnswer.
  ///
  /// In en, this message translates to:
  /// **'Show answer'**
  String get showAnswer;

  /// No description provided for @treeNextRecommended.
  ///
  /// In en, this message translates to:
  /// **'Next recommended'**
  String get treeNextRecommended;

  /// No description provided for @treeSectionsProgress.
  ///
  /// In en, this message translates to:
  /// **'{done} of {total} sections studied'**
  String treeSectionsProgress(int done, int total);

  /// No description provided for @treeContentReady.
  ///
  /// In en, this message translates to:
  /// **'Content ready: {ready} of {total}'**
  String treeContentReady(int ready, int total);

  /// No description provided for @contentReady.
  ///
  /// In en, this message translates to:
  /// **'Content ready'**
  String get contentReady;

  /// No description provided for @contentNotGenerated.
  ///
  /// In en, this message translates to:
  /// **'Not prepared yet'**
  String get contentNotGenerated;

  /// No description provided for @contentGenerating.
  ///
  /// In en, this message translates to:
  /// **'Being prepared'**
  String get contentGenerating;

  /// No description provided for @contentIncomplete.
  ///
  /// In en, this message translates to:
  /// **'Incomplete — retry'**
  String get contentIncomplete;

  /// No description provided for @contentFailed.
  ///
  /// In en, this message translates to:
  /// **'Could not be prepared'**
  String get contentFailed;

  /// No description provided for @progressStudied.
  ///
  /// In en, this message translates to:
  /// **'Studied'**
  String get progressStudied;

  /// No description provided for @outlineContentCoverage.
  ///
  /// In en, this message translates to:
  /// **'Content coverage: {ready} of {total} sections ready'**
  String outlineContentCoverage(int ready, int total);

  /// No description provided for @outlineYourProgress.
  ///
  /// In en, this message translates to:
  /// **'Your progress: {done} of {total} sections studied'**
  String outlineYourProgress(int done, int total);

  /// No description provided for @sectionGeneratingTitle.
  ///
  /// In en, this message translates to:
  /// **'This section is being prepared'**
  String get sectionGeneratingTitle;

  /// No description provided for @sectionGeneratingBody.
  ///
  /// In en, this message translates to:
  /// **'It is being prepared right now. Check again in a few seconds.'**
  String get sectionGeneratingBody;

  /// No description provided for @checkAgain.
  ///
  /// In en, this message translates to:
  /// **'Check again'**
  String get checkAgain;

  /// No description provided for @errorContentIncomplete.
  ///
  /// In en, this message translates to:
  /// **'This section could not be completed to our quality standard yet. Nothing was saved — please try again.'**
  String get errorContentIncomplete;

  /// No description provided for @sectionMissingList.
  ///
  /// In en, this message translates to:
  /// **'Still missing: {items}'**
  String sectionMissingList(String items);

  /// No description provided for @statusAiChecked.
  ///
  /// In en, this message translates to:
  /// **'AI-checked · not human-reviewed'**
  String get statusAiChecked;

  /// No description provided for @statusReviewed.
  ///
  /// In en, this message translates to:
  /// **'Reviewed by an expert'**
  String get statusReviewed;

  /// No description provided for @statusUnderReview.
  ///
  /// In en, this message translates to:
  /// **'Preview — awaiting review'**
  String get statusUnderReview;

  /// No description provided for @statusFactsUnverified.
  ///
  /// In en, this message translates to:
  /// **'Facts not independently verified'**
  String get statusFactsUnverified;

  /// No description provided for @statusStructureOnly.
  ///
  /// In en, this message translates to:
  /// **'Checked for structure only (no coverage list yet)'**
  String get statusStructureOnly;

  /// No description provided for @draftLabel.
  ///
  /// In en, this message translates to:
  /// **'Draft'**
  String get draftLabel;

  /// No description provided for @recContinue.
  ///
  /// In en, this message translates to:
  /// **'Continue where you left off'**
  String get recContinue;

  /// No description provided for @recRevise.
  ///
  /// In en, this message translates to:
  /// **'Revise these topics'**
  String get recRevise;

  /// No description provided for @recAccuracy.
  ///
  /// In en, this message translates to:
  /// **'{pct}% accuracy in practice ({attempted} questions)'**
  String recAccuracy(int pct, int attempted);

  /// No description provided for @recStudyFirst.
  ///
  /// In en, this message translates to:
  /// **'Study the notes'**
  String get recStudyFirst;

  /// No description provided for @recReviseNotes.
  ///
  /// In en, this message translates to:
  /// **'Revise the notes'**
  String get recReviseNotes;

  /// No description provided for @progressTopicsDone.
  ///
  /// In en, this message translates to:
  /// **'{done} of {total} topics completed'**
  String progressTopicsDone(int done, int total);

  /// No description provided for @prepTitle.
  ///
  /// In en, this message translates to:
  /// **'{category} Preparation'**
  String prepTitle(String category);

  /// No description provided for @stepExam.
  ///
  /// In en, this message translates to:
  /// **'Examination'**
  String get stepExam;

  /// No description provided for @chooseSubjectFirst.
  ///
  /// In en, this message translates to:
  /// **'Choose a subject to see its topics'**
  String get chooseSubjectFirst;

  /// No description provided for @clearTopics.
  ///
  /// In en, this message translates to:
  /// **'Clear'**
  String get clearTopics;

  /// No description provided for @showAllTopics.
  ///
  /// In en, this message translates to:
  /// **'Show all ({count})'**
  String showAllTopics(int count);

  /// No description provided for @showFewer.
  ///
  /// In en, this message translates to:
  /// **'Show fewer'**
  String get showFewer;

  /// No description provided for @moreQuestionsPremium.
  ///
  /// In en, this message translates to:
  /// **'20, 30 and 40 questions per set are available with Premium.'**
  String get moreQuestionsPremium;

  /// No description provided for @conceptSearchHint.
  ///
  /// In en, this message translates to:
  /// **'Search chapters and concepts'**
  String get conceptSearchHint;

  /// No description provided for @clearSearch.
  ///
  /// In en, this message translates to:
  /// **'Clear search'**
  String get clearSearch;

  /// No description provided for @conceptNoMatch.
  ///
  /// In en, this message translates to:
  /// **'No chapter or concept matches your search.'**
  String get conceptNoMatch;

  /// No description provided for @expand.
  ///
  /// In en, this message translates to:
  /// **'Expand'**
  String get expand;

  /// No description provided for @collapse.
  ///
  /// In en, this message translates to:
  /// **'Collapse'**
  String get collapse;

  /// No description provided for @stepConcepts.
  ///
  /// In en, this message translates to:
  /// **'Chapters & concepts'**
  String get stepConcepts;

  /// No description provided for @conceptsSelected.
  ///
  /// In en, this message translates to:
  /// **'{count, plural, =1{1 concept} other{{count} concepts}}'**
  String conceptsSelected(int count);

  /// No description provided for @selectConceptHint.
  ///
  /// In en, this message translates to:
  /// **'Open a chapter and select one final-level concept'**
  String get selectConceptHint;

  /// No description provided for @notesExactConcept.
  ///
  /// In en, this message translates to:
  /// **'Choose an exact concept'**
  String get notesExactConcept;

  /// No description provided for @notesExactConceptBody.
  ///
  /// In en, this message translates to:
  /// **'Notes for one chapter, topic or concept of Railway Mathematics'**
  String get notesExactConceptBody;

  /// No description provided for @notesConceptPickerTitle.
  ///
  /// In en, this message translates to:
  /// **'Mathematics concepts'**
  String get notesConceptPickerTitle;

  /// No description provided for @syllabusUnverifiedNote.
  ///
  /// In en, this message translates to:
  /// **'Syllabus built from exam-preparation sources; official verification pending.'**
  String get syllabusUnverifiedNote;

  /// No description provided for @summaryAll.
  ///
  /// In en, this message translates to:
  /// **'all'**
  String get summaryAll;

  /// No description provided for @summaryMore.
  ///
  /// In en, this message translates to:
  /// **'+{count} more'**
  String summaryMore(int count);

  /// No description provided for @chapterIndexMissingTitle.
  ///
  /// In en, this message translates to:
  /// **'No chapter index for this topic yet'**
  String get chapterIndexMissingTitle;

  /// No description provided for @chapterIndexMissingBody.
  ///
  /// In en, this message translates to:
  /// **'AI can build one: the topic split into parts, from basic to advanced. A reviewer checks it before you start learning.'**
  String get chapterIndexMissingBody;

  /// No description provided for @chapterIndexBuild.
  ///
  /// In en, this message translates to:
  /// **'Build chapter index'**
  String get chapterIndexBuild;

  /// No description provided for @chapterIndexPendingTitle.
  ///
  /// In en, this message translates to:
  /// **'Chapter index waiting for review'**
  String get chapterIndexPendingTitle;

  /// No description provided for @chapterIndexPendingBody.
  ///
  /// In en, this message translates to:
  /// **'It opens here as soon as a reviewer approves it. Please check back later.'**
  String get chapterIndexPendingBody;

  /// No description provided for @outlineAiReviewed.
  ///
  /// In en, this message translates to:
  /// **'AI-built index · reviewed'**
  String get outlineAiReviewed;

  /// No description provided for @outlineRevisionPlan.
  ///
  /// In en, this message translates to:
  /// **'Final revision plan'**
  String get outlineRevisionPlan;

  /// No description provided for @notesStepCategory.
  ///
  /// In en, this message translates to:
  /// **'Exam category'**
  String get notesStepCategory;

  /// No description provided for @notesStepTopic.
  ///
  /// In en, this message translates to:
  /// **'Topic'**
  String get notesStepTopic;

  /// No description provided for @notesTopicHint.
  ///
  /// In en, this message translates to:
  /// **'Open a chapter and topic, then select ONE final-level subtopic. Chapters and topics only open and close.'**
  String get notesTopicHint;

  /// No description provided for @notesSelectedSubtopic.
  ///
  /// In en, this message translates to:
  /// **'Selected subtopic'**
  String get notesSelectedSubtopic;

  /// No description provided for @revisionChooseUnit.
  ///
  /// In en, this message translates to:
  /// **'choose one unit'**
  String get revisionChooseUnit;

  /// No description provided for @notesNoTreeHint.
  ///
  /// In en, this message translates to:
  /// **'Select one topic.'**
  String get notesNoTreeHint;

  /// No description provided for @notesLanguageLabel.
  ///
  /// In en, this message translates to:
  /// **'Notes language'**
  String get notesLanguageLabel;

  /// No description provided for @topicSummaryTitle.
  ///
  /// In en, this message translates to:
  /// **'Topic overview'**
  String get topicSummaryTitle;

  /// No description provided for @topicSummaryCovers.
  ///
  /// In en, this message translates to:
  /// **'What this topic covers'**
  String get topicSummaryCovers;

  /// No description provided for @topicSummarySubtopics.
  ///
  /// In en, this message translates to:
  /// **'Subtopics included'**
  String get topicSummarySubtopics;

  /// No description provided for @topicSummaryConcepts.
  ///
  /// In en, this message translates to:
  /// **'Important concepts'**
  String get topicSummaryConcepts;

  /// No description provided for @topicSummaryDefinitions.
  ///
  /// In en, this message translates to:
  /// **'Important definitions'**
  String get topicSummaryDefinitions;

  /// No description provided for @topicSummaryFormulas.
  ///
  /// In en, this message translates to:
  /// **'Formulas'**
  String get topicSummaryFormulas;

  /// No description provided for @topicSummaryPrinciples.
  ///
  /// In en, this message translates to:
  /// **'Principles and laws'**
  String get topicSummaryPrinciples;

  /// No description provided for @topicSummaryExamFocus.
  ///
  /// In en, this message translates to:
  /// **'Exam-oriented areas'**
  String get topicSummaryExamFocus;

  /// No description provided for @topicSummaryUnavailable.
  ///
  /// In en, this message translates to:
  /// **'The overview could not be loaded. You can still generate the notes.'**
  String get topicSummaryUnavailable;

  /// No description provided for @generateCompleteNotes.
  ///
  /// In en, this message translates to:
  /// **'Generate complete notes'**
  String get generateCompleteNotes;

  /// No description provided for @notesSelectTopicFirst.
  ///
  /// In en, this message translates to:
  /// **'Select one final-level subtopic to generate notes'**
  String get notesSelectTopicFirst;

  /// No description provided for @genElapsed.
  ///
  /// In en, this message translates to:
  /// **'{time} elapsed'**
  String genElapsed(String time);

  /// No description provided for @genLeaveHint.
  ///
  /// In en, this message translates to:
  /// **'You can leave this screen. When the notes are ready they are saved in your Library.'**
  String get genLeaveHint;

  /// No description provided for @genFailedTitle.
  ///
  /// In en, this message translates to:
  /// **'Notes were not generated'**
  String get genFailedTitle;

  /// No description provided for @genNothingSaved.
  ///
  /// In en, this message translates to:
  /// **'Nothing was saved and nothing was counted. Your selection is kept.'**
  String get genNothingSaved;

  /// No description provided for @errorAiOverloaded.
  ///
  /// In en, this message translates to:
  /// **'The AI model is overloaded right now (high demand). Please try again in a minute.'**
  String get errorAiOverloaded;

  /// No description provided for @errorAiTimeout.
  ///
  /// In en, this message translates to:
  /// **'The AI took too long to answer. Please try again.'**
  String get errorAiTimeout;

  /// No description provided for @errorAiTruncated.
  ///
  /// In en, this message translates to:
  /// **'The AI answer was cut off before it finished, so it was not saved. Please try again.'**
  String get errorAiTruncated;

  /// No description provided for @errorAiIncomplete.
  ///
  /// In en, this message translates to:
  /// **'The AI notes did not cover the whole topic, so they were not saved. Please try again.'**
  String get errorAiIncomplete;

  /// No description provided for @errorAiNetwork.
  ///
  /// In en, this message translates to:
  /// **'The server could not reach the AI service. Please try again.'**
  String get errorAiNetwork;

  /// No description provided for @errorAiNotConfigured.
  ///
  /// In en, this message translates to:
  /// **'AI Study Notes are not available on this server yet.'**
  String get errorAiNotConfigured;

  /// No description provided for @errorAiAuthFailed.
  ///
  /// In en, this message translates to:
  /// **'AI service authentication failed. This is a server setup problem — please contact the administrator. Trying again will not help.'**
  String get errorAiAuthFailed;

  /// No description provided for @errorAiBadRequest.
  ///
  /// In en, this message translates to:
  /// **'The AI service rejected this request. Nothing was saved. Please contact support if it keeps happening.'**
  String get errorAiBadRequest;

  /// No description provided for @errorAiModelMissing.
  ///
  /// In en, this message translates to:
  /// **'The AI model set on the server is not available. Please contact the administrator.'**
  String get errorAiModelMissing;

  /// No description provided for @errorAiProvider.
  ///
  /// In en, this message translates to:
  /// **'The AI service had a temporary internal error. Nothing was saved — please try again in a minute.'**
  String get errorAiProvider;

  /// No description provided for @errorAiGateway.
  ///
  /// In en, this message translates to:
  /// **'The AI service could not be reached in time (gateway error). This is temporary — nothing was saved, please try again.'**
  String get errorAiGateway;

  /// No description provided for @errorAiInterrupted.
  ///
  /// In en, this message translates to:
  /// **'The AI stopped in the middle of writing. The incomplete notes were not saved — please try again.'**
  String get errorAiInterrupted;

  /// No description provided for @errorAiDeclined.
  ///
  /// In en, this message translates to:
  /// **'The AI declined to write about this request. Trying the same topic again will not help — please choose another topic.'**
  String get errorAiDeclined;

  /// No description provided for @errorAiInvalid.
  ///
  /// In en, this message translates to:
  /// **'The AI returned an invalid response. The incomplete content was not saved or marked as completed — please try again.'**
  String get errorAiInvalid;

  /// No description provided for @errorAiEmpty.
  ///
  /// In en, this message translates to:
  /// **'The AI returned an empty response. Nothing was saved — please try again.'**
  String get errorAiEmpty;

  /// No description provided for @errorNotesSaveFailed.
  ///
  /// In en, this message translates to:
  /// **'Your notes were generated, but saving them failed. Tap Retry to save them — no new AI generation is needed.'**
  String get errorNotesSaveFailed;

  /// No description provided for @errorNotesSaveFailedLost.
  ///
  /// In en, this message translates to:
  /// **'Your notes were generated, but saving them failed, so they could not be kept. Please try again.'**
  String get errorNotesSaveFailedLost;

  /// No description provided for @errorStreamTimeout.
  ///
  /// In en, this message translates to:
  /// **'This is taking much longer than expected, so the app stopped waiting. If the notes finish on the server they will be in your Library — tap Retry to check.'**
  String get errorStreamTimeout;

  /// No description provided for @errorBadStreamEvent.
  ///
  /// In en, this message translates to:
  /// **'The server sent an update the app could not read. Nothing on screen was saved — please try again.'**
  String get errorBadStreamEvent;

  /// No description provided for @errorStreamDropped.
  ///
  /// In en, this message translates to:
  /// **'Connection interrupted. The server keeps writing your notes and saves them — tap Retry to continue. Nothing is generated twice.'**
  String get errorStreamDropped;

  /// No description provided for @errorFallbackTried.
  ///
  /// In en, this message translates to:
  /// **'A backup AI model was also tried.'**
  String get errorFallbackTried;

  /// No description provided for @genStageChecking.
  ///
  /// In en, this message translates to:
  /// **'Checking your saved notes…'**
  String get genStageChecking;

  /// No description provided for @genStageStarting.
  ///
  /// In en, this message translates to:
  /// **'Starting… the first lines appear in a few seconds.'**
  String get genStageStarting;

  /// No description provided for @genStageWriting.
  ///
  /// In en, this message translates to:
  /// **'Writing your notes · {count} parts so far'**
  String genStageWriting(int count);

  /// No description provided for @genStageJoined.
  ///
  /// In en, this message translates to:
  /// **'This topic is already being written; showing it as it arrives.'**
  String get genStageJoined;

  /// No description provided for @genStageSaving.
  ///
  /// In en, this message translates to:
  /// **'Saving to your Library…'**
  String get genStageSaving;

  /// No description provided for @genPartialKept.
  ///
  /// In en, this message translates to:
  /// **'The notes written so far are shown. Retry continues without starting again.'**
  String get genPartialKept;

  /// No description provided for @genLiveTitle.
  ///
  /// In en, this message translates to:
  /// **'Writing notes'**
  String get genLiveTitle;

  /// No description provided for @notesSelectionTitle.
  ///
  /// In en, this message translates to:
  /// **'Your selection'**
  String get notesSelectionTitle;

  /// No description provided for @notesSelTopics.
  ///
  /// In en, this message translates to:
  /// **'Topics: {n}'**
  String notesSelTopics(int n);

  /// No description provided for @notesSelSubtopics.
  ///
  /// In en, this message translates to:
  /// **'Subtopics: {n}'**
  String notesSelSubtopics(int n);

  /// No description provided for @notesSelMicro.
  ///
  /// In en, this message translates to:
  /// **'Micro-topics: {n}'**
  String notesSelMicro(int n);

  /// No description provided for @notesSelClear.
  ///
  /// In en, this message translates to:
  /// **'Clear selection'**
  String get notesSelClear;

  /// No description provided for @notesSelTooMany.
  ///
  /// In en, this message translates to:
  /// **'Select up to {max} at a time: each one is a separate set of notes.'**
  String notesSelTooMany(int max);

  /// No description provided for @notesGenerateForN.
  ///
  /// In en, this message translates to:
  /// **'Generate notes for {n} topics'**
  String notesGenerateForN(int n);

  /// No description provided for @notesBatchProgress.
  ///
  /// In en, this message translates to:
  /// **'Generating {done} of {total}…'**
  String notesBatchProgress(int done, int total);

  /// No description provided for @notesBatchRetry.
  ///
  /// In en, this message translates to:
  /// **'Retry failed ({n})'**
  String notesBatchRetry(int n);

  /// No description provided for @notesBatchAllDone.
  ///
  /// In en, this message translates to:
  /// **'Notes for all selected topics are saved'**
  String get notesBatchAllDone;

  /// No description provided for @notesBatchOpen.
  ///
  /// In en, this message translates to:
  /// **'Open'**
  String get notesBatchOpen;

  /// No description provided for @noteStatusGenerated.
  ///
  /// In en, this message translates to:
  /// **'Generated'**
  String get noteStatusGenerated;

  /// No description provided for @noteStatusGenerating.
  ///
  /// In en, this message translates to:
  /// **'Generating'**
  String get noteStatusGenerating;

  /// No description provided for @noteStatusFailed.
  ///
  /// In en, this message translates to:
  /// **'Failed'**
  String get noteStatusFailed;

  /// No description provided for @noteStatusNotGenerated.
  ///
  /// In en, this message translates to:
  /// **'Not generated'**
  String get noteStatusNotGenerated;

  /// No description provided for @notesProgressCount.
  ///
  /// In en, this message translates to:
  /// **'{done} / {total} generated'**
  String notesProgressCount(int done, int total);

  /// No description provided for @setDateLabel.
  ///
  /// In en, this message translates to:
  /// **'Date'**
  String get setDateLabel;

  /// No description provided for @setScoreLabel.
  ///
  /// In en, this message translates to:
  /// **'Score'**
  String get setScoreLabel;

  /// No description provided for @scoreWithAttempts.
  ///
  /// In en, this message translates to:
  /// **'{score}/{max} ({count, plural, =1{1 Attempt} other{{count} Attempts}})'**
  String scoreWithAttempts(String score, String max, int count);

  /// No description provided for @paletteMarked.
  ///
  /// In en, this message translates to:
  /// **'Marked for Review'**
  String get paletteMarked;

  /// No description provided for @paletteNotVisited.
  ///
  /// In en, this message translates to:
  /// **'Not Visited'**
  String get paletteNotVisited;

  /// No description provided for @paletteSummary.
  ///
  /// In en, this message translates to:
  /// **'{answered}/{total} answered · {marked} marked'**
  String paletteSummary(int answered, int total, int marked);

  /// No description provided for @markForReview.
  ///
  /// In en, this message translates to:
  /// **'Mark for Review'**
  String get markForReview;

  /// No description provided for @unmarkReview.
  ///
  /// In en, this message translates to:
  /// **'Unmark'**
  String get unmarkReview;

  /// No description provided for @reportQuestion.
  ///
  /// In en, this message translates to:
  /// **'Report question'**
  String get reportQuestion;

  /// No description provided for @reportSent.
  ///
  /// In en, this message translates to:
  /// **'Thanks — this question was sent for review.'**
  String get reportSent;

  /// No description provided for @reportWrongAnswer.
  ///
  /// In en, this message translates to:
  /// **'The answer seems wrong'**
  String get reportWrongAnswer;

  /// No description provided for @reportUnclear.
  ///
  /// In en, this message translates to:
  /// **'The question is unclear'**
  String get reportUnclear;

  /// No description provided for @reportWrongLanguage.
  ///
  /// In en, this message translates to:
  /// **'Wrong language'**
  String get reportWrongLanguage;

  /// No description provided for @reportWrongTopic.
  ///
  /// In en, this message translates to:
  /// **'Not from this chapter'**
  String get reportWrongTopic;

  /// No description provided for @reportDuplicate.
  ///
  /// In en, this message translates to:
  /// **'Repeated question'**
  String get reportDuplicate;

  /// No description provided for @reportOther.
  ///
  /// In en, this message translates to:
  /// **'Something else'**
  String get reportOther;

  /// No description provided for @subjectWisePerformance.
  ///
  /// In en, this message translates to:
  /// **'Subject-wise performance'**
  String get subjectWisePerformance;

  /// No description provided for @subjectStatLine.
  ///
  /// In en, this message translates to:
  /// **'{correct} correct · {incorrect} wrong · {skipped} skipped · {accuracy}% accuracy'**
  String subjectStatLine(int correct, int incorrect, int skipped, int accuracy);

  /// No description provided for @mockExam.
  ///
  /// In en, this message translates to:
  /// **'Examination'**
  String get mockExam;

  /// No description provided for @mockLanguage.
  ///
  /// In en, this message translates to:
  /// **'Language'**
  String get mockLanguage;

  /// No description provided for @mockFullLength.
  ///
  /// In en, this message translates to:
  /// **'Full-Length Mock Test'**
  String get mockFullLength;

  /// No description provided for @mockFullLengthSub.
  ///
  /// In en, this message translates to:
  /// **'The complete exam, as per the official pattern'**
  String get mockFullLengthSub;

  /// No description provided for @mockSubjectWise.
  ///
  /// In en, this message translates to:
  /// **'Subject-Wise Test'**
  String get mockSubjectWise;

  /// No description provided for @mockSubjectWiseSub.
  ///
  /// In en, this message translates to:
  /// **'All chapters of one subject'**
  String get mockSubjectWiseSub;

  /// No description provided for @mockChapterWise.
  ///
  /// In en, this message translates to:
  /// **'Chapter-Wise Test'**
  String get mockChapterWise;

  /// No description provided for @mockChapterWiseSub.
  ///
  /// In en, this message translates to:
  /// **'Focus on one chapter'**
  String get mockChapterWiseSub;

  /// No description provided for @mockCustom.
  ///
  /// In en, this message translates to:
  /// **'Custom Test'**
  String get mockCustom;

  /// No description provided for @mockCustomSub.
  ///
  /// In en, this message translates to:
  /// **'Choose subjects, chapters, questions and time'**
  String get mockCustomSub;

  /// No description provided for @mockAvailable.
  ///
  /// In en, this message translates to:
  /// **'{count} approved questions available'**
  String mockAvailable(int count);

  /// No description provided for @mockPatternLine.
  ///
  /// In en, this message translates to:
  /// **'{questions} questions · {minutes} min · {marks} marks'**
  String mockPatternLine(int questions, int minutes, String marks);

  /// No description provided for @mockSectionLine.
  ///
  /// In en, this message translates to:
  /// **'{questions} Q · {available} available'**
  String mockSectionLine(int questions, int available);

  /// No description provided for @mockMarking.
  ///
  /// In en, this message translates to:
  /// **'+{marks} / −{negative} per question'**
  String mockMarking(String marks, String negative);

  /// No description provided for @mockPatternUnverified.
  ///
  /// In en, this message translates to:
  /// **'The official pattern for this exam is under verification, so this full-length test is not available yet.'**
  String get mockPatternUnverified;

  /// No description provided for @mockPatternUnmapped.
  ///
  /// In en, this message translates to:
  /// **'Part of this exam pattern (for example a branch paper) is not in the syllabus yet, so the full-length test is off.'**
  String get mockPatternUnmapped;

  /// No description provided for @mockNoPattern.
  ///
  /// In en, this message translates to:
  /// **'No official pattern is set up for this exam yet. Use subject-wise, chapter-wise or custom tests.'**
  String get mockNoPattern;

  /// No description provided for @mockPatternNotReady.
  ///
  /// In en, this message translates to:
  /// **'Some sections do not have enough approved questions yet. A full-length test is never started with fewer questions.'**
  String get mockPatternNotReady;

  /// No description provided for @mockStartTest.
  ///
  /// In en, this message translates to:
  /// **'Start Test'**
  String get mockStartTest;

  /// No description provided for @mockStarting.
  ///
  /// In en, this message translates to:
  /// **'Preparing your test…'**
  String get mockStarting;

  /// No description provided for @mockResumeTitle.
  ///
  /// In en, this message translates to:
  /// **'Unfinished mock test'**
  String get mockResumeTitle;

  /// No description provided for @mockResumeBody.
  ///
  /// In en, this message translates to:
  /// **'Continue where you left off. Your answers were saved.'**
  String get mockResumeBody;

  /// No description provided for @mockResume.
  ///
  /// In en, this message translates to:
  /// **'Resume'**
  String get mockResume;

  /// No description provided for @mockRecent.
  ///
  /// In en, this message translates to:
  /// **'Recent mock tests'**
  String get mockRecent;

  /// No description provided for @mockHistory.
  ///
  /// In en, this message translates to:
  /// **'Test history'**
  String get mockHistory;

  /// No description provided for @mockRetake.
  ///
  /// In en, this message translates to:
  /// **'Retake'**
  String get mockRetake;

  /// No description provided for @mockNotAttempted.
  ///
  /// In en, this message translates to:
  /// **'Not attempted'**
  String get mockNotAttempted;

  /// No description provided for @mockScore.
  ///
  /// In en, this message translates to:
  /// **'Score {score}/{max}'**
  String mockScore(String score, String max);

  /// No description provided for @mockSelectSubject.
  ///
  /// In en, this message translates to:
  /// **'Select subject'**
  String get mockSelectSubject;

  /// No description provided for @mockSelectSubjects.
  ///
  /// In en, this message translates to:
  /// **'Select subjects'**
  String get mockSelectSubjects;

  /// No description provided for @mockSelectChapter.
  ///
  /// In en, this message translates to:
  /// **'Select chapter'**
  String get mockSelectChapter;

  /// No description provided for @mockSelectChaptersOptional.
  ///
  /// In en, this message translates to:
  /// **'Chapters (optional — leave empty for whole subjects)'**
  String get mockSelectChaptersOptional;

  /// No description provided for @mockMixed.
  ///
  /// In en, this message translates to:
  /// **'Mixed'**
  String get mockMixed;

  /// No description provided for @mockQuestionCount.
  ///
  /// In en, this message translates to:
  /// **'Number of questions'**
  String get mockQuestionCount;

  /// No description provided for @mockDuration.
  ///
  /// In en, this message translates to:
  /// **'Duration'**
  String get mockDuration;

  /// No description provided for @mockMinutes.
  ///
  /// In en, this message translates to:
  /// **'{minutes} min'**
  String mockMinutes(int minutes);

  /// No description provided for @mockSelectionAvailable.
  ///
  /// In en, this message translates to:
  /// **'{count} approved questions match'**
  String mockSelectionAvailable(int count);

  /// No description provided for @mockInsufficientTitle.
  ///
  /// In en, this message translates to:
  /// **'Not enough questions'**
  String get mockInsufficientTitle;

  /// No description provided for @mockInsufficientBody.
  ///
  /// In en, this message translates to:
  /// **'Only {available} approved questions match your selection (you asked for {requested}). The shared bank grows as students generate questions that pass review.'**
  String mockInsufficientBody(int available, int requested);

  /// No description provided for @mockStartWith.
  ///
  /// In en, this message translates to:
  /// **'Start with {count} questions'**
  String mockStartWith(int count);

  /// No description provided for @mockTryOther.
  ///
  /// In en, this message translates to:
  /// **'Choose another test'**
  String get mockTryOther;

  /// No description provided for @mockNoQuestionsYet.
  ///
  /// In en, this message translates to:
  /// **'No approved questions for this exam in this language yet. Generate practice questions first — good questions join the shared bank after review.'**
  String get mockNoQuestionsYet;

  /// No description provided for @mockGeneratePractice.
  ///
  /// In en, this message translates to:
  /// **'Generate practice questions'**
  String get mockGeneratePractice;

  /// No description provided for @mockFullConfirmTitle.
  ///
  /// In en, this message translates to:
  /// **'Start full-length test?'**
  String get mockFullConfirmTitle;

  /// No description provided for @mockFullConfirmBody.
  ///
  /// In en, this message translates to:
  /// **'{questions} questions, {minutes} minutes. The timer starts now and the test submits automatically when time is up.'**
  String mockFullConfirmBody(int questions, int minutes);

  /// No description provided for @mockPatternSource.
  ///
  /// In en, this message translates to:
  /// **'Source: {note}'**
  String mockPatternSource(String note);

  /// No description provided for @mockCancel.
  ///
  /// In en, this message translates to:
  /// **'Cancel'**
  String get mockCancel;

  /// No description provided for @navRevision.
  ///
  /// In en, this message translates to:
  /// **'Revision'**
  String get navRevision;

  /// No description provided for @mockMarkingUnverified.
  ///
  /// In en, this message translates to:
  /// **'The section pattern is official, but the marking scheme has not been verified from the notification yet, so the full-length test is off. Subject-wise, chapter-wise and custom tests are available.'**
  String get mockMarkingUnverified;

  /// No description provided for @revisionSearchHint.
  ///
  /// In en, this message translates to:
  /// **'Search chapters and revision content'**
  String get revisionSearchHint;

  /// No description provided for @revisionNoSyllabus.
  ///
  /// In en, this message translates to:
  /// **'No syllabus is available for this exam yet.'**
  String get revisionNoSyllabus;

  /// No description provided for @revisionRecent.
  ///
  /// In en, this message translates to:
  /// **'Recently viewed'**
  String get revisionRecent;

  /// No description provided for @revisionBookmarked.
  ///
  /// In en, this message translates to:
  /// **'Bookmarked'**
  String get revisionBookmarked;

  /// No description provided for @revisionAll.
  ///
  /// In en, this message translates to:
  /// **'All'**
  String get revisionAll;

  /// No description provided for @revisionSubjects.
  ///
  /// In en, this message translates to:
  /// **'Subjects'**
  String get revisionSubjects;

  /// No description provided for @revisionProgress.
  ///
  /// In en, this message translates to:
  /// **'{revised}/{total} chapters revised'**
  String revisionProgress(int revised, int total);

  /// No description provided for @revisionRevised.
  ///
  /// In en, this message translates to:
  /// **'Revised'**
  String get revisionRevised;

  /// No description provided for @revisionReady.
  ///
  /// In en, this message translates to:
  /// **'Ready to read'**
  String get revisionReady;

  /// No description provided for @revisionNotReadyShort.
  ///
  /// In en, this message translates to:
  /// **'Prepare on first open'**
  String get revisionNotReadyShort;

  /// No description provided for @revisionNoResults.
  ///
  /// In en, this message translates to:
  /// **'Nothing found. Try another word.'**
  String get revisionNoResults;

  /// No description provided for @revisionLibraryEmpty.
  ///
  /// In en, this message translates to:
  /// **'No revision chapters yet. Open any chapter in Quick Revision and it appears here.'**
  String get revisionLibraryEmpty;

  /// No description provided for @revisionBookmark.
  ///
  /// In en, this message translates to:
  /// **'Bookmark chapter'**
  String get revisionBookmark;

  /// No description provided for @revisionRemoveBookmark.
  ///
  /// In en, this message translates to:
  /// **'Remove bookmark'**
  String get revisionRemoveBookmark;

  /// No description provided for @revisionNotReadyTitle.
  ///
  /// In en, this message translates to:
  /// **'Revision for this chapter is not ready yet'**
  String get revisionNotReadyTitle;

  /// No description provided for @revisionNotReadyBody.
  ///
  /// In en, this message translates to:
  /// **'Prepare it now: it is written for this chapter and subject, checked automatically, and then shared with every student — next time it opens instantly.'**
  String get revisionNotReadyBody;

  /// No description provided for @revisionNotPublished.
  ///
  /// In en, this message translates to:
  /// **'The revision could not be prepared completely, so nothing was published. Please try again.'**
  String get revisionNotPublished;

  /// No description provided for @revisionPrepare.
  ///
  /// In en, this message translates to:
  /// **'Prepare revision'**
  String get revisionPrepare;

  /// No description provided for @revisionPreparing.
  ///
  /// In en, this message translates to:
  /// **'Preparing your revision…'**
  String get revisionPreparing;

  /// No description provided for @revisionPreparingHint.
  ///
  /// In en, this message translates to:
  /// **'Writing and checking formulas, examples and key points. This can take a minute.'**
  String get revisionPreparingHint;

  /// No description provided for @revisionReviewed.
  ///
  /// In en, this message translates to:
  /// **'Reviewed'**
  String get revisionReviewed;

  /// No description provided for @revisionAutoChecked.
  ///
  /// In en, this message translates to:
  /// **'Automatically checked'**
  String get revisionAutoChecked;

  /// No description provided for @revisionMarkRevised.
  ///
  /// In en, this message translates to:
  /// **'Mark chapter as revised'**
  String get revisionMarkRevised;

  /// No description provided for @revisionRevisedDone.
  ///
  /// In en, this message translates to:
  /// **'Revised — tap to undo'**
  String get revisionRevisedDone;

  /// No description provided for @revisionLibraryTitle.
  ///
  /// In en, this message translates to:
  /// **'{category} Quick Revision'**
  String revisionLibraryTitle(String category);

  /// No description provided for @revisionCount.
  ///
  /// In en, this message translates to:
  /// **'{count, plural, =0{No chapters} =1{1 chapter} other{{count} chapters}}'**
  String revisionCount(int count);

  /// No description provided for @revOverview.
  ///
  /// In en, this message translates to:
  /// **'Chapter overview'**
  String get revOverview;

  /// No description provided for @revDefinitions.
  ///
  /// In en, this message translates to:
  /// **'Important definitions'**
  String get revDefinitions;

  /// No description provided for @revConcepts.
  ///
  /// In en, this message translates to:
  /// **'Key concepts and rules'**
  String get revConcepts;

  /// No description provided for @revRules.
  ///
  /// In en, this message translates to:
  /// **'Grammar rules'**
  String get revRules;

  /// No description provided for @revFormulas.
  ///
  /// In en, this message translates to:
  /// **'Important formulas'**
  String get revFormulas;

  /// No description provided for @revReactions.
  ///
  /// In en, this message translates to:
  /// **'Important reactions'**
  String get revReactions;

  /// No description provided for @revSolvedExamples.
  ///
  /// In en, this message translates to:
  /// **'Solved examples'**
  String get revSolvedExamples;

  /// No description provided for @revDifferences.
  ///
  /// In en, this message translates to:
  /// **'Important differences'**
  String get revDifferences;

  /// No description provided for @revDiagram.
  ///
  /// In en, this message translates to:
  /// **'Labelled diagram'**
  String get revDiagram;

  /// No description provided for @revImportantFacts.
  ///
  /// In en, this message translates to:
  /// **'Important facts'**
  String get revImportantFacts;

  /// No description provided for @revVocabulary.
  ///
  /// In en, this message translates to:
  /// **'Vocabulary'**
  String get revVocabulary;

  /// No description provided for @revTricks.
  ///
  /// In en, this message translates to:
  /// **'Tricks and shortcuts'**
  String get revTricks;

  /// No description provided for @revConfusions.
  ///
  /// In en, this message translates to:
  /// **'Commonly confused'**
  String get revConfusions;

  /// No description provided for @revMistakes.
  ///
  /// In en, this message translates to:
  /// **'Common mistakes'**
  String get revMistakes;

  /// No description provided for @revExamPoints.
  ///
  /// In en, this message translates to:
  /// **'Exam-oriented points'**
  String get revExamPoints;

  /// No description provided for @revLastMinute.
  ///
  /// In en, this message translates to:
  /// **'Last-minute revision'**
  String get revLastMinute;

  /// No description provided for @revQuiz.
  ///
  /// In en, this message translates to:
  /// **'Rapid revision quiz'**
  String get revQuiz;

  /// No description provided for @revQuizScore.
  ///
  /// In en, this message translates to:
  /// **'{correct} of {answered} correct'**
  String revQuizScore(int correct, int answered);

  /// No description provided for @revisionOutdated.
  ///
  /// In en, this message translates to:
  /// **'This revision was prepared in an older format. You can keep reading it or get the updated version.'**
  String get revisionOutdated;

  /// No description provided for @revisionUpdateFormat.
  ///
  /// In en, this message translates to:
  /// **'Get updated version'**
  String get revisionUpdateFormat;

  /// No description provided for @revisionUpdating.
  ///
  /// In en, this message translates to:
  /// **'Preparing the updated version…'**
  String get revisionUpdating;

  /// No description provided for @revAsOf.
  ///
  /// In en, this message translates to:
  /// **'Time-sensitive facts as of {date}'**
  String revAsOf(String date);

  /// No description provided for @revCorrectExample.
  ///
  /// In en, this message translates to:
  /// **'Correct'**
  String get revCorrectExample;

  /// No description provided for @revIncorrectExample.
  ///
  /// In en, this message translates to:
  /// **'Incorrect'**
  String get revIncorrectExample;

  /// No description provided for @revMeaning.
  ///
  /// In en, this message translates to:
  /// **'Meaning'**
  String get revMeaning;

  /// No description provided for @revSymbols.
  ///
  /// In en, this message translates to:
  /// **'Symbols'**
  String get revSymbols;

  /// No description provided for @revConditions.
  ///
  /// In en, this message translates to:
  /// **'Conditions'**
  String get revConditions;

  /// No description provided for @revExample.
  ///
  /// In en, this message translates to:
  /// **'Example'**
  String get revExample;

  /// No description provided for @revAnswer.
  ///
  /// In en, this message translates to:
  /// **'Answer'**
  String get revAnswer;

  /// No description provided for @revShortcut.
  ///
  /// In en, this message translates to:
  /// **'Shortcut'**
  String get revShortcut;

  /// No description provided for @learnSubtitle.
  ///
  /// In en, this message translates to:
  /// **'Learn with instant feedback. Questions you have not seen come first.'**
  String get learnSubtitle;

  /// No description provided for @learnStage.
  ///
  /// In en, this message translates to:
  /// **'Exam stage'**
  String get learnStage;

  /// No description provided for @learnAllStages.
  ///
  /// In en, this message translates to:
  /// **'All levels'**
  String get learnAllStages;

  /// No description provided for @learnMode.
  ///
  /// In en, this message translates to:
  /// **'Practice mode'**
  String get learnMode;

  /// No description provided for @learnModeChapter.
  ///
  /// In en, this message translates to:
  /// **'Chapter-wise'**
  String get learnModeChapter;

  /// No description provided for @learnModeSubject.
  ///
  /// In en, this message translates to:
  /// **'Subject-wise'**
  String get learnModeSubject;

  /// No description provided for @learnModeMixed.
  ///
  /// In en, this message translates to:
  /// **'Mixed'**
  String get learnModeMixed;

  /// No description provided for @learnModeWeak.
  ///
  /// In en, this message translates to:
  /// **'Weak topics'**
  String get learnModeWeak;

  /// No description provided for @learnModeWrong.
  ///
  /// In en, this message translates to:
  /// **'Wrong questions'**
  String get learnModeWrong;

  /// No description provided for @learnModeBookmarked.
  ///
  /// In en, this message translates to:
  /// **'Bookmarked'**
  String get learnModeBookmarked;

  /// No description provided for @learnSubject.
  ///
  /// In en, this message translates to:
  /// **'Subject'**
  String get learnSubject;

  /// No description provided for @learnChapter.
  ///
  /// In en, this message translates to:
  /// **'Chapter'**
  String get learnChapter;

  /// No description provided for @learnAllSubjects.
  ///
  /// In en, this message translates to:
  /// **'All subjects'**
  String get learnAllSubjects;

  /// No description provided for @learnDifficulty.
  ///
  /// In en, this message translates to:
  /// **'Difficulty'**
  String get learnDifficulty;

  /// No description provided for @learnEasy.
  ///
  /// In en, this message translates to:
  /// **'Easy'**
  String get learnEasy;

  /// No description provided for @learnIntermediate.
  ///
  /// In en, this message translates to:
  /// **'Intermediate'**
  String get learnIntermediate;

  /// No description provided for @learnAdvanced.
  ///
  /// In en, this message translates to:
  /// **'Advanced'**
  String get learnAdvanced;

  /// No description provided for @learnMixed.
  ///
  /// In en, this message translates to:
  /// **'Mixed'**
  String get learnMixed;

  /// No description provided for @learnCount.
  ///
  /// In en, this message translates to:
  /// **'Number of questions'**
  String get learnCount;

  /// No description provided for @learnAvailable.
  ///
  /// In en, this message translates to:
  /// **'{count} approved questions'**
  String learnAvailable(int count);

  /// No description provided for @learnStart.
  ///
  /// In en, this message translates to:
  /// **'Start practice'**
  String get learnStart;

  /// No description provided for @learnExhaustedTitle.
  ///
  /// In en, this message translates to:
  /// **'No new questions left'**
  String get learnExhaustedTitle;

  /// No description provided for @learnExhaustedBody.
  ///
  /// In en, this message translates to:
  /// **'You have attempted every stored question for this selection. You can revise questions you attempted before, or choose another topic.'**
  String get learnExhaustedBody;

  /// No description provided for @learnRevise.
  ///
  /// In en, this message translates to:
  /// **'Revise earlier questions'**
  String get learnRevise;

  /// No description provided for @learnOtherTopic.
  ///
  /// In en, this message translates to:
  /// **'Choose another topic'**
  String get learnOtherTopic;

  /// No description provided for @learnNoWeak.
  ///
  /// In en, this message translates to:
  /// **'No weak topics yet. A topic counts as weak only after at least {count} attempts with low accuracy.'**
  String learnNoWeak(int count);

  /// No description provided for @learnEmptyWrong.
  ///
  /// In en, this message translates to:
  /// **'No wrong answers to revise yet.'**
  String get learnEmptyWrong;

  /// No description provided for @learnEmptyBookmarked.
  ///
  /// In en, this message translates to:
  /// **'No bookmarked questions yet.'**
  String get learnEmptyBookmarked;

  /// No description provided for @learnBankEmpty.
  ///
  /// In en, this message translates to:
  /// **'No approved questions for this selection yet. Try another chapter, level or language.'**
  String get learnBankEmpty;

  /// No description provided for @learnShortBy.
  ///
  /// In en, this message translates to:
  /// **'Only {count} new questions were available, so this set is shorter.'**
  String learnShortBy(int count);

  /// No description provided for @learnQuestionOf.
  ///
  /// In en, this message translates to:
  /// **'Question {current} of {total}'**
  String learnQuestionOf(int current, int total);

  /// No description provided for @learnCheck.
  ///
  /// In en, this message translates to:
  /// **'Check answer'**
  String get learnCheck;

  /// No description provided for @learnCorrect.
  ///
  /// In en, this message translates to:
  /// **'Correct!'**
  String get learnCorrect;

  /// No description provided for @learnIncorrect.
  ///
  /// In en, this message translates to:
  /// **'Incorrect'**
  String get learnIncorrect;

  /// No description provided for @learnCorrectAnswer.
  ///
  /// In en, this message translates to:
  /// **'Correct answer: {option}'**
  String learnCorrectAnswer(String option);

  /// No description provided for @learnExplanation.
  ///
  /// In en, this message translates to:
  /// **'Explanation'**
  String get learnExplanation;

  /// No description provided for @learnSteps.
  ///
  /// In en, this message translates to:
  /// **'Steps'**
  String get learnSteps;

  /// No description provided for @learnFormula.
  ///
  /// In en, this message translates to:
  /// **'Formula'**
  String get learnFormula;

  /// No description provided for @learnConcept.
  ///
  /// In en, this message translates to:
  /// **'Concept'**
  String get learnConcept;

  /// No description provided for @learnTip.
  ///
  /// In en, this message translates to:
  /// **'Tip'**
  String get learnTip;

  /// No description provided for @learnWhyWrong.
  ///
  /// In en, this message translates to:
  /// **'Why the other options are wrong'**
  String get learnWhyWrong;

  /// No description provided for @learnNext.
  ///
  /// In en, this message translates to:
  /// **'Next question'**
  String get learnNext;

  /// No description provided for @learnPrevious.
  ///
  /// In en, this message translates to:
  /// **'Previous'**
  String get learnPrevious;

  /// No description provided for @learnFinish.
  ///
  /// In en, this message translates to:
  /// **'Finish'**
  String get learnFinish;

  /// No description provided for @learnBookmark.
  ///
  /// In en, this message translates to:
  /// **'Bookmark'**
  String get learnBookmark;

  /// No description provided for @learnRemoveBookmark.
  ///
  /// In en, this message translates to:
  /// **'Remove bookmark'**
  String get learnRemoveBookmark;

  /// No description provided for @learnExitTitle.
  ///
  /// In en, this message translates to:
  /// **'Leave practice?'**
  String get learnExitTitle;

  /// No description provided for @learnExitBody.
  ///
  /// In en, this message translates to:
  /// **'Your answers so far are saved in your practice history.'**
  String get learnExitBody;

  /// No description provided for @learnLeave.
  ///
  /// In en, this message translates to:
  /// **'Leave'**
  String get learnLeave;

  /// No description provided for @learnStay.
  ///
  /// In en, this message translates to:
  /// **'Stay'**
  String get learnStay;

  /// No description provided for @learnSummaryTitle.
  ///
  /// In en, this message translates to:
  /// **'Practice summary'**
  String get learnSummaryTitle;

  /// No description provided for @learnAttempted.
  ///
  /// In en, this message translates to:
  /// **'Attempted'**
  String get learnAttempted;

  /// No description provided for @learnCorrectLabel.
  ///
  /// In en, this message translates to:
  /// **'Correct'**
  String get learnCorrectLabel;

  /// No description provided for @learnIncorrectLabel.
  ///
  /// In en, this message translates to:
  /// **'Incorrect'**
  String get learnIncorrectLabel;

  /// No description provided for @learnAccuracy.
  ///
  /// In en, this message translates to:
  /// **'Accuracy'**
  String get learnAccuracy;

  /// No description provided for @learnDone.
  ///
  /// In en, this message translates to:
  /// **'Done'**
  String get learnDone;

  /// No description provided for @learnPerformance.
  ///
  /// In en, this message translates to:
  /// **'Your practice performance'**
  String get learnPerformance;

  /// No description provided for @learnNoAttempts.
  ///
  /// In en, this message translates to:
  /// **'Answer a few questions to see your accuracy here.'**
  String get learnNoAttempts;

  /// No description provided for @learnWeakTopics.
  ///
  /// In en, this message translates to:
  /// **'Weak topics'**
  String get learnWeakTopics;

  /// No description provided for @learnBookmarkedCount.
  ///
  /// In en, this message translates to:
  /// **'{count} bookmarked'**
  String learnBookmarkedCount(int count);

  /// No description provided for @learnFrequentlyWrong.
  ///
  /// In en, this message translates to:
  /// **'{count} answered wrong more than once'**
  String learnFrequentlyWrong(int count);

  /// No description provided for @learnSelectChapter.
  ///
  /// In en, this message translates to:
  /// **'Select a chapter'**
  String get learnSelectChapter;

  /// No description provided for @learnSelectSubject.
  ///
  /// In en, this message translates to:
  /// **'Select a subject'**
  String get learnSelectSubject;

  /// No description provided for @notesStyleLabel.
  ///
  /// In en, this message translates to:
  /// **'Notes style'**
  String get notesStyleLabel;

  /// No description provided for @notesStyleStandard.
  ///
  /// In en, this message translates to:
  /// **'Standard (shared)'**
  String get notesStyleStandard;

  /// No description provided for @notesStyleShort.
  ///
  /// In en, this message translates to:
  /// **'Short notes'**
  String get notesStyleShort;

  /// No description provided for @notesStyleDetailed.
  ///
  /// In en, this message translates to:
  /// **'Detailed notes'**
  String get notesStyleDetailed;

  /// No description provided for @notesStyleExamFocused.
  ///
  /// In en, this message translates to:
  /// **'Exam-focused'**
  String get notesStyleExamFocused;

  /// No description provided for @notesStyleImportantQuestions.
  ///
  /// In en, this message translates to:
  /// **'Important questions'**
  String get notesStyleImportantQuestions;

  /// No description provided for @notesStyleQuickRevision.
  ///
  /// In en, this message translates to:
  /// **'Quick revision'**
  String get notesStyleQuickRevision;

  /// No description provided for @notesStylePersonalHint.
  ///
  /// In en, this message translates to:
  /// **'A personalised style makes your own copy and uses your notes quota. Standard notes are shared, so they are free when they already exist.'**
  String get notesStylePersonalHint;

  /// No description provided for @noInternet.
  ///
  /// In en, this message translates to:
  /// **'No internet connection'**
  String get noInternet;

  /// No description provided for @backOnline.
  ///
  /// In en, this message translates to:
  /// **'Back online'**
  String get backOnline;

  /// No description provided for @currentAffairs.
  ///
  /// In en, this message translates to:
  /// **'Current Affairs'**
  String get currentAffairs;

  /// No description provided for @currentAffairsSub.
  ///
  /// In en, this message translates to:
  /// **'Latest 6 months, verified'**
  String get currentAffairsSub;

  /// No description provided for @caArchive.
  ///
  /// In en, this message translates to:
  /// **'Archive'**
  String get caArchive;

  /// No description provided for @caLanguage.
  ///
  /// In en, this message translates to:
  /// **'Language'**
  String get caLanguage;

  /// No description provided for @caSearchHint.
  ///
  /// In en, this message translates to:
  /// **'Search current affairs'**
  String get caSearchHint;

  /// No description provided for @caClearSearch.
  ///
  /// In en, this message translates to:
  /// **'Clear search'**
  String get caClearSearch;

  /// No description provided for @caLastSixMonths.
  ///
  /// In en, this message translates to:
  /// **'Last 6 months'**
  String get caLastSixMonths;

  /// No description provided for @caWholeMonth.
  ///
  /// In en, this message translates to:
  /// **'Whole month'**
  String get caWholeMonth;

  /// No description provided for @caWeek.
  ///
  /// In en, this message translates to:
  /// **'Week {n}'**
  String caWeek(int n);

  /// No description provided for @caAllCategories.
  ///
  /// In en, this message translates to:
  /// **'All categories'**
  String get caAllCategories;

  /// No description provided for @caLoadError.
  ///
  /// In en, this message translates to:
  /// **'Could not load current affairs'**
  String get caLoadError;

  /// No description provided for @caEmptyTitle.
  ///
  /// In en, this message translates to:
  /// **'No current affairs here yet'**
  String get caEmptyTitle;

  /// No description provided for @caEmptyBody.
  ///
  /// In en, this message translates to:
  /// **'Only verified items with an official source are shown. Try another month or category.'**
  String get caEmptyBody;

  /// No description provided for @caArchiveEmpty.
  ///
  /// In en, this message translates to:
  /// **'No archived months yet'**
  String get caArchiveEmpty;

  /// No description provided for @caTranslationMissing.
  ///
  /// In en, this message translates to:
  /// **'Hindi version not available yet — shown in English.'**
  String get caTranslationMissing;

  /// No description provided for @caSource.
  ///
  /// In en, this message translates to:
  /// **'Source'**
  String get caSource;

  /// No description provided for @caCopyLink.
  ///
  /// In en, this message translates to:
  /// **'Copy link'**
  String get caCopyLink;

  /// No description provided for @caLinkCopied.
  ///
  /// In en, this message translates to:
  /// **'Link copied'**
  String get caLinkCopied;

  /// No description provided for @limitDailyMocksTitle.
  ///
  /// In en, this message translates to:
  /// **'Daily mock tests used'**
  String get limitDailyMocksTitle;

  /// No description provided for @limitDailyMocksBody.
  ///
  /// In en, this message translates to:
  /// **'Your plan allows {max} mock test(s) per day. Upgrade to Pro for unlimited mock tests, or come back tomorrow.'**
  String limitDailyMocksBody(int max);

  /// No description provided for @auditTitle.
  ///
  /// In en, this message translates to:
  /// **'Syllabus audit'**
  String get auditTitle;

  /// No description provided for @auditEntrySub.
  ///
  /// In en, this message translates to:
  /// **'Admin: coverage, gaps, titles, status and sources'**
  String get auditEntrySub;

  /// No description provided for @auditAll.
  ///
  /// In en, this message translates to:
  /// **'All'**
  String get auditAll;

  /// No description provided for @auditIssuesOnly.
  ///
  /// In en, this message translates to:
  /// **'With issues'**
  String get auditIssuesOnly;

  /// No description provided for @auditNothing.
  ///
  /// In en, this message translates to:
  /// **'Nothing to show'**
  String get auditNothing;

  /// No description provided for @auditCounts.
  ///
  /// In en, this message translates to:
  /// **'{chapters} chapters · {topics} topics · {leaves} final units'**
  String auditCounts(int chapters, int topics, int leaves);

  /// No description provided for @auditChapterCounts.
  ///
  /// In en, this message translates to:
  /// **'{topics} topics · {leaves} units'**
  String auditChapterCounts(int topics, int leaves);

  /// No description provided for @statusOfficial.
  ///
  /// In en, this message translates to:
  /// **'Official'**
  String get statusOfficial;

  /// No description provided for @statusSupplementary.
  ///
  /// In en, this message translates to:
  /// **'Supplementary'**
  String get statusSupplementary;

  /// No description provided for @statusUnverified.
  ///
  /// In en, this message translates to:
  /// **'Unverified'**
  String get statusUnverified;

  /// No description provided for @statusDraft.
  ///
  /// In en, this message translates to:
  /// **'Draft'**
  String get statusDraft;

  /// No description provided for @auditProblems.
  ///
  /// In en, this message translates to:
  /// **'Structural problems'**
  String get auditProblems;

  /// No description provided for @auditChapters.
  ///
  /// In en, this message translates to:
  /// **'Mapped chapters'**
  String get auditChapters;

  /// No description provided for @auditMissingChapters.
  ///
  /// In en, this message translates to:
  /// **'Library chapters not mapped for this exam'**
  String get auditMissingChapters;

  /// No description provided for @auditChaptersWithoutTopics.
  ///
  /// In en, this message translates to:
  /// **'Chapters without topics'**
  String get auditChaptersWithoutTopics;

  /// No description provided for @auditTopicsWithoutSubtopics.
  ///
  /// In en, this message translates to:
  /// **'Topics without subtopics'**
  String get auditTopicsWithoutSubtopics;

  /// No description provided for @auditTitleProblems.
  ///
  /// In en, this message translates to:
  /// **'English / Hindi title problems'**
  String get auditTitleProblems;

  /// No description provided for @auditDuplicates.
  ///
  /// In en, this message translates to:
  /// **'Repeated titles in a chapter (review)'**
  String get auditDuplicates;

  /// No description provided for @auditRepeatsParent.
  ///
  /// In en, this message translates to:
  /// **'Child repeats its parent’s title'**
  String get auditRepeatsParent;

  /// No description provided for @auditRetired.
  ///
  /// In en, this message translates to:
  /// **'Retired nodes (still resolve)'**
  String get auditRetired;

  /// No description provided for @auditSuperseded.
  ///
  /// In en, this message translates to:
  /// **'Superseded chapters'**
  String get auditSuperseded;

  /// No description provided for @auditNone.
  ///
  /// In en, this message translates to:
  /// **'None'**
  String get auditNone;

  /// No description provided for @auditSources.
  ///
  /// In en, this message translates to:
  /// **'Sources'**
  String get auditSources;

  /// No description provided for @auditUnknownSource.
  ///
  /// In en, this message translates to:
  /// **'Unknown source id'**
  String get auditUnknownSource;

  /// No description provided for @auditOfficialSource.
  ///
  /// In en, this message translates to:
  /// **'Official notification'**
  String get auditOfficialSource;

  /// No description provided for @auditSecondarySource.
  ///
  /// In en, this message translates to:
  /// **'Secondary reference (not proof of official syllabus)'**
  String get auditSecondarySource;

  /// No description provided for @caExam.
  ///
  /// In en, this message translates to:
  /// **'Exam'**
  String get caExam;

  /// No description provided for @caRefresh.
  ///
  /// In en, this message translates to:
  /// **'Refresh'**
  String get caRefresh;

  /// No description provided for @caCustomRange.
  ///
  /// In en, this message translates to:
  /// **'Custom range'**
  String get caCustomRange;

  /// No description provided for @caRangeTooLong.
  ///
  /// In en, this message translates to:
  /// **'A date range can cover at most 366 days.'**
  String get caRangeTooLong;

  /// No description provided for @caAllTopics.
  ///
  /// In en, this message translates to:
  /// **'All topics'**
  String get caAllTopics;

  /// No description provided for @caSelection.
  ///
  /// In en, this message translates to:
  /// **'Your selection'**
  String get caSelection;

  /// No description provided for @caClearSelection.
  ///
  /// In en, this message translates to:
  /// **'Clear'**
  String get caClearSelection;

  /// No description provided for @caRecordCount.
  ///
  /// In en, this message translates to:
  /// **'{count} verified records'**
  String caRecordCount(int count);

  /// No description provided for @caPeriodHint.
  ///
  /// In en, this message translates to:
  /// **'Choose a month, a week, several months or a date range to study.'**
  String get caPeriodHint;

  /// No description provided for @caActionNotes.
  ///
  /// In en, this message translates to:
  /// **'Study Notes'**
  String get caActionNotes;

  /// No description provided for @caActionRevision.
  ///
  /// In en, this message translates to:
  /// **'Quick Revision'**
  String get caActionRevision;

  /// No description provided for @caActionPractice.
  ///
  /// In en, this message translates to:
  /// **'Practice Questions'**
  String get caActionPractice;

  /// No description provided for @caActionMock.
  ///
  /// In en, this message translates to:
  /// **'Mock Test'**
  String get caActionMock;

  /// No description provided for @caPreparing.
  ///
  /// In en, this message translates to:
  /// **'Preparing from verified records… this can take a minute.'**
  String get caPreparing;

  /// No description provided for @caReusedNotes.
  ///
  /// In en, this message translates to:
  /// **'Already available — loading saved notes'**
  String get caReusedNotes;

  /// No description provided for @caReusedRevision.
  ///
  /// In en, this message translates to:
  /// **'Already available — loading saved revision'**
  String get caReusedRevision;

  /// No description provided for @caReusedQuestions.
  ///
  /// In en, this message translates to:
  /// **'Using questions already prepared for this selection'**
  String get caReusedQuestions;

  /// No description provided for @caErrNoRecords.
  ///
  /// In en, this message translates to:
  /// **'No verified current affairs match this selection.'**
  String get caErrNoRecords;

  /// No description provided for @caErrInsufficient.
  ///
  /// In en, this message translates to:
  /// **'Not enough verified current affairs for this. Choose a wider period or another category.'**
  String get caErrInsufficient;

  /// No description provided for @caErrTooLarge.
  ///
  /// In en, this message translates to:
  /// **'This selection has too many records. Narrow it to a week, a category or a topic.'**
  String get caErrTooLarge;

  /// No description provided for @caErrNoNewQuestions.
  ///
  /// In en, this message translates to:
  /// **'You have already practised every question for this selection. Choose another period or category.'**
  String get caErrNoNewQuestions;

  /// No description provided for @caErrGenerating.
  ///
  /// In en, this message translates to:
  /// **'This is being prepared for another student right now. Please try again in a minute.'**
  String get caErrGenerating;

  /// No description provided for @mockPatternUnderVerification.
  ///
  /// In en, this message translates to:
  /// **'Pattern Under Verification'**
  String get mockPatternUnderVerification;

  /// No description provided for @mockFullOnlyNote.
  ///
  /// In en, this message translates to:
  /// **'Mock Tests are full-length exams only. For subject-wise, chapter-wise or topic-wise tests, use Practice.'**
  String get mockFullOnlyNote;

  /// No description provided for @mockSelectExam.
  ///
  /// In en, this message translates to:
  /// **'Select your examination'**
  String get mockSelectExam;

  /// No description provided for @mockSelectStage.
  ///
  /// In en, this message translates to:
  /// **'Select exam stage'**
  String get mockSelectStage;

  /// No description provided for @mockVerifiedSource.
  ///
  /// In en, this message translates to:
  /// **'Verified from {title} · checked {date}'**
  String mockVerifiedSource(String title, String date);

  /// No description provided for @mockSectionalTiming.
  ///
  /// In en, this message translates to:
  /// **'Separate timer for each section'**
  String get mockSectionalTiming;

  /// No description provided for @mockOverallTiming.
  ///
  /// In en, this message translates to:
  /// **'One timer for the whole test'**
  String get mockOverallTiming;

  /// No description provided for @mockNegativeNone.
  ///
  /// In en, this message translates to:
  /// **'No negative marking'**
  String get mockNegativeNone;

  /// No description provided for @mockTestsAvailable.
  ///
  /// In en, this message translates to:
  /// **'Questions ready for a new test'**
  String get mockTestsAvailable;

  /// No description provided for @mockTestsNotReady.
  ///
  /// In en, this message translates to:
  /// **'Not enough approved questions yet'**
  String get mockTestsNotReady;

  /// No description provided for @mockLatestPerformance.
  ///
  /// In en, this message translates to:
  /// **'Latest performance'**
  String get mockLatestPerformance;

  /// No description provided for @mockInstructionsTitle.
  ///
  /// In en, this message translates to:
  /// **'Exam instructions'**
  String get mockInstructionsTitle;

  /// No description provided for @mockInstrQuestions.
  ///
  /// In en, this message translates to:
  /// **'Total questions'**
  String get mockInstrQuestions;

  /// No description provided for @mockInstrMarks.
  ///
  /// In en, this message translates to:
  /// **'Total marks'**
  String get mockInstrMarks;

  /// No description provided for @mockInstrDuration.
  ///
  /// In en, this message translates to:
  /// **'Duration'**
  String get mockInstrDuration;

  /// No description provided for @mockInstrLanguage.
  ///
  /// In en, this message translates to:
  /// **'Language'**
  String get mockInstrLanguage;

  /// No description provided for @mockInstrDistribution.
  ///
  /// In en, this message translates to:
  /// **'Subject-wise distribution'**
  String get mockInstrDistribution;

  /// No description provided for @mockInstrMarking.
  ///
  /// In en, this message translates to:
  /// **'Marking scheme'**
  String get mockInstrMarking;

  /// No description provided for @mockInstrImportant.
  ///
  /// In en, this message translates to:
  /// **'Important instructions'**
  String get mockInstrImportant;

  /// No description provided for @mockInstrMinutes.
  ///
  /// In en, this message translates to:
  /// **'{minutes} minutes'**
  String mockInstrMinutes(int minutes);

  /// No description provided for @mockInstrSectionRow.
  ///
  /// In en, this message translates to:
  /// **'{questions} Q · {marks} marks'**
  String mockInstrSectionRow(int questions, String marks);

  /// No description provided for @mockInstrCorrect.
  ///
  /// In en, this message translates to:
  /// **'Correct answer: +{marks}'**
  String mockInstrCorrect(String marks);

  /// No description provided for @mockInstrWrong.
  ///
  /// In en, this message translates to:
  /// **'Wrong answer: −{negative}'**
  String mockInstrWrong(String negative);

  /// No description provided for @mockInstrBlank.
  ///
  /// In en, this message translates to:
  /// **'Not answered: 0'**
  String get mockInstrBlank;

  /// No description provided for @mockInstr1.
  ///
  /// In en, this message translates to:
  /// **'The timer starts only after you confirm the start. The server keeps the time, and it keeps running if you leave the app.'**
  String get mockInstr1;

  /// No description provided for @mockInstr2.
  ///
  /// In en, this message translates to:
  /// **'When the time is over, the test is submitted automatically with your saved answers.'**
  String get mockInstr2;

  /// No description provided for @mockInstrSectional.
  ///
  /// In en, this message translates to:
  /// **'Each section has its own time. When it is over, the section closes and the next one opens. You cannot go back to a closed section.'**
  String get mockInstrSectional;

  /// No description provided for @mockInstrOverall.
  ///
  /// In en, this message translates to:
  /// **'You can move freely between all questions and sections.'**
  String get mockInstrOverall;

  /// No description provided for @mockInstr4.
  ///
  /// In en, this message translates to:
  /// **'Answers are saved automatically. Use Mark for Review for questions you want to check again.'**
  String get mockInstr4;

  /// No description provided for @mockInstr5.
  ///
  /// In en, this message translates to:
  /// **'Correct answers and explanations are shown only after you submit.'**
  String get mockInstr5;

  /// No description provided for @mockAcknowledge.
  ///
  /// In en, this message translates to:
  /// **'I have read and understood the examination instructions.'**
  String get mockAcknowledge;

  /// No description provided for @mockStartMockTest.
  ///
  /// In en, this message translates to:
  /// **'Start Mock Test'**
  String get mockStartMockTest;

  /// No description provided for @mockStartConfirmBody.
  ///
  /// In en, this message translates to:
  /// **'Are you sure you want to start this Full-Length Mock Test?'**
  String get mockStartConfirmBody;

  /// No description provided for @mockYesStart.
  ///
  /// In en, this message translates to:
  /// **'Yes, Start Test'**
  String get mockYesStart;

  /// No description provided for @mockQuestionOf.
  ///
  /// In en, this message translates to:
  /// **'Question {n} of {total}'**
  String mockQuestionOf(int n, int total);

  /// No description provided for @mockTimeRemaining.
  ///
  /// In en, this message translates to:
  /// **'Time Remaining: {time}'**
  String mockTimeRemaining(String time);

  /// No description provided for @mockSectionTime.
  ///
  /// In en, this message translates to:
  /// **'{section} · {time} left'**
  String mockSectionTime(String section, String time);

  /// No description provided for @mockPrevious.
  ///
  /// In en, this message translates to:
  /// **'Previous'**
  String get mockPrevious;

  /// No description provided for @mockNext.
  ///
  /// In en, this message translates to:
  /// **'Next'**
  String get mockNext;

  /// No description provided for @mockSaveNext.
  ///
  /// In en, this message translates to:
  /// **'Save & Next'**
  String get mockSaveNext;

  /// No description provided for @mockMarkReview.
  ///
  /// In en, this message translates to:
  /// **'Mark for Review'**
  String get mockMarkReview;

  /// No description provided for @mockUnmarkReview.
  ///
  /// In en, this message translates to:
  /// **'Unmark Review'**
  String get mockUnmarkReview;

  /// No description provided for @mockClearResponse.
  ///
  /// In en, this message translates to:
  /// **'Clear Response'**
  String get mockClearResponse;

  /// No description provided for @mockSubmitTest.
  ///
  /// In en, this message translates to:
  /// **'Submit Test'**
  String get mockSubmitTest;

  /// No description provided for @mockQuestionMarks.
  ///
  /// In en, this message translates to:
  /// **'+{marks} / −{negative}'**
  String mockQuestionMarks(String marks, String negative);

  /// No description provided for @cbtAnsweredMarked.
  ///
  /// In en, this message translates to:
  /// **'Answered & Marked for Review'**
  String get cbtAnsweredMarked;

  /// No description provided for @mockSaveOffline.
  ///
  /// In en, this message translates to:
  /// **'Not saved yet — no connection. Your answers are kept here and will be saved when the connection returns.'**
  String get mockSaveOffline;

  /// No description provided for @mockSubmitConfirmTitle.
  ///
  /// In en, this message translates to:
  /// **'Submit test?'**
  String get mockSubmitConfirmTitle;

  /// No description provided for @mockSubmitConfirmBody.
  ///
  /// In en, this message translates to:
  /// **'Are you sure you want to submit your Full-Length Mock Test? You will not be able to change your answers after submission.'**
  String get mockSubmitConfirmBody;

  /// No description provided for @mockContinueTest.
  ///
  /// In en, this message translates to:
  /// **'Continue Test'**
  String get mockContinueTest;

  /// No description provided for @mockFinalSubmit.
  ///
  /// In en, this message translates to:
  /// **'Final Submit'**
  String get mockFinalSubmit;

  /// No description provided for @mockSumTotal.
  ///
  /// In en, this message translates to:
  /// **'Total questions'**
  String get mockSumTotal;

  /// No description provided for @mockSumAnswered.
  ///
  /// In en, this message translates to:
  /// **'Answered'**
  String get mockSumAnswered;

  /// No description provided for @mockSumNotAnswered.
  ///
  /// In en, this message translates to:
  /// **'Not Answered'**
  String get mockSumNotAnswered;

  /// No description provided for @mockSumMarked.
  ///
  /// In en, this message translates to:
  /// **'Marked for Review'**
  String get mockSumMarked;

  /// No description provided for @mockSumNotVisited.
  ///
  /// In en, this message translates to:
  /// **'Not Visited'**
  String get mockSumNotVisited;

  /// No description provided for @mockTimeUpSubmitting.
  ///
  /// In en, this message translates to:
  /// **'Time is over. Submitting your test…'**
  String get mockTimeUpSubmitting;

  /// No description provided for @mockSubmitFailedRetry.
  ///
  /// In en, this message translates to:
  /// **'Your test could not be submitted yet. Your saved answers are safe on the server. Check your connection and try again.'**
  String get mockSubmitFailedRetry;

  /// No description provided for @mockClosedBody.
  ///
  /// In en, this message translates to:
  /// **'This test has already been submitted.'**
  String get mockClosedBody;

  /// No description provided for @mockLeaveTitle.
  ///
  /// In en, this message translates to:
  /// **'Leave the test?'**
  String get mockLeaveTitle;

  /// No description provided for @mockLeaveBody.
  ///
  /// In en, this message translates to:
  /// **'Your answers are saved and the timer keeps running. You can resume from Mock Tests.'**
  String get mockLeaveBody;

  /// No description provided for @mockLeave.
  ///
  /// In en, this message translates to:
  /// **'Leave'**
  String get mockLeave;

  /// No description provided for @mockResultTitle.
  ///
  /// In en, this message translates to:
  /// **'Scorecard'**
  String get mockResultTitle;

  /// No description provided for @mockFinalScore.
  ///
  /// In en, this message translates to:
  /// **'Final score'**
  String get mockFinalScore;

  /// No description provided for @mockMaxMarks.
  ///
  /// In en, this message translates to:
  /// **'Maximum marks'**
  String get mockMaxMarks;

  /// No description provided for @mockMarksObtained.
  ///
  /// In en, this message translates to:
  /// **'Marks for correct answers'**
  String get mockMarksObtained;

  /// No description provided for @mockNegativeMarks.
  ///
  /// In en, this message translates to:
  /// **'Negative marks'**
  String get mockNegativeMarks;

  /// No description provided for @mockAttempted.
  ///
  /// In en, this message translates to:
  /// **'Attempted'**
  String get mockAttempted;

  /// No description provided for @mockCorrect.
  ///
  /// In en, this message translates to:
  /// **'Correct'**
  String get mockCorrect;

  /// No description provided for @mockIncorrect.
  ///
  /// In en, this message translates to:
  /// **'Incorrect'**
  String get mockIncorrect;

  /// No description provided for @mockUnattempted.
  ///
  /// In en, this message translates to:
  /// **'Unattempted'**
  String get mockUnattempted;

  /// No description provided for @mockAccuracy.
  ///
  /// In en, this message translates to:
  /// **'Accuracy'**
  String get mockAccuracy;

  /// No description provided for @mockTimeTaken.
  ///
  /// In en, this message translates to:
  /// **'Time taken'**
  String get mockTimeTaken;

  /// No description provided for @mockCompletion.
  ///
  /// In en, this message translates to:
  /// **'Completion'**
  String get mockCompletion;

  /// No description provided for @mockCompletedManual.
  ///
  /// In en, this message translates to:
  /// **'Submitted'**
  String get mockCompletedManual;

  /// No description provided for @mockCompletedAuto.
  ///
  /// In en, this message translates to:
  /// **'Auto-submitted (time over)'**
  String get mockCompletedAuto;

  /// No description provided for @mockSectionAnalysis.
  ///
  /// In en, this message translates to:
  /// **'Section-wise analysis'**
  String get mockSectionAnalysis;

  /// No description provided for @mockSectionStats.
  ///
  /// In en, this message translates to:
  /// **'{attempted}/{total} attempted · {correct} correct · {incorrect} wrong · {unattempted} skipped'**
  String mockSectionStats(
    int attempted,
    int total,
    int correct,
    int incorrect,
    int unattempted,
  );

  /// No description provided for @mockSectionMarks.
  ///
  /// In en, this message translates to:
  /// **'{score} / {max} marks · {accuracy}% accuracy'**
  String mockSectionMarks(String score, String max, String accuracy);

  /// No description provided for @mockPerformanceAnalysis.
  ///
  /// In en, this message translates to:
  /// **'Performance analysis'**
  String get mockPerformanceAnalysis;

  /// No description provided for @mockAiSummary.
  ///
  /// In en, this message translates to:
  /// **'AI summary of this attempt'**
  String get mockAiSummary;

  /// No description provided for @mockRuleBased.
  ///
  /// In en, this message translates to:
  /// **'Based only on your answers in this test.'**
  String get mockRuleBased;

  /// No description provided for @mockAnalysisUnavailable.
  ///
  /// In en, this message translates to:
  /// **'The analysis could not be loaded. Your score is not affected.'**
  String get mockAnalysisUnavailable;

  /// No description provided for @mockStrong.
  ///
  /// In en, this message translates to:
  /// **'Strong areas'**
  String get mockStrong;

  /// No description provided for @mockWeak.
  ///
  /// In en, this message translates to:
  /// **'Needs work'**
  String get mockWeak;

  /// No description provided for @mockInsLowAccuracy.
  ///
  /// In en, this message translates to:
  /// **'Accuracy is {value}%. Fewer guesses can save negative marks.'**
  String mockInsLowAccuracy(String value);

  /// No description provided for @mockInsHighAccuracy.
  ///
  /// In en, this message translates to:
  /// **'Accuracy is {value}% — your attempted answers are reliable.'**
  String mockInsHighAccuracy(String value);

  /// No description provided for @mockInsLowAttempt.
  ///
  /// In en, this message translates to:
  /// **'You attempted {value}% of the questions.'**
  String mockInsLowAttempt(String value);

  /// No description provided for @mockInsNegative.
  ///
  /// In en, this message translates to:
  /// **'You lost {value} marks to negative marking.'**
  String mockInsNegative(String value);

  /// No description provided for @mockInsTimeRanOut.
  ///
  /// In en, this message translates to:
  /// **'Time ran out before you submitted.'**
  String get mockInsTimeRanOut;

  /// No description provided for @mockInsFinishedEarly.
  ///
  /// In en, this message translates to:
  /// **'You used only {value}% of the time and left questions unanswered.'**
  String mockInsFinishedEarly(String value);

  /// No description provided for @mockInsNoAttempts.
  ///
  /// In en, this message translates to:
  /// **'No questions were attempted.'**
  String get mockInsNoAttempts;

  /// No description provided for @mockRevisionTitle.
  ///
  /// In en, this message translates to:
  /// **'Quick Revision for you'**
  String get mockRevisionTitle;

  /// No description provided for @mockRevisionReason.
  ///
  /// In en, this message translates to:
  /// **'{incorrect} wrong of {attempted} attempted ({accuracy}% accuracy)'**
  String mockRevisionReason(int incorrect, int attempted, String accuracy);

  /// No description provided for @mockOpenRevision.
  ///
  /// In en, this message translates to:
  /// **'Quick Revision'**
  String get mockOpenRevision;

  /// No description provided for @mockOpenNotes.
  ///
  /// In en, this message translates to:
  /// **'Study notes'**
  String get mockOpenNotes;

  /// No description provided for @mockPractiseTopic.
  ///
  /// In en, this message translates to:
  /// **'Practice'**
  String get mockPractiseTopic;

  /// No description provided for @mockNoWeakTopics.
  ///
  /// In en, this message translates to:
  /// **'No weak topics in this attempt.'**
  String get mockNoWeakTopics;

  /// No description provided for @mockViewReview.
  ///
  /// In en, this message translates to:
  /// **'Answer review'**
  String get mockViewReview;

  /// No description provided for @mockBackToMocks.
  ///
  /// In en, this message translates to:
  /// **'Back to Mock Tests'**
  String get mockBackToMocks;

  /// No description provided for @mockViewResult.
  ///
  /// In en, this message translates to:
  /// **'View result'**
  String get mockViewResult;

  /// No description provided for @mockNoAttemptYet.
  ///
  /// In en, this message translates to:
  /// **'No attempt submitted yet.'**
  String get mockNoAttemptYet;

  /// No description provided for @errorAccountSuspended.
  ///
  /// In en, this message translates to:
  /// **'This account is suspended. Please contact support.'**
  String get errorAccountSuspended;

  /// No description provided for @previous.
  ///
  /// In en, this message translates to:
  /// **'Previous'**
  String get previous;

  /// No description provided for @adminDashboardTitle.
  ///
  /// In en, this message translates to:
  /// **'Admin Dashboard'**
  String get adminDashboardTitle;

  /// No description provided for @adminEntrySub.
  ///
  /// In en, this message translates to:
  /// **'Users, roles, exam patterns and live statistics'**
  String get adminEntrySub;

  /// No description provided for @adminDeniedTitle.
  ///
  /// In en, this message translates to:
  /// **'Admins only'**
  String get adminDeniedTitle;

  /// No description provided for @adminDeniedBody.
  ///
  /// In en, this message translates to:
  /// **'Your account does not have access to this page.'**
  String get adminDeniedBody;

  /// No description provided for @adminFullAccess.
  ///
  /// In en, this message translates to:
  /// **'Full access'**
  String get adminFullAccess;

  /// No description provided for @adminOverview.
  ///
  /// In en, this message translates to:
  /// **'Overview'**
  String get adminOverview;

  /// No description provided for @adminManage.
  ///
  /// In en, this message translates to:
  /// **'Manage'**
  String get adminManage;

  /// No description provided for @adminRoleSuper.
  ///
  /// In en, this message translates to:
  /// **'Super Admin'**
  String get adminRoleSuper;

  /// No description provided for @adminRoleAdmin.
  ///
  /// In en, this message translates to:
  /// **'Admin'**
  String get adminRoleAdmin;

  /// No description provided for @adminRoleUser.
  ///
  /// In en, this message translates to:
  /// **'Student'**
  String get adminRoleUser;

  /// No description provided for @adminStatusActive.
  ///
  /// In en, this message translates to:
  /// **'Active'**
  String get adminStatusActive;

  /// No description provided for @adminStatusSuspended.
  ///
  /// In en, this message translates to:
  /// **'Suspended'**
  String get adminStatusSuspended;

  /// No description provided for @adminUsersTitle.
  ///
  /// In en, this message translates to:
  /// **'Users & roles'**
  String get adminUsersTitle;

  /// No description provided for @adminUsersSub.
  ///
  /// In en, this message translates to:
  /// **'Search accounts, assign Admin, suspend'**
  String get adminUsersSub;

  /// No description provided for @adminPatternsTitle.
  ///
  /// In en, this message translates to:
  /// **'Exam patterns'**
  String get adminPatternsTitle;

  /// No description provided for @adminPatternsSub.
  ///
  /// In en, this message translates to:
  /// **'Verification status of every exam stage'**
  String get adminPatternsSub;

  /// No description provided for @adminPatternsHelp.
  ///
  /// In en, this message translates to:
  /// **'Only verified patterns with verified marking can run full-length mock tests. Patterns are updated in the backend research file.'**
  String get adminPatternsHelp;

  /// No description provided for @adminActivityTitle.
  ///
  /// In en, this message translates to:
  /// **'Admin activity'**
  String get adminActivityTitle;

  /// No description provided for @adminActivitySub.
  ///
  /// In en, this message translates to:
  /// **'Role and account status changes'**
  String get adminActivitySub;

  /// No description provided for @adminStudentPreview.
  ///
  /// In en, this message translates to:
  /// **'Open student app'**
  String get adminStudentPreview;

  /// No description provided for @adminStudentPreviewSub.
  ///
  /// In en, this message translates to:
  /// **'Use the app as a student with this account'**
  String get adminStudentPreviewSub;

  /// No description provided for @adminStatUsers.
  ///
  /// In en, this message translates to:
  /// **'Registered users'**
  String get adminStatUsers;

  /// No description provided for @adminStatActive.
  ///
  /// In en, this message translates to:
  /// **'Active (30 days)'**
  String get adminStatActive;

  /// No description provided for @adminStatAdmins.
  ///
  /// In en, this message translates to:
  /// **'Admins'**
  String get adminStatAdmins;

  /// No description provided for @adminStatSuspended.
  ///
  /// In en, this message translates to:
  /// **'Suspended'**
  String get adminStatSuspended;

  /// No description provided for @adminStatExams.
  ///
  /// In en, this message translates to:
  /// **'Exams'**
  String get adminStatExams;

  /// No description provided for @adminStatPatterns.
  ///
  /// In en, this message translates to:
  /// **'Patterns ready / total'**
  String get adminStatPatterns;

  /// No description provided for @adminStatBankApproved.
  ///
  /// In en, this message translates to:
  /// **'Approved questions'**
  String get adminStatBankApproved;

  /// No description provided for @adminStatBankPending.
  ///
  /// In en, this message translates to:
  /// **'Questions to review'**
  String get adminStatBankPending;

  /// No description provided for @adminStatMockAttempts.
  ///
  /// In en, this message translates to:
  /// **'Full mocks completed / started'**
  String get adminStatMockAttempts;

  /// No description provided for @adminStatAiCalls.
  ///
  /// In en, this message translates to:
  /// **'AI calls (24 h)'**
  String get adminStatAiCalls;

  /// No description provided for @adminPermQuestions.
  ///
  /// In en, this message translates to:
  /// **'Question bank'**
  String get adminPermQuestions;

  /// No description provided for @adminPermPapers.
  ///
  /// In en, this message translates to:
  /// **'Mock papers'**
  String get adminPermPapers;

  /// No description provided for @adminPermPatterns.
  ///
  /// In en, this message translates to:
  /// **'Exam patterns'**
  String get adminPermPatterns;

  /// No description provided for @adminPermContent.
  ///
  /// In en, this message translates to:
  /// **'Notes & revision'**
  String get adminPermContent;

  /// No description provided for @adminPermAnalytics.
  ///
  /// In en, this message translates to:
  /// **'Analytics'**
  String get adminPermAnalytics;

  /// No description provided for @adminPermUsers.
  ///
  /// In en, this message translates to:
  /// **'View users'**
  String get adminPermUsers;

  /// No description provided for @adminPermissionsTitle.
  ///
  /// In en, this message translates to:
  /// **'Admin permissions'**
  String get adminPermissionsTitle;

  /// No description provided for @adminUserSearchHint.
  ///
  /// In en, this message translates to:
  /// **'Name, email or mobile'**
  String get adminUserSearchHint;

  /// No description provided for @adminFilterAll.
  ///
  /// In en, this message translates to:
  /// **'All'**
  String get adminFilterAll;

  /// No description provided for @adminNoUsers.
  ///
  /// In en, this message translates to:
  /// **'No matching users'**
  String get adminNoUsers;

  /// No description provided for @adminUsersCount.
  ///
  /// In en, this message translates to:
  /// **'{count} users'**
  String adminUsersCount(int count);

  /// No description provided for @adminManageUser.
  ///
  /// In en, this message translates to:
  /// **'Manage user'**
  String get adminManageUser;

  /// No description provided for @adminMakeAdmin.
  ///
  /// In en, this message translates to:
  /// **'Make Admin…'**
  String get adminMakeAdmin;

  /// No description provided for @adminEditPermissions.
  ///
  /// In en, this message translates to:
  /// **'Edit permissions…'**
  String get adminEditPermissions;

  /// No description provided for @adminMakeSuper.
  ///
  /// In en, this message translates to:
  /// **'Make Super Admin'**
  String get adminMakeSuper;

  /// No description provided for @adminRevoke.
  ///
  /// In en, this message translates to:
  /// **'Revoke admin access'**
  String get adminRevoke;

  /// No description provided for @adminSuspend.
  ///
  /// In en, this message translates to:
  /// **'Suspend account'**
  String get adminSuspend;

  /// No description provided for @adminReactivate.
  ///
  /// In en, this message translates to:
  /// **'Reactivate account'**
  String get adminReactivate;

  /// No description provided for @adminConfirm.
  ///
  /// In en, this message translates to:
  /// **'Confirm'**
  String get adminConfirm;

  /// No description provided for @adminSaved.
  ///
  /// In en, this message translates to:
  /// **'Saved'**
  String get adminSaved;

  /// No description provided for @adminErrLastSuper.
  ///
  /// In en, this message translates to:
  /// **'The last active Super Admin cannot be removed or suspended.'**
  String get adminErrLastSuper;

  /// No description provided for @adminErrSelf.
  ///
  /// In en, this message translates to:
  /// **'You cannot change your own role or status.'**
  String get adminErrSelf;

  /// No description provided for @adminErrNoPermission.
  ///
  /// In en, this message translates to:
  /// **'You do not have permission for this action.'**
  String get adminErrNoPermission;

  /// No description provided for @adminReasonNotVerified.
  ///
  /// In en, this message translates to:
  /// **'Pattern under verification'**
  String get adminReasonNotVerified;

  /// No description provided for @adminReasonMarking.
  ///
  /// In en, this message translates to:
  /// **'Marking scheme not verified'**
  String get adminReasonMarking;

  /// No description provided for @adminReasonNoSections.
  ///
  /// In en, this message translates to:
  /// **'Sections or duration missing'**
  String get adminReasonNoSections;

  /// No description provided for @adminReasonUnmapped.
  ///
  /// In en, this message translates to:
  /// **'A section is not mapped to the syllabus'**
  String get adminReasonUnmapped;

  /// No description provided for @adminReasonNoPattern.
  ///
  /// In en, this message translates to:
  /// **'No pattern researched yet'**
  String get adminReasonNoPattern;

  /// No description provided for @adminPatternReady.
  ///
  /// In en, this message translates to:
  /// **'Ready for full-length mocks'**
  String get adminPatternReady;

  /// No description provided for @adminPatternPending.
  ///
  /// In en, this message translates to:
  /// **'Not available to students'**
  String get adminPatternPending;

  /// No description provided for @adminPatternFigures.
  ///
  /// In en, this message translates to:
  /// **'{questions} questions · {marks} marks · {minutes} min'**
  String adminPatternFigures(int questions, String marks, int minutes);

  /// No description provided for @adminVerifiedOn.
  ///
  /// In en, this message translates to:
  /// **'Verified on {date}'**
  String adminVerifiedOn(String date);

  /// No description provided for @adminNoActivity.
  ///
  /// In en, this message translates to:
  /// **'No admin activity yet'**
  String get adminNoActivity;

  /// No description provided for @adminBy.
  ///
  /// In en, this message translates to:
  /// **'by {name}'**
  String adminBy(String name);

  /// No description provided for @mockInProgress.
  ///
  /// In en, this message translates to:
  /// **'In progress'**
  String get mockInProgress;

  /// No description provided for @mockExpired.
  ///
  /// In en, this message translates to:
  /// **'Time over — not submitted'**
  String get mockExpired;

  /// No description provided for @mockCompleted.
  ///
  /// In en, this message translates to:
  /// **'Completed'**
  String get mockCompleted;

  /// No description provided for @mockFinish.
  ///
  /// In en, this message translates to:
  /// **'Finish and submit'**
  String get mockFinish;

  /// No description provided for @mockPapersTitle.
  ///
  /// In en, this message translates to:
  /// **'Available mock tests'**
  String get mockPapersTitle;

  /// No description provided for @mockNoPapers.
  ///
  /// In en, this message translates to:
  /// **'No approved full-length mock test is currently available for this examination. New papers are being prepared.'**
  String get mockNoPapers;

  /// No description provided for @mockSectionQuestions.
  ///
  /// In en, this message translates to:
  /// **'{count} questions'**
  String mockSectionQuestions(int count);

  /// No description provided for @paperBankTitle.
  ///
  /// In en, this message translates to:
  /// **'Mock Paper Bank'**
  String get paperBankTitle;

  /// No description provided for @paperBankSub.
  ///
  /// In en, this message translates to:
  /// **'Generate, review, approve and publish full-length papers'**
  String get paperBankSub;

  /// No description provided for @paperJobsTitle.
  ///
  /// In en, this message translates to:
  /// **'Generation jobs'**
  String get paperJobsTitle;

  /// No description provided for @paperJobsSub.
  ///
  /// In en, this message translates to:
  /// **'Queued, running and failed generation, with retry'**
  String get paperJobsSub;

  /// No description provided for @paperAutomationTitle.
  ///
  /// In en, this message translates to:
  /// **'Paper automation'**
  String get paperAutomationTitle;

  /// No description provided for @paperAutomationSub.
  ///
  /// In en, this message translates to:
  /// **'Inventory, replenishment, AI budget, auto-publish'**
  String get paperAutomationSub;

  /// No description provided for @paperAutomationHelp.
  ///
  /// In en, this message translates to:
  /// **'Every generated paper waits for admin approval. Auto-publish stays off unless a Super Admin turns it on for an exam stage; even then only papers with no errors, no warnings and no AI-written questions are published automatically.'**
  String get paperAutomationHelp;

  /// No description provided for @paperStatusFailed.
  ///
  /// In en, this message translates to:
  /// **'Failed checks'**
  String get paperStatusFailed;

  /// No description provided for @paperStatusPending.
  ///
  /// In en, this message translates to:
  /// **'Pending review'**
  String get paperStatusPending;

  /// No description provided for @paperStatusApproved.
  ///
  /// In en, this message translates to:
  /// **'Approved'**
  String get paperStatusApproved;

  /// No description provided for @paperStatusPublished.
  ///
  /// In en, this message translates to:
  /// **'Published'**
  String get paperStatusPublished;

  /// No description provided for @paperStatusUnpublished.
  ///
  /// In en, this message translates to:
  /// **'Unpublished'**
  String get paperStatusUnpublished;

  /// No description provided for @paperStatusRejected.
  ///
  /// In en, this message translates to:
  /// **'Rejected'**
  String get paperStatusRejected;

  /// No description provided for @paperGenerate.
  ///
  /// In en, this message translates to:
  /// **'Generate papers'**
  String get paperGenerate;

  /// No description provided for @paperGenerateHelp.
  ///
  /// In en, this message translates to:
  /// **'Papers are built from approved bank questions on the verified pattern. AI only fills a short section, within the monthly budget. New papers wait for review.'**
  String get paperGenerateHelp;

  /// No description provided for @paperExamStage.
  ///
  /// In en, this message translates to:
  /// **'Exam stage and language'**
  String get paperExamStage;

  /// No description provided for @paperCount.
  ///
  /// In en, this message translates to:
  /// **'Number of papers'**
  String get paperCount;

  /// No description provided for @paperFewer.
  ///
  /// In en, this message translates to:
  /// **'Fewer'**
  String get paperFewer;

  /// No description provided for @paperMore.
  ///
  /// In en, this message translates to:
  /// **'More'**
  String get paperMore;

  /// No description provided for @paperQueue.
  ///
  /// In en, this message translates to:
  /// **'Queue generation'**
  String get paperQueue;

  /// No description provided for @paperQueued.
  ///
  /// In en, this message translates to:
  /// **'Generation queued. It runs on the server even if you close the app.'**
  String get paperQueued;

  /// No description provided for @paperNone.
  ///
  /// In en, this message translates to:
  /// **'No papers here yet'**
  String get paperNone;

  /// No description provided for @paperVersion.
  ///
  /// In en, this message translates to:
  /// **'v{version}'**
  String paperVersion(int version);

  /// No description provided for @paperErrors.
  ///
  /// In en, this message translates to:
  /// **'{count} errors'**
  String paperErrors(int count);

  /// No description provided for @paperWarnings.
  ///
  /// In en, this message translates to:
  /// **'{count} warnings'**
  String paperWarnings(int count);

  /// No description provided for @paperAiQuestions.
  ///
  /// In en, this message translates to:
  /// **'{count} AI questions'**
  String paperAiQuestions(int count);

  /// No description provided for @paperAutoPublished.
  ///
  /// In en, this message translates to:
  /// **'Auto-published'**
  String get paperAutoPublished;

  /// No description provided for @paperAiBudget.
  ///
  /// In en, this message translates to:
  /// **'AI questions this month: {used} of {budget}'**
  String paperAiBudget(int used, int budget);

  /// No description provided for @paperMostAttempted.
  ///
  /// In en, this message translates to:
  /// **'Most attempted'**
  String get paperMostAttempted;

  /// No description provided for @paperUsageLine.
  ///
  /// In en, this message translates to:
  /// **'{attempts} attempts · {completed} completed · average {average}%'**
  String paperUsageLine(int attempts, int completed, String average);

  /// No description provided for @paperPreviewTitle.
  ///
  /// In en, this message translates to:
  /// **'Paper preview'**
  String get paperPreviewTitle;

  /// No description provided for @paperApprove.
  ///
  /// In en, this message translates to:
  /// **'Approve'**
  String get paperApprove;

  /// No description provided for @paperPublish.
  ///
  /// In en, this message translates to:
  /// **'Publish'**
  String get paperPublish;

  /// No description provided for @paperUnpublish.
  ///
  /// In en, this message translates to:
  /// **'Unpublish'**
  String get paperUnpublish;

  /// No description provided for @paperReject.
  ///
  /// In en, this message translates to:
  /// **'Reject'**
  String get paperReject;

  /// No description provided for @paperRejectReason.
  ///
  /// In en, this message translates to:
  /// **'Reason (required)'**
  String get paperRejectReason;

  /// No description provided for @paperNewVersion.
  ///
  /// In en, this message translates to:
  /// **'New version'**
  String get paperNewVersion;

  /// No description provided for @paperNewVersionDone.
  ///
  /// In en, this message translates to:
  /// **'New version created for review'**
  String get paperNewVersionDone;

  /// No description provided for @paperRevalidate.
  ///
  /// In en, this message translates to:
  /// **'Re-run checks'**
  String get paperRevalidate;

  /// No description provided for @paperReviewNote.
  ///
  /// In en, this message translates to:
  /// **'Review note: {note}'**
  String paperReviewNote(String note);

  /// No description provided for @paperValidation.
  ///
  /// In en, this message translates to:
  /// **'Validation report'**
  String get paperValidation;

  /// No description provided for @paperAllChecksPassed.
  ///
  /// In en, this message translates to:
  /// **'All checks passed'**
  String get paperAllChecksPassed;

  /// No description provided for @paperQuestions.
  ///
  /// In en, this message translates to:
  /// **'Questions ({count})'**
  String paperQuestions(int count);

  /// No description provided for @paperReplace.
  ///
  /// In en, this message translates to:
  /// **'Replace'**
  String get paperReplace;

  /// No description provided for @paperReplaced.
  ///
  /// In en, this message translates to:
  /// **'Question replaced and checks re-run'**
  String get paperReplaced;

  /// No description provided for @paperAiTag.
  ///
  /// In en, this message translates to:
  /// **'AI-written'**
  String get paperAiTag;

  /// No description provided for @paperExplanation.
  ///
  /// In en, this message translates to:
  /// **'Explanation: {text}'**
  String paperExplanation(String text);

  /// No description provided for @jobQueued.
  ///
  /// In en, this message translates to:
  /// **'Queued'**
  String get jobQueued;

  /// No description provided for @jobRunning.
  ///
  /// In en, this message translates to:
  /// **'Running'**
  String get jobRunning;

  /// No description provided for @jobSucceeded.
  ///
  /// In en, this message translates to:
  /// **'Succeeded'**
  String get jobSucceeded;

  /// No description provided for @jobFailed.
  ///
  /// In en, this message translates to:
  /// **'Failed jobs'**
  String get jobFailed;

  /// No description provided for @jobNone.
  ///
  /// In en, this message translates to:
  /// **'No generation jobs'**
  String get jobNone;

  /// No description provided for @jobProgress.
  ///
  /// In en, this message translates to:
  /// **'{done} of {total} papers'**
  String jobProgress(int done, int total);

  /// No description provided for @jobTrigger.
  ///
  /// In en, this message translates to:
  /// **'by {trigger}'**
  String jobTrigger(String trigger);

  /// No description provided for @jobFailedPapers.
  ///
  /// In en, this message translates to:
  /// **'{count} failed checks'**
  String jobFailedPapers(int count);

  /// No description provided for @jobRetry.
  ///
  /// In en, this message translates to:
  /// **'Retry'**
  String get jobRetry;

  /// No description provided for @paperEmergencyStop.
  ///
  /// In en, this message translates to:
  /// **'Stop all auto-publishing'**
  String get paperEmergencyStop;

  /// No description provided for @paperEmergencyStopSub.
  ///
  /// In en, this message translates to:
  /// **'Emergency switch: when on, no paper is ever published without an admin.'**
  String get paperEmergencyStopSub;

  /// No description provided for @paperSuperOnly.
  ///
  /// In en, this message translates to:
  /// **'Only a Super Admin can change this.'**
  String get paperSuperOnly;

  /// No description provided for @paperAiBudgetTitle.
  ///
  /// In en, this message translates to:
  /// **'Monthly AI question budget'**
  String get paperAiBudgetTitle;

  /// No description provided for @paperAiBudgetLabel.
  ///
  /// In en, this message translates to:
  /// **'Questions per month'**
  String get paperAiBudgetLabel;

  /// No description provided for @paperEditBudget.
  ///
  /// In en, this message translates to:
  /// **'Edit budget'**
  String get paperEditBudget;

  /// No description provided for @paperInventory.
  ///
  /// In en, this message translates to:
  /// **'Published {published} · in review {review} · failed {failed}'**
  String paperInventory(int published, int review, int failed);

  /// No description provided for @paperActiveJob.
  ///
  /// In en, this message translates to:
  /// **'Job: {status}'**
  String paperActiveJob(String status);

  /// No description provided for @paperReplenish.
  ///
  /// In en, this message translates to:
  /// **'Automatic replenishment'**
  String get paperReplenish;

  /// No description provided for @paperReplenishSub.
  ///
  /// In en, this message translates to:
  /// **'Generate papers when published ones fall below the minimum'**
  String get paperReplenishSub;

  /// No description provided for @paperTarget.
  ///
  /// In en, this message translates to:
  /// **'Target papers'**
  String get paperTarget;

  /// No description provided for @paperMinimum.
  ///
  /// In en, this message translates to:
  /// **'Minimum published'**
  String get paperMinimum;

  /// No description provided for @paperBatch.
  ///
  /// In en, this message translates to:
  /// **'Papers per run'**
  String get paperBatch;

  /// No description provided for @paperAllowAi.
  ///
  /// In en, this message translates to:
  /// **'Allow AI top-up'**
  String get paperAllowAi;

  /// No description provided for @paperAllowAiSub.
  ///
  /// In en, this message translates to:
  /// **'Write questions with AI only when the bank is short'**
  String get paperAllowAiSub;

  /// No description provided for @paperAutoPublish.
  ///
  /// In en, this message translates to:
  /// **'Auto-publish clean papers'**
  String get paperAutoPublish;

  /// No description provided for @paperAutoPublishSub.
  ///
  /// In en, this message translates to:
  /// **'Off by default. Turn on only after enough reviewed papers.'**
  String get paperAutoPublishSub;

  /// No description provided for @paperSave.
  ///
  /// In en, this message translates to:
  /// **'Save'**
  String get paperSave;

  /// No description provided for @mockPaperUnavailable.
  ///
  /// In en, this message translates to:
  /// **'This mock test is no longer available. The list has been refreshed.'**
  String get mockPaperUnavailable;

  /// No description provided for @paperReviewWarnings.
  ///
  /// In en, this message translates to:
  /// **'Review {count} warnings'**
  String paperReviewWarnings(int count);

  /// No description provided for @paperReviewWarningsBody.
  ///
  /// In en, this message translates to:
  /// **'Continue only if you have checked these and accept the paper as it is. Your decision is recorded.'**
  String get paperReviewWarningsBody;

  /// No description provided for @visualUnavailable.
  ///
  /// In en, this message translates to:
  /// **'The chart for this question could not be shown. Report the question if you cannot answer it.'**
  String get visualUnavailable;

  /// No description provided for @visualUnit.
  ///
  /// In en, this message translates to:
  /// **'Values in {unit}'**
  String visualUnit(String unit);

  /// No description provided for @visualBar.
  ///
  /// In en, this message translates to:
  /// **'Bar chart'**
  String get visualBar;

  /// No description provided for @visualGroupedBar.
  ///
  /// In en, this message translates to:
  /// **'Grouped bar chart'**
  String get visualGroupedBar;

  /// No description provided for @visualStackedBar.
  ///
  /// In en, this message translates to:
  /// **'Stacked bar chart'**
  String get visualStackedBar;

  /// No description provided for @visualLine.
  ///
  /// In en, this message translates to:
  /// **'Line graph'**
  String get visualLine;

  /// No description provided for @visualPie.
  ///
  /// In en, this message translates to:
  /// **'Pie chart'**
  String get visualPie;

  /// No description provided for @visualDoughnut.
  ///
  /// In en, this message translates to:
  /// **'Doughnut chart'**
  String get visualDoughnut;

  /// No description provided for @visualTable.
  ///
  /// In en, this message translates to:
  /// **'Data table'**
  String get visualTable;

  /// No description provided for @noteFigureUnavailable.
  ///
  /// In en, this message translates to:
  /// **'this figure could not be shown'**
  String get noteFigureUnavailable;

  /// No description provided for @noteIllustrativeData.
  ///
  /// In en, this message translates to:
  /// **'Illustrative data (worked example)'**
  String get noteIllustrativeData;

  /// No description provided for @noteFigureZoom.
  ///
  /// In en, this message translates to:
  /// **'Zoom'**
  String get noteFigureZoom;

  /// No description provided for @noteWriting.
  ///
  /// In en, this message translates to:
  /// **'Writing…'**
  String get noteWriting;

  /// No description provided for @noteNewSection.
  ///
  /// In en, this message translates to:
  /// **'New section added'**
  String get noteNewSection;

  /// No description provided for @adminFullAccessControl.
  ///
  /// In en, this message translates to:
  /// **'Full Access & Control'**
  String get adminFullAccessControl;

  /// No description provided for @adminQuestionStatus.
  ///
  /// In en, this message translates to:
  /// **'Question status'**
  String get adminQuestionStatus;

  /// No description provided for @adminMockStatus.
  ///
  /// In en, this message translates to:
  /// **'Full-length mock tests'**
  String get adminMockStatus;

  /// No description provided for @adminStarted.
  ///
  /// In en, this message translates to:
  /// **'Started'**
  String get adminStarted;

  /// No description provided for @adminCompletionRate.
  ///
  /// In en, this message translates to:
  /// **'{percent}% of started mocks completed'**
  String adminCompletionRate(int percent);

  /// No description provided for @adminApprovedShare.
  ///
  /// In en, this message translates to:
  /// **'{percent}% of bank questions approved'**
  String adminApprovedShare(int percent);

  /// No description provided for @adminFilterAllRoles.
  ///
  /// In en, this message translates to:
  /// **'All roles'**
  String get adminFilterAllRoles;

  /// No description provided for @adminFilterAllStatus.
  ///
  /// In en, this message translates to:
  /// **'All statuses'**
  String get adminFilterAllStatus;

  /// No description provided for @adminSuspendConfirm.
  ///
  /// In en, this message translates to:
  /// **'{name} will not be able to sign in until the account is reactivated.'**
  String adminSuspendConfirm(String name);

  /// No description provided for @adminReactivateConfirm.
  ///
  /// In en, this message translates to:
  /// **'{name} will be able to sign in again.'**
  String adminReactivateConfirm(String name);

  /// No description provided for @adminRoleConfirm.
  ///
  /// In en, this message translates to:
  /// **'Change the role of {name} to {role}?'**
  String adminRoleConfirm(String name, String role);

  /// No description provided for @adminUserDetail.
  ///
  /// In en, this message translates to:
  /// **'User details'**
  String get adminUserDetail;

  /// No description provided for @adminUserAccount.
  ///
  /// In en, this message translates to:
  /// **'Account'**
  String get adminUserAccount;

  /// No description provided for @adminMobileLabel.
  ///
  /// In en, this message translates to:
  /// **'Mobile'**
  String get adminMobileLabel;

  /// No description provided for @adminEmailLabel.
  ///
  /// In en, this message translates to:
  /// **'Email'**
  String get adminEmailLabel;

  /// No description provided for @adminTargetExam.
  ///
  /// In en, this message translates to:
  /// **'Target exam'**
  String get adminTargetExam;

  /// No description provided for @adminJoined.
  ///
  /// In en, this message translates to:
  /// **'Joined'**
  String get adminJoined;

  /// No description provided for @adminLastLogin.
  ///
  /// In en, this message translates to:
  /// **'Last sign-in'**
  String get adminLastLogin;

  /// No description provided for @adminNoPermissions.
  ///
  /// In en, this message translates to:
  /// **'No admin permissions assigned'**
  String get adminNoPermissions;

  /// No description provided for @adminActionsTitle.
  ///
  /// In en, this message translates to:
  /// **'Actions'**
  String get adminActionsTitle;

  /// No description provided for @adminReadOnlyUsers.
  ///
  /// In en, this message translates to:
  /// **'Only a Super Admin can change roles or account status.'**
  String get adminReadOnlyUsers;

  /// No description provided for @adminHistoryTitle.
  ///
  /// In en, this message translates to:
  /// **'Activity history'**
  String get adminHistoryTitle;

  /// No description provided for @adminNoHistory.
  ///
  /// In en, this message translates to:
  /// **'No role or status changes yet'**
  String get adminNoHistory;

  /// No description provided for @adminActionRole.
  ///
  /// In en, this message translates to:
  /// **'Role changed'**
  String get adminActionRole;

  /// No description provided for @adminActionStatus.
  ///
  /// In en, this message translates to:
  /// **'Account status changed'**
  String get adminActionStatus;

  /// No description provided for @adminActionProvision.
  ///
  /// In en, this message translates to:
  /// **'Super Admin set up'**
  String get adminActionProvision;

  /// No description provided for @adminPatternStages.
  ///
  /// In en, this message translates to:
  /// **'Exam stages'**
  String get adminPatternStages;

  /// No description provided for @adminPatternVerified.
  ///
  /// In en, this message translates to:
  /// **'Verified'**
  String get adminPatternVerified;

  /// No description provided for @adminPatternUnverified.
  ///
  /// In en, this message translates to:
  /// **'Not verified'**
  String get adminPatternUnverified;

  /// No description provided for @adminPatternReadyShort.
  ///
  /// In en, this message translates to:
  /// **'Ready'**
  String get adminPatternReadyShort;

  /// No description provided for @adminPatternPendingShort.
  ///
  /// In en, this message translates to:
  /// **'Not ready'**
  String get adminPatternPendingShort;

  /// No description provided for @adminPatternSearchHint.
  ///
  /// In en, this message translates to:
  /// **'Search exam or stage'**
  String get adminPatternSearchHint;

  /// No description provided for @adminNoPatterns.
  ///
  /// In en, this message translates to:
  /// **'No patterns match these filters'**
  String get adminNoPatterns;

  /// No description provided for @adminPatternSummary.
  ///
  /// In en, this message translates to:
  /// **'Pattern summary'**
  String get adminPatternSummary;

  /// No description provided for @adminPatternQuestions.
  ///
  /// In en, this message translates to:
  /// **'Questions'**
  String get adminPatternQuestions;

  /// No description provided for @adminPatternMarks.
  ///
  /// In en, this message translates to:
  /// **'Total marks'**
  String get adminPatternMarks;

  /// No description provided for @adminPatternDuration.
  ///
  /// In en, this message translates to:
  /// **'Duration'**
  String get adminPatternDuration;

  /// No description provided for @adminPatternNegative.
  ///
  /// In en, this message translates to:
  /// **'Negative marking'**
  String get adminPatternNegative;

  /// No description provided for @adminNoNegative.
  ///
  /// In en, this message translates to:
  /// **'No negative marking'**
  String get adminNoNegative;

  /// No description provided for @adminNegativeBySection.
  ///
  /// In en, this message translates to:
  /// **'Varies by section'**
  String get adminNegativeBySection;

  /// No description provided for @adminPatternSections.
  ///
  /// In en, this message translates to:
  /// **'Sections'**
  String get adminPatternSections;

  /// No description provided for @adminPatternVersion.
  ///
  /// In en, this message translates to:
  /// **'Version'**
  String get adminPatternVersion;

  /// No description provided for @adminPatternVerification.
  ///
  /// In en, this message translates to:
  /// **'Verification'**
  String get adminPatternVerification;

  /// No description provided for @adminPatternStructure.
  ///
  /// In en, this message translates to:
  /// **'Section structure'**
  String get adminPatternStructure;

  /// No description provided for @adminSources.
  ///
  /// In en, this message translates to:
  /// **'Sources'**
  String get adminSources;

  /// No description provided for @adminNoSources.
  ///
  /// In en, this message translates to:
  /// **'No source recorded'**
  String get adminNoSources;

  /// No description provided for @adminPatternReadOnly.
  ///
  /// In en, this message translates to:
  /// **'Patterns are read-only here. They change only through the verified pattern data on the server.'**
  String get adminPatternReadOnly;

  /// No description provided for @adminMinutes.
  ///
  /// In en, this message translates to:
  /// **'{minutes} min'**
  String adminMinutes(int minutes);

  /// No description provided for @adminQuestionsCount.
  ///
  /// In en, this message translates to:
  /// **'{count} questions'**
  String adminQuestionsCount(int count);

  /// No description provided for @adminMarksEach.
  ///
  /// In en, this message translates to:
  /// **'{marks} marks each'**
  String adminMarksEach(String marks);

  /// No description provided for @adminActivitySearchHint.
  ///
  /// In en, this message translates to:
  /// **'Search admin or user'**
  String get adminActivitySearchHint;

  /// No description provided for @adminNoMatches.
  ///
  /// In en, this message translates to:
  /// **'Nothing matches these filters'**
  String get adminNoMatches;

  /// No description provided for @adminActivityLatest.
  ///
  /// In en, this message translates to:
  /// **'Showing the latest 30 changes'**
  String get adminActivityLatest;

  /// No description provided for @refresh.
  ///
  /// In en, this message translates to:
  /// **'Refresh'**
  String get refresh;

  /// No description provided for @jobStatusFailed.
  ///
  /// In en, this message translates to:
  /// **'Failed'**
  String get jobStatusFailed;

  /// No description provided for @paperBudgetUsed.
  ///
  /// In en, this message translates to:
  /// **'Used {count}'**
  String paperBudgetUsed(int count);

  /// No description provided for @paperBudgetLimit.
  ///
  /// In en, this message translates to:
  /// **'Budget {count}'**
  String paperBudgetLimit(int count);

  /// No description provided for @paperBudgetRemaining.
  ///
  /// In en, this message translates to:
  /// **'Remaining {count}'**
  String paperBudgetRemaining(int count);

  /// No description provided for @paperAiThisMonth.
  ///
  /// In en, this message translates to:
  /// **'AI questions this month'**
  String get paperAiThisMonth;

  /// No description provided for @paperListTitle.
  ///
  /// In en, this message translates to:
  /// **'Papers'**
  String get paperListTitle;

  /// No description provided for @paperSearchHint.
  ///
  /// In en, this message translates to:
  /// **'Search paper or exam'**
  String get paperSearchHint;

  /// No description provided for @paperAllExams.
  ///
  /// In en, this message translates to:
  /// **'All exams'**
  String get paperAllExams;

  /// No description provided for @paperAllStages.
  ///
  /// In en, this message translates to:
  /// **'All stages'**
  String get paperAllStages;

  /// No description provided for @paperAllLanguages.
  ///
  /// In en, this message translates to:
  /// **'All languages'**
  String get paperAllLanguages;

  /// No description provided for @paperChecksOk.
  ///
  /// In en, this message translates to:
  /// **'Checks passed'**
  String get paperChecksOk;

  /// No description provided for @paperNoReadyStage.
  ///
  /// In en, this message translates to:
  /// **'No exam stage has a verified pattern yet.'**
  String get paperNoReadyStage;

  /// No description provided for @paperUnpublishConfirm.
  ///
  /// In en, this message translates to:
  /// **'Students will no longer see this paper. Attempts already made are kept.'**
  String get paperUnpublishConfirm;

  /// No description provided for @paperErrorsTitle.
  ///
  /// In en, this message translates to:
  /// **'{count} errors'**
  String paperErrorsTitle(int count);

  /// No description provided for @paperErrorsHint.
  ///
  /// In en, this message translates to:
  /// **'Errors block approval. Replace the questions or reject the paper.'**
  String get paperErrorsHint;

  /// No description provided for @paperWarningsTitle.
  ///
  /// In en, this message translates to:
  /// **'{count} warnings'**
  String paperWarningsTitle(int count);

  /// No description provided for @paperWarningsHint.
  ///
  /// In en, this message translates to:
  /// **'Warnings must be reviewed and accepted before approval.'**
  String get paperWarningsHint;

  /// No description provided for @jobSearchHint.
  ///
  /// In en, this message translates to:
  /// **'Search exam or stage'**
  String get jobSearchHint;

  /// No description provided for @jobCreated.
  ///
  /// In en, this message translates to:
  /// **'Created'**
  String get jobCreated;

  /// No description provided for @jobUpdated.
  ///
  /// In en, this message translates to:
  /// **'Updated'**
  String get jobUpdated;

  /// No description provided for @jobStarted.
  ///
  /// In en, this message translates to:
  /// **'Started'**
  String get jobStarted;

  /// No description provided for @jobFinished.
  ///
  /// In en, this message translates to:
  /// **'Finished'**
  String get jobFinished;

  /// No description provided for @jobTriggerManual.
  ///
  /// In en, this message translates to:
  /// **'admin request'**
  String get jobTriggerManual;

  /// No description provided for @jobTriggerReplenish.
  ///
  /// In en, this message translates to:
  /// **'automatic replenishment'**
  String get jobTriggerReplenish;

  /// No description provided for @jobTriggerRetry.
  ///
  /// In en, this message translates to:
  /// **'retry'**
  String get jobTriggerRetry;

  /// No description provided for @jobTriggerLabel.
  ///
  /// In en, this message translates to:
  /// **'Started by'**
  String get jobTriggerLabel;

  /// No description provided for @jobDetail.
  ///
  /// In en, this message translates to:
  /// **'Job details'**
  String get jobDetail;

  /// No description provided for @jobScope.
  ///
  /// In en, this message translates to:
  /// **'Scope'**
  String get jobScope;

  /// No description provided for @paperLanguage.
  ///
  /// In en, this message translates to:
  /// **'Language'**
  String get paperLanguage;

  /// No description provided for @jobPapers.
  ///
  /// In en, this message translates to:
  /// **'Papers'**
  String get jobPapers;

  /// No description provided for @jobAttempts.
  ///
  /// In en, this message translates to:
  /// **'Attempts'**
  String get jobAttempts;

  /// No description provided for @jobRetryOf.
  ///
  /// In en, this message translates to:
  /// **'Retry of'**
  String get jobRetryOf;

  /// No description provided for @jobFailureReason.
  ///
  /// In en, this message translates to:
  /// **'Failure reason'**
  String get jobFailureReason;

  /// No description provided for @jobLog.
  ///
  /// In en, this message translates to:
  /// **'Server log'**
  String get jobLog;

  /// No description provided for @jobNoLog.
  ///
  /// In en, this message translates to:
  /// **'No log entries yet'**
  String get jobNoLog;

  /// No description provided for @paperAutomationAdminNote.
  ///
  /// In en, this message translates to:
  /// **'You can change replenishment and AI top-up. The AI budget, the emergency stop and auto-publishing are Super Admin only.'**
  String get paperAutomationAdminNote;

  /// No description provided for @paperAutoPublishTitle.
  ///
  /// In en, this message translates to:
  /// **'Auto-publishing'**
  String get paperAutoPublishTitle;

  /// No description provided for @paperStopOnConfirm.
  ///
  /// In en, this message translates to:
  /// **'No paper will be published without an admin until you turn this off again.'**
  String get paperStopOnConfirm;

  /// No description provided for @paperStopOffConfirm.
  ///
  /// In en, this message translates to:
  /// **'Stages with auto-publish turned on will publish clean papers again without review.'**
  String get paperStopOffConfirm;

  /// No description provided for @paperStopActive.
  ///
  /// In en, this message translates to:
  /// **'Emergency stop on'**
  String get paperStopActive;

  /// No description provided for @paperStopInactive.
  ///
  /// In en, this message translates to:
  /// **'Emergency stop off'**
  String get paperStopInactive;

  /// No description provided for @paperAutoPublishStages.
  ///
  /// In en, this message translates to:
  /// **'Auto-publish on in {count} stages'**
  String paperAutoPublishStages(int count);

  /// No description provided for @paperStageSettings.
  ///
  /// In en, this message translates to:
  /// **'Settings by exam stage'**
  String get paperStageSettings;

  /// No description provided for @paperNoStages.
  ///
  /// In en, this message translates to:
  /// **'No exam stages configured'**
  String get paperNoStages;

  /// No description provided for @paperInReview.
  ///
  /// In en, this message translates to:
  /// **'In review'**
  String get paperInReview;

  /// No description provided for @paperReplenishGroup.
  ///
  /// In en, this message translates to:
  /// **'Replenishment'**
  String get paperReplenishGroup;

  /// No description provided for @paperAiGroup.
  ///
  /// In en, this message translates to:
  /// **'AI generation'**
  String get paperAiGroup;

  /// No description provided for @paperAutoPublishWarning.
  ///
  /// In en, this message translates to:
  /// **'Clean papers of this stage will reach students without an admin review. Turn this on only after enough reviewed papers. You can still save without it.'**
  String get paperAutoPublishWarning;

  /// No description provided for @paperAutoPublishEnable.
  ///
  /// In en, this message translates to:
  /// **'Turn on'**
  String get paperAutoPublishEnable;

  /// No description provided for @paperAutoPublishOnNote.
  ///
  /// In en, this message translates to:
  /// **'Auto-publish will be on for this stage after you save.'**
  String get paperAutoPublishOnNote;

  /// No description provided for @paperUnsaved.
  ///
  /// In en, this message translates to:
  /// **'Unsaved changes'**
  String get paperUnsaved;

  /// No description provided for @auditSubjectTrees.
  ///
  /// In en, this message translates to:
  /// **'Subject trees'**
  String get auditSubjectTrees;

  /// No description provided for @auditExams.
  ///
  /// In en, this message translates to:
  /// **'Exams audited'**
  String get auditExams;

  /// No description provided for @auditChaptersTotal.
  ///
  /// In en, this message translates to:
  /// **'Chapters in all trees'**
  String get auditChaptersTotal;

  /// No description provided for @auditIssuesTotal.
  ///
  /// In en, this message translates to:
  /// **'Open issues'**
  String get auditIssuesTotal;

  /// No description provided for @auditOfficialChapters.
  ///
  /// In en, this message translates to:
  /// **'Official chapters'**
  String get auditOfficialChapters;

  /// No description provided for @auditUnverifiedChapters.
  ///
  /// In en, this message translates to:
  /// **'Unverified or draft'**
  String get auditUnverifiedChapters;

  /// No description provided for @auditSearchHint.
  ///
  /// In en, this message translates to:
  /// **'Search exam or subject'**
  String get auditSearchHint;

  /// No description provided for @auditClean.
  ///
  /// In en, this message translates to:
  /// **'No issues'**
  String get auditClean;

  /// No description provided for @auditIssueCount.
  ///
  /// In en, this message translates to:
  /// **'{count} issues'**
  String auditIssueCount(int count);

  /// No description provided for @auditChaptersLabel.
  ///
  /// In en, this message translates to:
  /// **'Chapters'**
  String get auditChaptersLabel;

  /// No description provided for @auditTopicsLabel.
  ///
  /// In en, this message translates to:
  /// **'Topics'**
  String get auditTopicsLabel;

  /// No description provided for @auditUnitsLabel.
  ///
  /// In en, this message translates to:
  /// **'Final units'**
  String get auditUnitsLabel;

  /// No description provided for @auditIssueSections.
  ///
  /// In en, this message translates to:
  /// **'Checks'**
  String get auditIssueSections;
}

class _AppLocalizationsDelegate
    extends LocalizationsDelegate<AppLocalizations> {
  const _AppLocalizationsDelegate();

  @override
  Future<AppLocalizations> load(Locale locale) {
    return SynchronousFuture<AppLocalizations>(lookupAppLocalizations(locale));
  }

  @override
  bool isSupported(Locale locale) =>
      <String>['en', 'hi'].contains(locale.languageCode);

  @override
  bool shouldReload(_AppLocalizationsDelegate old) => false;
}

AppLocalizations lookupAppLocalizations(Locale locale) {
  // Lookup logic when only language code is specified.
  switch (locale.languageCode) {
    case 'en':
      return AppLocalizationsEn();
    case 'hi':
      return AppLocalizationsHi();
  }

  throw FlutterError(
    'AppLocalizations.delegate failed to load unsupported locale "$locale". This is likely '
    'an issue with the localizations generation tool. Please file an issue '
    'on GitHub with a reproducible sample app and the gen-l10n configuration '
    'that was used.',
  );
}
