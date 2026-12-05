// ignore: unused_import
import 'package:intl/intl.dart' as intl;

import 'app_localizations.dart';

// ignore_for_file: type=lint

/// The translations for Hindi (`hi`).
class AppLocalizationsHi extends AppLocalizations {
  AppLocalizationsHi([String locale = 'hi']) : super(locale);

  @override
  String get appName => 'ExamGenius AI';

  @override
  String get appTagline => 'सरकारी सफलता का आपका सेतु';

  @override
  String get skip => 'छोड़ें';

  @override
  String get next => 'आगे';

  @override
  String get getStarted => 'शुरू करें';

  @override
  String get chooseLanguage => 'अपनी भाषा चुनें';

  @override
  String get chooseLanguageSubtitle =>
      'आप इसे कभी भी प्रोफ़ाइल से बदल सकते हैं।';

  @override
  String get onboarding1Title => 'AI-आधारित अभ्यास';

  @override
  String get onboarding1Body =>
      'AI की शक्ति से तुरंत परीक्षा-स्तरीय प्रश्न पाएं';

  @override
  String get onboarding2Title => 'मॉक टेस्ट';

  @override
  String get onboarding2Body =>
      'असली परीक्षा पैटर्न के साथ फुल-लेंथ और टॉपिक-वाइज़ टेस्ट';

  @override
  String get onboarding3Title => 'प्रदर्शन विश्लेषण';

  @override
  String get onboarding3Body =>
      'सटीकता ट्रैक करें, कमज़ोर अध्याय पहचानें और रोज़ सुधार करें';

  @override
  String get welcomeBack => 'फिर से स्वागत है';

  @override
  String get loginSubtitle => 'अपनी तैयारी जारी रखने के लिए लॉग इन करें';

  @override
  String get mobileNumber => 'मोबाइल नंबर';

  @override
  String get password => 'पासवर्ड';

  @override
  String get forgotPassword => 'पासवर्ड भूल गए?';

  @override
  String get login => 'लॉग इन';

  @override
  String get loginWithOtp => 'OTP से जारी रखें';

  @override
  String get noAccount => 'खाता नहीं है?';

  @override
  String get register => 'रजिस्टर करें';

  @override
  String get createAccount => 'खाता बनाएं';

  @override
  String get registerSubtitle => 'सरकारी नौकरी की ओर अपनी यात्रा शुरू करें';

  @override
  String get fullName => 'पूरा नाम';

  @override
  String get email => 'ईमेल (वैकल्पिक)';

  @override
  String get confirmPassword => 'पासवर्ड की पुष्टि करें';

  @override
  String get targetExam => 'लक्षित परीक्षा';

  @override
  String get alreadyHaveAccount => 'पहले से खाता है?';

  @override
  String get agreeTerms => 'मैं सेवा की शर्तों और गोपनीयता नीति से सहमत हूँ';

  @override
  String get errorRequired => 'यह फ़ील्ड आवश्यक है';

  @override
  String get errorMobile => 'मान्य 10 अंकों का भारतीय मोबाइल नंबर दर्ज करें';

  @override
  String get errorPassword => 'पासवर्ड कम से कम 8 अक्षरों का होना चाहिए';

  @override
  String get errorPasswordMatch => 'पासवर्ड मेल नहीं खाते';

  @override
  String get errorEmail => 'मान्य ईमेल पता दर्ज करें';

  @override
  String get errorName => 'अपना पूरा नाम दर्ज करें';

  @override
  String get errorTerms => 'आगे बढ़ने के लिए शर्तें स्वीकार करें';

  @override
  String get errorGeneric => 'कुछ गलत हो गया। कृपया पुनः प्रयास करें।';

  @override
  String get errorInvalidCredentials => 'अमान्य ईमेल/मोबाइल या पासवर्ड';

  @override
  String get errorNetwork =>
      'ExamGenius सर्वर से कनेक्ट नहीं हो सका। अपना इंटरनेट जांचें और फिर से प्रयास करें।';

  @override
  String get errorMobileTaken =>
      'यह मोबाइल नंबर पहले से पंजीकृत है। कृपया लॉगिन करें।';

  @override
  String get errorEmailTaken => 'यह ईमेल पहले से पंजीकृत है। कृपया लॉगिन करें।';

  @override
  String get errorAiBusy =>
      'AI अभी व्यस्त है। कृपया एक मिनट बाद फिर से प्रयास करें।';

  @override
  String get errorSessionExpired =>
      'आपका सत्र समाप्त हो गया। कृपया फिर से लॉगिन करें।';

  @override
  String get proName => 'ExamGenius Pro';

  @override
  String get proTagline => 'AI व्याख्याओं के साथ असीमित अभ्यास';

  @override
  String get planFree => 'फ्री';

  @override
  String get planPro => 'प्रो';

  @override
  String get myPlan => 'मेरा प्लान';

  @override
  String get seePlans => 'प्रो प्लान देखें';

  @override
  String get upgradeToPro => 'प्रो में अपग्रेड करें';

  @override
  String get maybeLater => 'बाद में';

  @override
  String startTrial(int days) {
    return '$days दिन का फ्री ट्रायल शुरू करें';
  }

  @override
  String get trialStarted =>
      'आपका प्रो ट्रायल शुरू हो गया। असीमित अभ्यास का आनंद लें!';

  @override
  String get trialFailed =>
      'ट्रायल शुरू नहीं हो सका। कृपया फिर से प्रयास करें।';

  @override
  String proUntil(String date) {
    return '$date तक प्रो';
  }

  @override
  String trialUntil(String date) {
    return '$date तक फ्री ट्रायल';
  }

  @override
  String freeSetsLeft(int left, int total) {
    return 'आज $total में से $left फ्री सेट बाकी';
  }

  @override
  String perMonth(int price) {
    return '₹$price/माह';
  }

  @override
  String planMonths(int months) {
    String _temp0 = intl.Intl.pluralLogic(
      months,
      locale: localeName,
      other: '$months माह',
      one: '1 माह',
    );
    return '$_temp0';
  }

  @override
  String priceInr(int price) {
    return '₹$price';
  }

  @override
  String savePercent(int percent) {
    return '$percent% बचत';
  }

  @override
  String get mostPopular => 'सबसे लोकप्रिय';

  @override
  String choosePlan(String plan) {
    return '$plan चुनें';
  }

  @override
  String get paymentsComingSoon =>
      'ऑनलाइन भुगतान जल्द आ रहा है। अभी प्रो इस्तेमाल करने के लिए फ्री ट्रायल शुरू करें।';

  @override
  String get featureCompare => 'फ्री बनाम प्रो';

  @override
  String get featurePracticeSets => 'अभ्यास सेट';

  @override
  String featureFreeSets(int count) {
    return '$count प्रतिदिन';
  }

  @override
  String get featureUnlimited => 'असीमित';

  @override
  String get featureQuestionsPerSet => 'प्रति सेट प्रश्न';

  @override
  String featureUpTo(int count) {
    return '$count तक';
  }

  @override
  String get featureReview => 'स्कोरकार्ड और व्याख्याएं';

  @override
  String get featureSaved => 'सेव किए गए अभ्यास';

  @override
  String get featureFreshAi => 'बिल्कुल नए AI प्रश्न';

  @override
  String get pricesIncludeGst => 'कीमतों में GST शामिल है। कभी भी रद्द करें।';

  @override
  String get limitDailySetsTitle => 'आज के फ्री सेट इस्तेमाल हो चुके हैं';

  @override
  String limitDailySetsBody(int max) {
    return 'फ्री प्लान में प्रतिदिन $max अभ्यास सेट मिलते हैं। नए सेट आधी रात को खुलेंगे, या असीमित अभ्यास के लिए प्रो लें।';
  }

  @override
  String get limitDailyQuestionsTitle => 'दैनिक सीमा पूरी हुई';

  @override
  String limitDailyQuestionsBody(int max) {
    return 'आपने आज $max प्रश्नों का अभ्यास किया। बहुत बढ़िया! और प्रश्न आधी रात को खुलेंगे।';
  }

  @override
  String get limitSetSizeTitle => 'बड़े सेट प्रो सुविधा है';

  @override
  String limitSetSizeBody(int max) {
    return 'फ्री प्लान में प्रति सेट $max प्रश्न तक। 30 प्रश्नों तक के सेट के लिए प्रो लें।';
  }

  @override
  String get limitSavedTitle => 'सेव किए गए अभ्यास भर गए';

  @override
  String limitSavedBody(int max) {
    return 'फ्री प्लान में $max सेव सेट रहते हैं। एक हटाएं या असीमित के लिए प्रो लें।';
  }

  @override
  String get limitFreshTitle => 'बिल्कुल नए AI प्रश्न प्रो में हैं';

  @override
  String get limitFreshBody =>
      'फ्री प्लान प्रश्न बैंक का उपयोग करता है। हर बार नए AI प्रश्नों के लिए प्रो लें।';

  @override
  String get freshAiToggle => 'बिल्कुल नए AI प्रश्न';

  @override
  String get freshAiToggleHint => 'प्रश्न बैंक छोड़कर नए प्रश्न बनाएं (प्रो)';

  @override
  String get proLocked => 'प्रो';

  @override
  String get createPractice => 'अभ्यास बनाएं';

  @override
  String get changeExam => 'परीक्षा बदलें';

  @override
  String get stepSubject => 'विषय';

  @override
  String get stepTopics => 'टॉपिक';

  @override
  String get stepLevel => 'स्तर';

  @override
  String get stepQuestions => 'प्रश्न';

  @override
  String selectedCount(int count) {
    return '$count चुने गए';
  }

  @override
  String subjectWithCount(String name, int count) {
    return '$name ($count)';
  }

  @override
  String practiceSummary(String subjects, int topics, String level, int count) {
    return '$subjects · $topics टॉपिक · $level · $count प्रश्न';
  }

  @override
  String get selectAtLeastOneTopic => 'शुरू करने के लिए कम से कम 1 टॉपिक चुनें';

  @override
  String get quick10 => 'क्विक 10';

  @override
  String get quick10Hint => 'पूरी परीक्षा से मिश्रित';

  @override
  String get lastPractice => 'पिछला अभ्यास';

  @override
  String get lastPracticeHint => 'अपना पिछला सेटअप दोहराएं';

  @override
  String get weakTopics => 'कमजोर टॉपिक';

  @override
  String get weakTopicsHint => 'जहां अंक कटते हैं वहां ध्यान दें';

  @override
  String get noLastPractice => 'इस परीक्षा के लिए अभी कोई पिछला अभ्यास नहीं।';

  @override
  String get noWeakTopics =>
      'पहले कुछ सेट अभ्यास करें। फिर हम आपके कमजोर टॉपिक खोजेंगे।';

  @override
  String get quickStart => 'क्विक स्टार्ट';

  @override
  String get orBuildYourOwn => 'या अपना खुद का बनाएं';

  @override
  String get retry => 'पुनः प्रयास करें';

  @override
  String get comingSoon => 'जल्द आ रहा है';

  @override
  String get comingSoonBody =>
      'यह सुविधा बनाई जा रही है और अगले अपडेट में उपलब्ध होगी।';

  @override
  String greeting(String name) {
    return 'नमस्ते, $name';
  }

  @override
  String preparingFor(String exam) {
    return '$exam की तैयारी';
  }

  @override
  String get dailyGoal => 'आज का लक्ष्य';

  @override
  String dailyGoalProgress(int done, int total) {
    return '$total में से $done प्रश्न';
  }

  @override
  String streakDays(int count) {
    return '$count दिन की स्ट्रीक';
  }

  @override
  String get continuePreparation => 'तैयारी जारी रखें';

  @override
  String get resume => 'जारी रखें';

  @override
  String get aiGeneratorTitle => 'AI प्रश्न जनरेटर';

  @override
  String get aiGeneratorSubtitle => 'तुरंत परीक्षा-स्तरीय प्रश्न बनाएं';

  @override
  String get generateNow => 'अभी बनाएं';

  @override
  String get quickActions => 'त्वरित विकल्प';

  @override
  String get mockTests => 'मॉक टेस्ट';

  @override
  String get dailyPractice => 'दैनिक अभ्यास';

  @override
  String get previousYear => 'पिछले वर्ष के प्रश्न';

  @override
  String get analytics => 'एनालिटिक्स';

  @override
  String get examCategories => 'परीक्षा श्रेणियाँ';

  @override
  String get seeAll => 'सभी देखें';

  @override
  String get railwayExams => 'रेलवे परीक्षाएँ';

  @override
  String get sscExams => 'SSC परीक्षाएँ';

  @override
  String get bankingExams => 'बैंकिंग परीक्षाएँ';

  @override
  String examsCount(int count) {
    return '$count परीक्षाएँ';
  }

  @override
  String get performance => 'प्रदर्शन';

  @override
  String get accuracy => 'सटीकता';

  @override
  String get testsTaken => 'दिए गए टेस्ट';

  @override
  String get avgScore => 'औसत अंक';

  @override
  String get recentResults => 'हाल के परिणाम';

  @override
  String get noResultsYet => 'अभी तक कोई टेस्ट नहीं दिया';

  @override
  String get noResultsBody => 'परिणाम देखने के लिए अपना पहला मॉक टेस्ट दें।';

  @override
  String get subscriptionFree => 'फ्री प्लान';

  @override
  String subscriptionFreeBody(int left) {
    return 'आज $left AI प्रश्न शेष';
  }

  @override
  String get upgrade => 'अपग्रेड';

  @override
  String get navHome => 'होम';

  @override
  String get navSaved => 'लाइब्रेरी';

  @override
  String get navPractice => 'अभ्यास';

  @override
  String get navAnalytics => 'एनालिटिक्स';

  @override
  String get navProfile => 'प्रोफ़ाइल';

  @override
  String get notifications => 'सूचनाएँ';

  @override
  String get profile => 'प्रोफ़ाइल';

  @override
  String get language => 'भाषा';

  @override
  String get theme => 'थीम';

  @override
  String get themeSystem => 'सिस्टम';

  @override
  String get themeLight => 'लाइट';

  @override
  String get themeDark => 'डार्क';

  @override
  String get logout => 'लॉग आउट';

  @override
  String get english => 'English';

  @override
  String get hindi => 'हिन्दी';

  @override
  String get orDivider => 'या';

  @override
  String get greetingSubtitle =>
      'आइए अपनी सपनों की नौकरी की स्मार्ट तैयारी करें!';

  @override
  String get bookmarks => 'बुकमार्क';

  @override
  String get subscription => 'सदस्यता';

  @override
  String get changeLanguage => 'भाषा बदलें';

  @override
  String get aiPowered => 'AI संचालित';

  @override
  String get startNow => 'शुरू करें';

  @override
  String get chooseYourExam => 'अपनी परीक्षा चुनें';

  @override
  String get viewAll => 'सभी देखें';

  @override
  String get myProgress => 'मेरी प्रगति';

  @override
  String get prepProgressTitle => 'आपकी तैयारी की प्रगति';

  @override
  String get prepProgressBody => 'लगे रहें! आप बहुत अच्छा कर रहे हैं।';

  @override
  String get recentTestResults => 'हाल के टेस्ट परिणाम';

  @override
  String questionsCount(int count) {
    return '$count प्रश्न';
  }

  @override
  String get goPremium => 'प्रीमियम लें';

  @override
  String get goPremiumBody =>
      'असीमित AI प्रश्न, पूर्ण मॉक टेस्ट और बहुत कुछ अनलॉक करें';

  @override
  String get upgradeNow => 'अभी अपग्रेड करें';

  @override
  String get menu => 'मेनू';

  @override
  String get selectExam => 'परीक्षा चुनें';

  @override
  String get dailyPrepTitle => 'आज की तैयारी';

  @override
  String get premiumActive => 'प्रीमियम सक्रिय';

  @override
  String get premiumActiveBody => 'असीमित AI प्रश्न और पूर्ण मॉक टेस्ट';

  @override
  String get selectedExam => 'चयनित परीक्षा';

  @override
  String get goalComplete => 'लक्ष्य पूरा! बहुत बढ़िया।';

  @override
  String get chooseExamPrompt => 'परीक्षा चुनें और अपनी तैयारी शुरू करें';

  @override
  String get generateQuestions => 'प्रश्न बनाएं';

  @override
  String get quickAccess => 'त्वरित पहुँच';

  @override
  String get selectExamBody => 'वह परीक्षा चुनें जिसकी आप तैयारी कर रहे हैं';

  @override
  String get currentTarget => 'वर्तमान लक्ष्य';

  @override
  String get syllabusTitle => 'पाठ्यक्रम';

  @override
  String get selectTopics => 'विषय चुनें';

  @override
  String get clear => 'हटाएं';

  @override
  String subjectsCount(int count) {
    return '$count विषय';
  }

  @override
  String topicsCount(int count) {
    return '$count टॉपिक';
  }

  @override
  String topicsSelected(int count) {
    return '$count चयनित';
  }

  @override
  String get difficultyLevel => 'कठिनाई स्तर';

  @override
  String get difficultyEasy => 'आसान';

  @override
  String get difficultyMedium => 'मध्यम';

  @override
  String get difficultyHard => 'कठिन';

  @override
  String get numberOfQuestions => 'प्रश्नों की संख्या';

  @override
  String get generatorIncomplete =>
      'टॉपिक, कठिनाई स्तर और प्रश्नों की संख्या चुनें';

  @override
  String get generatedQuestionsTitle => 'अभ्यास प्रश्न';

  @override
  String get generatingQuestions =>
      'AI परीक्षा-स्तर के प्रश्न तैयार कर रहा है…';

  @override
  String get noQuestionsForSelection =>
      'इस चयन के लिए अभी प्रश्न उपलब्ध नहीं हैं। कोई अन्य टॉपिक या स्तर चुनें।';

  @override
  String get sampleQuestionsNote =>
      'पूर्वावलोकन मोड: ये नमूना परीक्षा-स्तर के प्रश्न हैं। ExamGenius सर्वर जुड़ने के बाद लाइव AI प्रश्न बनेंगे।';

  @override
  String fewerQuestionsNote(int available, int requested) {
    return 'इस चयन के लिए $requested में से $available प्रश्न उपलब्ध हैं';
  }

  @override
  String scoreSoFar(int correct, int attempted) {
    return 'स्कोर: $correct/$attempted';
  }

  @override
  String questionNumber(int number) {
    return 'प्र$number';
  }

  @override
  String get correctAnswer => 'सही!';

  @override
  String get incorrectAnswer => 'गलत';

  @override
  String get explanation => 'व्याख्या';

  @override
  String greetingMorning(String name) {
    return 'सुप्रभात, $name';
  }

  @override
  String greetingAfternoon(String name) {
    return 'नमस्कार, $name';
  }

  @override
  String greetingEvening(String name) {
    return 'शुभ संध्या, $name';
  }

  @override
  String get defaultStudentName => 'अभ्यर्थी';

  @override
  String get keepLearning => 'सीखते रहें, आगे बढ़ते रहें!';

  @override
  String get homeChooseExam => 'अपनी परीक्षा चुनें';

  @override
  String get railway => 'रेलवे';

  @override
  String get ssc => 'एसएससी';

  @override
  String get banking => 'बैंकिंग';

  @override
  String get mockTestsSub => 'फुल-लेंथ और टॉपिक-वाइज़';

  @override
  String get dailyPracticeSub => 'छोटे सेट, बड़ी प्रगति';

  @override
  String get previousYearPapers => 'पिछले वर्ष के पेपर';

  @override
  String get previousYearSub => 'असली परीक्षा प्रश्न (PYQs)';

  @override
  String get more => 'और';

  @override
  String get aiLabel => 'AI';

  @override
  String get doneButton => 'हो गया';

  @override
  String get singleSelection => 'एकल';

  @override
  String get multipleSelection => 'एकाधिक';

  @override
  String get selectionType => 'चयन का प्रकार';

  @override
  String get singleSelectionHint => 'एक टॉपिक चुनें';

  @override
  String get multipleSelectionHint => 'एक या अधिक टॉपिक चुनें';

  @override
  String get selectAll => 'सभी चुनें';

  @override
  String get emailOrMobile => 'ईमेल या मोबाइल नंबर';

  @override
  String get errorEmailOrMobile =>
      'मान्य ईमेल या 10 अंकों का मोबाइल नंबर दर्ज करें';

  @override
  String get rememberMe => 'मुझे याद रखें';

  @override
  String get showPassword => 'पासवर्ड दिखाएं';

  @override
  String get hidePassword => 'पासवर्ड छिपाएं';

  @override
  String get loginHeadlinePrepare => 'तैयारी करें';

  @override
  String get loginHeadlineSmarter => 'स्मार्ट तरीके से।';

  @override
  String get loginHeadlineAchieve => 'पाएं';

  @override
  String get loginHeadlineMore => 'ज़्यादा।';

  @override
  String get loginTagline =>
      'आपकी रेलवे, SSC और बैंकिंग की तैयारी यहीं से शुरू होती है।';

  @override
  String get signUp => 'साइन अप';

  @override
  String get continueWithMobileOtp => 'मोबाइल OTP से जारी रखें';

  @override
  String get forgotTitle => 'पासवर्ड भूल गए?';

  @override
  String get forgotSubtitle =>
      'अपना पंजीकृत ईमेल या मोबाइल नंबर दर्ज करें। हम आपको रीसेट लिंक या OTP भेजेंगे।';

  @override
  String get sendResetLink => 'रीसेट लिंक भेजें';

  @override
  String get rememberPassword => 'पासवर्ड याद आ गया?';

  @override
  String get resetSentTitle => 'अपना इनबॉक्स देखें';

  @override
  String resetSentBody(String target) {
    return 'हमने पासवर्ड रीसेट निर्देश $target पर भेज दिए हैं';
  }

  @override
  String get backToLogin => 'लॉगिन पर वापस जाएं';

  @override
  String get didntReceive => 'नहीं मिला?';

  @override
  String get resend => 'फिर से भेजें';

  @override
  String get resetSecureNote =>
      'आपकी सुरक्षा के लिए, लिंक 15 मिनट में समाप्त हो जाएगा।';

  @override
  String questionOfTotal(int current, int total) {
    return 'प्रश्न $current / $total';
  }

  @override
  String answeredOfTotal(int answered, int total) {
    return '$answered/$total उत्तर दिए';
  }

  @override
  String get previousQuestion => 'पिछला';

  @override
  String get nextQuestion => 'अगला';

  @override
  String get clearAnswer => 'उत्तर हटाएं';

  @override
  String get questionPalette => 'प्रश्न पैलेट';

  @override
  String get paletteAnswered => 'उत्तर दिया';

  @override
  String get paletteNotAnswered => 'उत्तर नहीं दिया';

  @override
  String get paletteCurrent => 'वर्तमान';

  @override
  String get submitTest => 'टेस्ट सबमिट करें';

  @override
  String answerAllToSubmit(int left) {
    return 'सबमिट के लिए सभी प्रश्नों के उत्तर दें ($left शेष)';
  }

  @override
  String get allAnsweredReady =>
      'सभी प्रश्नों के उत्तर दे दिए गए। अब आप सबमिट कर सकते हैं।';

  @override
  String timeLeftLabel(String time) {
    return 'शेष समय $time';
  }

  @override
  String get timeUpSubmitting => 'समय समाप्त! आपका टेस्ट सबमिट हो रहा है…';

  @override
  String get leaveTestTitle => 'टेस्ट छोड़ें?';

  @override
  String get leaveTestBody => 'आपके उत्तर सेव नहीं होंगे।';

  @override
  String get leaveTest => 'छोड़ें';

  @override
  String get continueTest => 'टेस्ट जारी रखें';

  @override
  String get selectOptionHint => 'एक विकल्प चुनें';

  @override
  String get submitConfirmTitle => 'टेस्ट सबमिट करें';

  @override
  String get submitConfirmBody =>
      'क्या आप वाकई अपना टेस्ट सबमिट करना चाहते हैं?';

  @override
  String get totalQuestions => 'कुल प्रश्न';

  @override
  String get answeredQuestions => 'उत्तर दिए';

  @override
  String get unansweredQuestions => 'उत्तर नहीं दिए';

  @override
  String get timeRemaining => 'शेष समय';

  @override
  String get submitWarningUnanswered =>
      'बिना उत्तर वाले प्रश्नों के 0 अंक मिलेंगे।';

  @override
  String get submitNoChanges => 'सबमिट करने के बाद आप उत्तर नहीं बदल सकते।';

  @override
  String get cancel => 'रद्द करें';

  @override
  String get submittingTest => 'आपका टेस्ट सबमिट हो रहा है…';

  @override
  String get submitFailed =>
      'टेस्ट सबमिट नहीं हो सका। अपना कनेक्शन जांचें और फिर से प्रयास करें।';

  @override
  String get testCompleted => 'टेस्ट पूरा हुआ';

  @override
  String get finalScore => 'अंतिम स्कोर';

  @override
  String get correctAnswers => 'सही';

  @override
  String get incorrectAnswers => 'गलत';

  @override
  String get backToDashboard => 'डैशबोर्ड पर वापस जाएं';

  @override
  String get autoSubmittedNote =>
      'समय समाप्त हो गया, इसलिए आपका टेस्ट अपने आप सबमिट हो गया।';

  @override
  String get congratulations => 'बधाई हो!';

  @override
  String completedOn(String date) {
    return '$date को पूरा किया';
  }

  @override
  String get unattempted => 'छोड़े गए';

  @override
  String get accuracyLabel => 'सटीकता';

  @override
  String scoreOutOf(String max) {
    return '$max में से';
  }

  @override
  String get markingScheme => '+1 सही · −0.25 गलत · 0 छोड़े गए';

  @override
  String get answerBreakdown => 'सही बनाम गलत';

  @override
  String get timeTaken => 'लिया गया समय';

  @override
  String get avgPerQuestion => 'प्रति प्रश्न औसत';

  @override
  String get performanceAnalysis => 'प्रदर्शन विश्लेषण';

  @override
  String get strongTopics => 'मजबूत टॉपिक';

  @override
  String get quickWeakTopics => 'कमजोर टॉपिक';

  @override
  String get noneYet => 'अभी कोई नहीं';

  @override
  String get topicWiseAccuracy => 'टॉपिक-वार सटीकता';

  @override
  String topicScore(int correct, int total) {
    return '$correct/$total सही';
  }

  @override
  String get recommendedPractice => 'सुझाया गया अभ्यास';

  @override
  String recommendRevise(String topic, int correct, int total) {
    return '$topic दोहराएं: आपने $total में से $correct सही किए। इसी स्तर पर फिर से अभ्यास करें।';
  }

  @override
  String get recommendNextLevel =>
      'बहुत बढ़िया! सुधार जारी रखने के लिए अगला कठिनाई स्तर आज़माएं।';

  @override
  String get recommendKeepGoing =>
      'अच्छा प्रयास! व्याख्याएं पढ़ें और अपनी गलतियों का फिर से अभ्यास करें।';

  @override
  String get reviewAnswers => 'उत्तर देखें';

  @override
  String get savePractice => 'अभ्यास सेव करें';

  @override
  String get retryWrong => 'गलत प्रश्न फिर से करें';

  @override
  String get reviewTitle => 'उत्तर समीक्षा';

  @override
  String get filterAll => 'सभी';

  @override
  String filterWithCount(String label, int count) {
    return '$label ($count)';
  }

  @override
  String get yourAnswer => 'आपका उत्तर';

  @override
  String get correctAnswerLabel => 'सही उत्तर';

  @override
  String get notAnswered => 'उत्तर नहीं दिया';

  @override
  String get statusCorrect => 'सही';

  @override
  String get statusIncorrect => 'गलत';

  @override
  String get statusUnattempted => 'छोड़ा गया';

  @override
  String get whyCorrect => 'यह सही क्यों है';

  @override
  String get whyWrong => 'आपका उत्तर गलत क्यों था';

  @override
  String wrongChoiceNote(String yours, String correct) {
    return 'आपने $yours चुना, लेकिन सही उत्तर $correct है।';
  }

  @override
  String unattemptedNote(String correct) {
    return 'आपने यह प्रश्न छोड़ दिया। सही उत्तर $correct है।';
  }

  @override
  String get explanationTitle => 'व्याख्या';

  @override
  String get stepByStep => 'चरण-दर-चरण हल';

  @override
  String get formulaTitle => 'सूत्र';

  @override
  String get conceptTitle => 'संक्षिप्त अवधारणा';

  @override
  String get tipTitle => 'सीखने की टिप';

  @override
  String stepLabel(int n) {
    return 'चरण $n';
  }

  @override
  String get noReviewItems => 'इस फ़िल्टर में कोई प्रश्न नहीं।';

  @override
  String optionCorrectLabel(String letter, String text) {
    return 'विकल्प $letter, सही उत्तर: $text';
  }

  @override
  String optionWrongLabel(String letter, String text) {
    return 'विकल्प $letter, आपका गलत उत्तर: $text';
  }

  @override
  String get noWrongToRetry =>
      'दोबारा करने के लिए कोई गलत उत्तर नहीं। बहुत बढ़िया!';

  @override
  String get savingPractice => 'सेव हो रहा है…';

  @override
  String get practiceSaved => 'मेरे अभ्यास में सेव किया गया';

  @override
  String get saveSuccess =>
      'सभी प्रश्न, उत्तर, व्याख्याएं और आपका स्कोरकार्ड सेव हो गया।';

  @override
  String get saveFailed =>
      'आपका अभ्यास सेव नहीं हो सका। अपना कनेक्शन जांचें और फिर से प्रयास करें।';

  @override
  String get mySavedPractice => 'मेरे सेव किए गए अभ्यास';

  @override
  String get viewAction => 'देखें';

  @override
  String get savedEmptyTitle => 'आपकी लाइब्रेरी खाली है';

  @override
  String get savedEmptyBody =>
      'टेस्ट के बाद, स्कोरकार्ड पर अभ्यास सेव करें दबाएं ताकि दोहराने के लिए यह यहां रहे।';

  @override
  String savedOn(String date) {
    return '$date को सेव किया';
  }

  @override
  String questionsShort(int count) {
    return '$count प्रश्न';
  }

  @override
  String get reviewPractice => 'देखें';

  @override
  String get practiceAgain => 'फिर से अभ्यास';

  @override
  String get retryWrongShort => 'गलत दोबारा';

  @override
  String get deletePractice => 'हटाएं';

  @override
  String get deletePracticeTitle => 'यह अभ्यास हटाएं?';

  @override
  String get deletePracticeBody =>
      'यह अभ्यास सेट, इसके प्रयासों का इतिहास, बुकमार्क और नोट्स हमेशा के लिए हटा दिए जाएंगे।';

  @override
  String get practiceDeleted => 'अभ्यास हटा दिया गया।';

  @override
  String get deleteFailed =>
      'हटाया नहीं जा सका। अपना कनेक्शन जांचें और फिर से प्रयास करें।';

  @override
  String get scoreLabel => 'स्कोर';

  @override
  String get moreActions => 'और विकल्प';

  @override
  String accuracyChartLabel(String percent) {
    return 'सटीकता $percent';
  }

  @override
  String optionLabel(String letter, String text) {
    return 'विकल्प $letter: $text';
  }

  @override
  String get orUpper => 'या';

  @override
  String get myLibrary => 'मेरी लर्निंग लाइब्रेरी';

  @override
  String get libraryStatSets => 'अभ्यास सेट';

  @override
  String get libraryStatQuestions => 'प्रश्न';

  @override
  String get libraryStatNotes => 'नोट्स';

  @override
  String get libraryCategories => 'आपकी लाइब्रेरी';

  @override
  String librarySetsCount(int count) {
    String _temp0 = intl.Intl.pluralLogic(
      count,
      locale: localeName,
      other: '$count सेट',
      one: '1 सेट',
      zero: 'अभी कोई सेट नहीं',
    );
    return '$_temp0';
  }

  @override
  String get recentPracticeSets => 'हाल ही में बनाए गए';

  @override
  String get libraryEmptyTitle => 'आपकी लाइब्रेरी खाली है';

  @override
  String get libraryEmptyBody =>
      'आप जो भी अभ्यास सेट बनाते हैं, वह प्रश्नों, उत्तरों और व्याख्याओं के साथ यहां अपने आप सेव हो जाता है।';

  @override
  String categoryLibraryTitle(String category) {
    return '$category लाइब्रेरी';
  }

  @override
  String categoryEmptyTitle(String category) {
    return 'अभी कोई $category अभ्यास नहीं';
  }

  @override
  String get categoryEmptyBody =>
      'इस श्रेणी की किसी परीक्षा के लिए अभ्यास सेट बनाएं, वह यहां दिखेगा।';

  @override
  String get noMatchingSets => 'इन फ़िल्टर से कोई अभ्यास सेट नहीं मिला';

  @override
  String get clearFilters => 'फ़िल्टर हटाएं';

  @override
  String get searchSetsHint => 'परीक्षा, विषय या टॉपिक खोजें';

  @override
  String get filterExam => 'परीक्षा';

  @override
  String get filterSubject => 'विषय';

  @override
  String get filterTopic => 'टॉपिक';

  @override
  String get filterDifficulty => 'कठिनाई';

  @override
  String get filterLanguage => 'भाषा';

  @override
  String get filterDate => 'तारीख';

  @override
  String get filterAny => 'सभी';

  @override
  String get sortLatest => 'नए पहले';

  @override
  String get sortOldest => 'पुराने पहले';

  @override
  String get dateLast7 => 'पिछले 7 दिन';

  @override
  String get dateLast30 => 'पिछले 30 दिन';

  @override
  String get dateCustom => 'तारीख चुनें…';

  @override
  String get dateAny => 'कभी भी';

  @override
  String get notAttempted => 'प्रयास नहीं किया';

  @override
  String attemptsCount(int count) {
    String _temp0 = intl.Intl.pluralLogic(
      count,
      locale: localeName,
      other: '$count प्रयास',
      one: '1 प्रयास',
    );
    return '$_temp0';
  }

  @override
  String get latestScore => 'नवीनतम स्कोर';

  @override
  String get viewHistory => 'इतिहास';

  @override
  String get attemptFirstToReview =>
      'पहले यह सेट हल करें — सबमिट करने के बाद उत्तर और व्याख्या खुलेंगे।';

  @override
  String get loadMore => 'और देखें';

  @override
  String get savedToLibrary => 'आपकी लाइब्रेरी में अपने आप सेव हो गया';

  @override
  String get openLibrary => 'लाइब्रेरी खोलें';

  @override
  String get openingPractice => 'अभ्यास खुल रहा है…';

  @override
  String get aiStudyNotes => 'AI स्टडी नोट्स';

  @override
  String get aiStudyNotesSub => 'उदाहरण सहित विस्तृत नोट्स';

  @override
  String get notesChooseCategory => 'श्रेणी चुनें';

  @override
  String get notesChooseCategoryBody =>
      'अपनी परीक्षा श्रेणी चुनें, फिर परीक्षा और पढ़ने का टॉपिक।';

  @override
  String get notesChooseTopic => 'टॉपिक चुनें';

  @override
  String notesChooseTopicBody(String exam) {
    return 'नोट्स बनाने के लिए $exam सिलेबस से एक टॉपिक चुनें।';
  }

  @override
  String get createNotesTitle => 'नोट्स बनाएँ';

  @override
  String get notesExam => 'परीक्षा';

  @override
  String get notesSubject => 'विषय';

  @override
  String get notesTopic => 'टॉपिक';

  @override
  String get notesLevel => 'व्याख्या का स्तर';

  @override
  String get noteLevelBasic => 'बेसिक';

  @override
  String get noteLevelExam => 'परीक्षा स्तर';

  @override
  String get noteLevelAdvanced => 'एडवांस्ड';

  @override
  String get notesSections => 'नोट्स में शामिल करें';

  @override
  String get notesSectionsReset => 'रीसेट';

  @override
  String get secExplanation => 'विस्तृत अवधारणा व्याख्या';

  @override
  String get secDefinitions => 'परिभाषाएँ';

  @override
  String get secExamples => 'वास्तविक जीवन के उदाहरण';

  @override
  String get secStepByStep => 'चरण-दर-चरण व्याख्या';

  @override
  String get secDiagrams => 'डायग्राम और फ्लोचार्ट';

  @override
  String get secGraphs => 'ग्राफ़ (जहाँ उपयोगी हो)';

  @override
  String get secFormulas => 'सूत्र और तालिकाएँ';

  @override
  String get secTips => 'परीक्षा टिप्स और ट्रिक्स';

  @override
  String get secMistakes => 'आम गलतियाँ';

  @override
  String get secKeyPoints => 'महत्वपूर्ण परीक्षा बिंदु';

  @override
  String get secRevision => 'त्वरित रिवीजन नोट्स';

  @override
  String get secMcqs => 'व्याख्या सहित टॉपिक MCQ';

  @override
  String get notesPickOneSection => 'कम से कम एक भाग चुनें।';

  @override
  String get generateNotes => 'पूरे नोट्स बनाएँ';

  @override
  String get generatingNotes =>
      'आपके नोट्स लिखे जा रहे हैं… इसमें एक मिनट तक लग सकता है।';

  @override
  String get notesFailed => 'नोट्स नहीं बन सके। कुछ भी सेव नहीं हुआ।';

  @override
  String get notesSaved => 'आपकी लाइब्रेरी में सेव हो गया';

  @override
  String get notesContents => 'विषय-सूची';

  @override
  String get nOverview => 'टॉपिक परिचय';

  @override
  String get nDetailed => 'विस्तृत व्याख्या';

  @override
  String get nConcepts => 'महत्वपूर्ण अवधारणाएँ';

  @override
  String get nExamples => 'उदाहरण';

  @override
  String get nDiagrams => 'डायग्राम, फ्लोचार्ट और ग्राफ़';

  @override
  String get nFormulas => 'सूत्र और तालिकाएँ';

  @override
  String get nTips => 'परीक्षा टिप्स और ट्रिक्स';

  @override
  String get nMistakes => 'आम गलतियाँ';

  @override
  String get nKeyPoints => 'महत्वपूर्ण परीक्षा बिंदु';

  @override
  String get nRevision => 'त्वरित रिवीजन';

  @override
  String get nMcqs => 'महत्वपूर्ण प्रश्न और MCQ';

  @override
  String get nNext => 'आगे क्या पढ़ें';

  @override
  String noteStep(int n) {
    return 'चरण $n';
  }

  @override
  String noteAnswer(String answer) {
    return 'उत्तर: $answer';
  }

  @override
  String get noteShowAnswer => 'उत्तर दिखाएँ';

  @override
  String get noteHideAnswer => 'उत्तर छिपाएँ';

  @override
  String get noteNotFound => 'यह नोट नहीं खुल सका।';

  @override
  String get noteExpandAll => 'सब खोलें';

  @override
  String get noteCollapseAll => 'सब बंद करें';

  @override
  String get myPracticeSets => 'मेरे अभ्यास सेट';

  @override
  String get myStudyNotes => 'मेरे स्टडी नोट्स';

  @override
  String notesLibraryTitle(String category) {
    return '$category नोट्स';
  }

  @override
  String notesCount(int count) {
    String _temp0 = intl.Intl.pluralLogic(
      count,
      locale: localeName,
      other: '$count नोट्स',
      one: '1 नोट',
      zero: 'अभी कोई नोट्स नहीं',
    );
    return '$_temp0';
  }

  @override
  String get searchNotesHint => 'टॉपिक, विषय या परीक्षा से खोजें';

  @override
  String notesEmptyTitle(String category) {
    return 'अभी कोई $category नोट्स नहीं';
  }

  @override
  String get notesEmptyBody =>
      'किसी भी टॉपिक के AI स्टडी नोट्स बनाएँ — वे यहाँ अपने-आप सेव होंगे।';

  @override
  String get noMatchingNotes => 'इन फ़िल्टर से कोई नोट्स नहीं मिले';

  @override
  String get createNotesCta => 'नोट्स बनाएँ';

  @override
  String noteCreatedOn(String date) {
    return '$date को बनाया';
  }

  @override
  String get noteBookmark => 'बुकमार्क करें';

  @override
  String get noteRemoveBookmark => 'बुकमार्क हटाएँ';

  @override
  String get noteBookmarked => 'नोट बुकमार्क हो गया';

  @override
  String get noteUnbookmarked => 'बुकमार्क हटा दिया';

  @override
  String get noteMoreActions => 'और विकल्प';

  @override
  String get personalNote => 'व्यक्तिगत नोट';

  @override
  String get personalNoteHint => 'अपने पॉइंट, शॉर्टकट या संदेह लिखें…';

  @override
  String get personalNoteAdd => 'व्यक्तिगत नोट जोड़ें';

  @override
  String get personalNoteEdit => 'बदलें';

  @override
  String get personalNoteSaved => 'व्यक्तिगत नोट सेव हो गया';

  @override
  String get noteSave => 'सेव करें';

  @override
  String get noteDelete => 'नोट हटाएँ';

  @override
  String get noteDeleteTitle => 'यह नोट हटाएँ?';

  @override
  String get noteDeleteBody =>
      'यह नोट और इस पर आपका व्यक्तिगत नोट हमेशा के लिए हट जाएगा।';

  @override
  String get noteDeleted => 'नोट हटा दिया गया';

  @override
  String get quickRevision => 'त्वरित रिवीजन';

  @override
  String get flashcards => 'फ्लैशकार्ड';

  @override
  String get flashcardTapToFlip => 'उत्तर देखने के लिए कार्ड पर टैप करें';

  @override
  String flashcardCount(int n, int total) {
    return '$n / $total';
  }

  @override
  String get flashcardPrev => 'पिछला';

  @override
  String get flashcardNext => 'अगला';

  @override
  String get noFlashcards =>
      'इस नोट में फ्लैशकार्ड बनाने लायक अवधारणाएँ या सूत्र नहीं हैं।';

  @override
  String get noRevision => 'इस नोट में रिवीजन पॉइंट नहीं हैं।';

  @override
  String get notesViewAll => 'सभी';

  @override
  String get notesViewBookmarked => 'बुकमार्क';

  @override
  String get notesViewPersonal => 'व्यक्तिगत नोट्स';

  @override
  String get noBookmarkedNotes => 'यहाँ अभी कोई बुकमार्क नोट नहीं';

  @override
  String get noBookmarkedNotesBody =>
      'किसी नोट पर बुकमार्क आइकन टैप करें, वह यहाँ दिखेगा।';

  @override
  String get noPersonalNotes => 'यहाँ अभी कोई व्यक्तिगत नोट नहीं';

  @override
  String get noPersonalNotesBody =>
      'कोई नोट खोलें और अपने पॉइंट जोड़ें — वे यहाँ दिखेंगे।';

  @override
  String get historyTitle => 'अभ्यास इतिहास';

  @override
  String get historyEmpty =>
      'अभी कोई प्रयास नहीं। इतिहास बनाने के लिए यह सेट हल करें।';

  @override
  String historyAttempt(int n) {
    return 'प्रयास $n';
  }

  @override
  String historyLine(String score, String max, String percent) {
    return 'स्कोर $score/$max · सटीकता $percent';
  }

  @override
  String get learningPath => 'लर्निंग पाथ';

  @override
  String get openLearningPath => 'लर्निंग पाथ';

  @override
  String learningPathProgress(int done, int total) {
    return '$total में से $done टॉपिक पूरे';
  }

  @override
  String learningTopicPosition(int n, int total) {
    return 'टॉपिक $n / $total';
  }

  @override
  String get markCompleted => 'पूरा हुआ चिह्नित करें';

  @override
  String get markedCompleted => 'पूरा हुआ चिह्नित किया';

  @override
  String get markedNotCompleted => 'अधूरा चिह्नित किया';

  @override
  String get continueNextTopic => 'अगले टॉपिक पर जाएँ';

  @override
  String get statusCompleted => 'पूरा';

  @override
  String get statusCurrent => 'वर्तमान';

  @override
  String get statusUpcoming => 'आगामी';

  @override
  String get notesReady => 'नोट्स तैयार';

  @override
  String get allTopicsCompleted => 'सभी टॉपिक पूरे — बहुत बढ़िया!';

  @override
  String get nextTopicHint => 'नोट्स बनाने के लिए टॉपिक पर टैप करें';

  @override
  String get errorAiQuota =>
      'आज की AI सीमा पूरी हो गई है। आपका चयन सुरक्षित है — कृपया बाद में फिर प्रयास करें।';

  @override
  String get sampleContentLabel =>
      'डेवलपमेंट सैंपल — प्लेसहोल्डर सामग्री। AI से बनी नहीं, सत्यापित अध्ययन सामग्री नहीं।';

  @override
  String get outlineDraft => 'ड्राफ्ट रूपरेखा — समीक्षा में';

  @override
  String outlineProgress(int done, int total) {
    return '$total में से $done सेक्शन पूरे';
  }

  @override
  String get outlineContinue => 'जारी रखें';

  @override
  String get outlineCoverageComplete => 'सभी सेक्शन पूरे';

  @override
  String get learningModeQuick => 'त्वरित रिवीजन';

  @override
  String get learningModeDetailed => 'विस्तृत';

  @override
  String get learningModeComplete => 'पूर्ण तैयारी';

  @override
  String get sectionStatePending => 'शुरू नहीं';

  @override
  String get sectionStateGenerated => 'पढ़ने के लिए तैयार';

  @override
  String get sectionStateCompleted => 'पूरा';

  @override
  String get sectionStateFailed => 'लोड नहीं हुआ — फिर से टैप करें';

  @override
  String get sectionRecommended => 'अनुशंसित';

  @override
  String get sectionAiSuggested => 'AI-सुझाया';

  @override
  String get sectionOftenTested => 'अक्सर पूछा जाता है';

  @override
  String get sectionPreparing => 'यह सेक्शन तैयार हो रहा है…';

  @override
  String get sectionMarkComplete => 'पूरा करें';

  @override
  String get sectionMarkedComplete => 'पूरा';

  @override
  String get sectionPrevious => 'पिछला';

  @override
  String get sectionNext => 'अगला';

  @override
  String sectionOf(int index, int total) {
    return 'सेक्शन $index / $total';
  }

  @override
  String get limitDailyAiTitle => 'आज का AI सेट इस्तेमाल हो गया';

  @override
  String limitDailyAiBody(int max) {
    return 'आपके प्लान में प्रतिदिन $max AI-जनित प्रैक्टिस सेट शामिल हैं। आप अभी भी प्रश्न बैंक से अभ्यास कर सकते हैं, या अधिक AI सेट के लिए Premium लें।';
  }

  @override
  String get limitAiNotInPlanTitle => 'AI प्रश्न Premium सुविधा है';

  @override
  String get limitAiNotInPlanBody =>
      'आपका प्लान प्रश्न बैंक का उपयोग करता है। नए AI प्रश्नों के लिए Premium लें।';

  @override
  String get planBadgeFree => 'FREE';

  @override
  String get planBadgePro => 'PREMIUM';

  @override
  String get practiceTypeTitle => 'अभ्यास का प्रकार';

  @override
  String get practiceTypeQuick => 'त्वरित अभ्यास';

  @override
  String get practiceTypeQuickHint =>
      'इस परीक्षा के सभी विषयों से मिले-जुले प्रश्न';

  @override
  String get practiceTypeTopics => 'टॉपिक-वार';

  @override
  String get practiceTypeTopicsHint => 'विषय और टॉपिक चुनें';

  @override
  String get questionSourceTitle => 'प्रश्नों का स्रोत';

  @override
  String get sourceBank => 'प्रश्न बैंक';

  @override
  String get sourceBankHint => 'संग्रहीत अभ्यास प्रश्न';

  @override
  String get sourceAi => 'AI-जनित';

  @override
  String get sourceAiHint => 'आपके लिए नए प्रश्न';

  @override
  String get sourceAiNote =>
      'AI-जनित अभ्यास प्रश्न — पिछले वर्ष के प्रश्नपत्र नहीं।';

  @override
  String usageSetsLeft(int left, int total) {
    return 'आज $total में से $left प्रैक्टिस सेट बाकी';
  }

  @override
  String usageQuestionsLeft(int left) {
    return 'आज $left प्रश्न बाकी (फेयर यूज़)';
  }

  @override
  String aiCreditsLeft(int left) {
    return 'आज बचे AI सेट: $left';
  }

  @override
  String get aiCreditsIncluded => 'AI सेट शामिल';

  @override
  String startPracticeCount(int count) {
    return 'अभ्यास शुरू करें – $count प्रश्न';
  }

  @override
  String generateAiCount(int count) {
    return 'AI प्रश्न बनाएँ – $count प्रश्न';
  }

  @override
  String get searchTopics => 'टॉपिक खोजें';

  @override
  String get noTopicsMatch => 'कोई टॉपिक नहीं मिला';

  @override
  String get customCount => 'कस्टम';

  @override
  String get customCountTitle => 'प्रश्नों की संख्या';

  @override
  String customCountHint(int max) {
    return '1 से $max के बीच';
  }

  @override
  String get apply => 'लागू करें';

  @override
  String get bankInsufficientTitle => 'पर्याप्त संग्रहीत प्रश्न नहीं';

  @override
  String bankInsufficientBody(int available, int requested) {
    return 'आपके चयन से केवल $available संग्रहीत प्रश्न मेल खाते हैं। आपने $requested माँगे।';
  }

  @override
  String get bankNoneBody =>
      'आपके चयन से अभी कोई संग्रहीत प्रश्न मेल नहीं खाता।';

  @override
  String bankUseAvailable(int available) {
    return '$available प्रश्नों का अभ्यास करें';
  }

  @override
  String get bankUseAi => 'AI-जनित प्रश्न उपयोग करें';

  @override
  String get changeSelection => 'चयन बदलें';

  @override
  String lastPracticeDetails(int count, String level) {
    return '$count प्रश्न · $level';
  }

  @override
  String get questionsLabel => 'प्रश्न';

  @override
  String get aiQuestionsBadge => 'AI-जनित';

  @override
  String get bankQuestionsBadge => 'प्रश्न बैंक';

  @override
  String get nObjectives => 'सीखने के उद्देश्य';

  @override
  String get nTimeline => 'समयरेखा';

  @override
  String get nSql => 'SQL उदाहरण';

  @override
  String get nSqlOutput => 'अपेक्षित आउटपुट';

  @override
  String get nDerivations => 'व्युत्पत्ति';

  @override
  String get nKeyFacts => 'महत्वपूर्ण तथ्य';

  @override
  String get nPractice => 'अभ्यास प्रश्न';

  @override
  String get nRelated => 'संबंधित अवधारणाएँ';

  @override
  String get nFurther => 'आगे क्या पढ़ें';

  @override
  String get showAnswer => 'उत्तर देखें';

  @override
  String get treeNextRecommended => 'अगला सुझाया गया';

  @override
  String treeSectionsProgress(int done, int total) {
    return '$total में से $done सेक्शन पढ़े';
  }

  @override
  String treeContentReady(int ready, int total) {
    return 'सामग्री तैयार: $total में से $ready';
  }

  @override
  String get contentReady => 'सामग्री तैयार';

  @override
  String get contentNotGenerated => 'अभी तैयार नहीं';

  @override
  String get contentGenerating => 'तैयार हो रही है';

  @override
  String get contentIncomplete => 'अधूरी — फिर से प्रयास करें';

  @override
  String get contentFailed => 'तैयार नहीं हो सकी';

  @override
  String get progressStudied => 'पढ़ लिया';

  @override
  String outlineContentCoverage(int ready, int total) {
    return 'सामग्री कवरेज: $total में से $ready सेक्शन तैयार';
  }

  @override
  String outlineYourProgress(int done, int total) {
    return 'आपकी प्रगति: $total में से $done सेक्शन पढ़े';
  }

  @override
  String get sectionGeneratingTitle => 'यह सेक्शन तैयार हो रहा है';

  @override
  String get sectionGeneratingBody =>
      'यह अभी तैयार किया जा रहा है। कुछ सेकंड बाद फिर देखें।';

  @override
  String get checkAgain => 'फिर देखें';

  @override
  String get errorContentIncomplete =>
      'यह सेक्शन अभी हमारे गुणवत्ता मानक तक पूरा नहीं हो सका। कुछ भी सहेजा नहीं गया — कृपया फिर से प्रयास करें।';

  @override
  String sectionMissingList(String items) {
    return 'अभी बाकी: $items';
  }

  @override
  String get statusAiChecked => 'AI द्वारा जाँचा गया · विशेषज्ञ समीक्षा नहीं';

  @override
  String get statusReviewed => 'विशेषज्ञ द्वारा समीक्षित';

  @override
  String get statusUnderReview => 'प्रीव्यू — समीक्षा बाकी';

  @override
  String get statusFactsUnverified => 'तथ्य स्वतंत्र रूप से सत्यापित नहीं';

  @override
  String get statusStructureOnly =>
      'केवल संरचना जाँची गई (कवरेज सूची अभी नहीं)';

  @override
  String get draftLabel => 'ड्राफ्ट';

  @override
  String get recContinue => 'जहाँ छोड़ा था वहीं से जारी रखें';

  @override
  String get recRevise => 'इन टॉपिक्स को दोहराएँ';

  @override
  String recAccuracy(int pct, int attempted) {
    return 'अभ्यास में $pct% सटीकता ($attempted प्रश्न)';
  }

  @override
  String get recStudyFirst => 'नोट्स पढ़ें';

  @override
  String get recReviseNotes => 'नोट्स दोहराएँ';

  @override
  String progressTopicsDone(int done, int total) {
    return '$total में से $done टॉपिक पूरे';
  }

  @override
  String prepTitle(String category) {
    return '$category तैयारी';
  }

  @override
  String get stepExam => 'परीक्षा';

  @override
  String get chooseSubjectFirst => 'टॉपिक देखने के लिए विषय चुनें';

  @override
  String get clearTopics => 'हटाएँ';

  @override
  String showAllTopics(int count) {
    return 'सभी देखें ($count)';
  }

  @override
  String get showFewer => 'कम देखें';

  @override
  String get moreQuestionsPremium =>
      'प्रति सेट 20, 30 और 40 प्रश्न Premium में उपलब्ध हैं।';

  @override
  String get conceptSearchHint => 'अध्याय और अवधारणाएँ खोजें';

  @override
  String get clearSearch => 'खोज साफ़ करें';

  @override
  String get conceptNoMatch => 'आपकी खोज से कोई अध्याय या अवधारणा नहीं मिली।';

  @override
  String get expand => 'खोलें';

  @override
  String get collapse => 'बंद करें';

  @override
  String get stepConcepts => 'अध्याय और अवधारणाएँ';

  @override
  String conceptsSelected(int count) {
    return '$count अवधारणाएँ';
  }

  @override
  String get selectConceptHint =>
      'अध्याय खोलें और एक अंतिम स्तर की अवधारणा चुनें';

  @override
  String get notesExactConcept => 'सटीक अवधारणा चुनें';

  @override
  String get notesExactConceptBody =>
      'रेलवे गणित के किसी एक अध्याय, विषय या अवधारणा के नोट्स';

  @override
  String get notesConceptPickerTitle => 'गणित की अवधारणाएँ';

  @override
  String get syllabusUnverifiedNote =>
      'पाठ्यक्रम परीक्षा-तैयारी स्रोतों पर आधारित; आधिकारिक सत्यापन बाकी है।';

  @override
  String get summaryAll => 'सभी';

  @override
  String summaryMore(int count) {
    return '+$count और';
  }

  @override
  String get chapterIndexMissingTitle => 'इस विषय की अध्याय सूची अभी नहीं है';

  @override
  String get chapterIndexMissingBody =>
      'AI इसे बना सकता है: विषय को आसान से कठिन भागों में बाँटकर। पढ़ाई शुरू करने से पहले एक समीक्षक इसकी जाँच करता है।';

  @override
  String get chapterIndexBuild => 'अध्याय सूची बनाएँ';

  @override
  String get chapterIndexPendingTitle => 'अध्याय सूची समीक्षा की प्रतीक्षा में';

  @override
  String get chapterIndexPendingBody =>
      'समीक्षक की स्वीकृति मिलते ही यह यहाँ खुलेगी। कृपया बाद में देखें।';

  @override
  String get outlineAiReviewed => 'AI द्वारा बनी सूची · समीक्षित';

  @override
  String get outlineRevisionPlan => 'अंतिम पुनरावृत्ति योजना';

  @override
  String get notesStepCategory => 'परीक्षा श्रेणी';

  @override
  String get notesStepTopic => 'विषय';

  @override
  String get notesTopicHint =>
      'कोई अध्याय और विषय खोलें, फिर अंतिम-स्तर का केवल एक उपविषय चुनें। अध्याय और विषय केवल खुलते और बंद होते हैं।';

  @override
  String get notesSelectedSubtopic => 'चुना गया उपविषय';

  @override
  String get revisionChooseUnit => 'एक इकाई चुनें';

  @override
  String get notesNoTreeHint => 'एक विषय चुनें।';

  @override
  String get notesLanguageLabel => 'नोट्स की भाषा';

  @override
  String get topicSummaryTitle => 'विषय का परिचय';

  @override
  String get topicSummaryCovers => 'इस विषय में क्या शामिल है';

  @override
  String get topicSummarySubtopics => 'शामिल उपविषय';

  @override
  String get topicSummaryConcepts => 'महत्वपूर्ण अवधारणाएँ';

  @override
  String get topicSummaryDefinitions => 'महत्वपूर्ण परिभाषाएँ';

  @override
  String get topicSummaryFormulas => 'सूत्र';

  @override
  String get topicSummaryPrinciples => 'सिद्धांत और नियम';

  @override
  String get topicSummaryExamFocus => 'परीक्षा की दृष्टि से महत्वपूर्ण';

  @override
  String get topicSummaryUnavailable =>
      'परिचय लोड नहीं हो सका। आप फिर भी नोट्स बना सकते हैं।';

  @override
  String get generateCompleteNotes => 'पूरे नोट्स बनाएँ';

  @override
  String get notesSelectTopicFirst =>
      'नोट्स बनाने के लिए अंतिम-स्तर का एक उपविषय चुनें';

  @override
  String genElapsed(String time) {
    return '$time बीते';
  }

  @override
  String get genLeaveHint =>
      'आप यह स्क्रीन छोड़ सकते हैं। नोट्स तैयार होने पर आपकी लाइब्रेरी में सहेजे जाएँगे।';

  @override
  String get genFailedTitle => 'नोट्स नहीं बने';

  @override
  String get genNothingSaved =>
      'कुछ भी सहेजा या गिना नहीं गया। आपका चयन बना हुआ है।';

  @override
  String get errorAiOverloaded =>
      'AI मॉडल पर अभी बहुत भार है। कृपया एक मिनट बाद फिर कोशिश करें।';

  @override
  String get errorAiTimeout =>
      'AI ने उत्तर देने में बहुत समय लिया। कृपया फिर कोशिश करें।';

  @override
  String get errorAiTruncated =>
      'AI का उत्तर पूरा होने से पहले कट गया, इसलिए सहेजा नहीं गया। कृपया फिर कोशिश करें।';

  @override
  String get errorAiIncomplete =>
      'AI नोट्स में पूरा विषय शामिल नहीं था, इसलिए सहेजे नहीं गए। कृपया फिर कोशिश करें।';

  @override
  String get errorAiNetwork =>
      'सर्वर AI सेवा तक नहीं पहुँच सका। कृपया फिर कोशिश करें।';

  @override
  String get errorAiNotConfigured =>
      'इस सर्वर पर AI स्टडी नोट्स अभी उपलब्ध नहीं हैं।';

  @override
  String get errorAiAuthFailed =>
      'AI सेवा का प्रमाणीकरण (authentication) विफल रहा। यह सर्वर सेटअप की समस्या है — कृपया एडमिन से संपर्क करें। दोबारा कोशिश करने से यह ठीक नहीं होगा।';

  @override
  String get errorAiBadRequest =>
      'AI सेवा ने यह अनुरोध अस्वीकार कर दिया। कुछ भी सेव नहीं हुआ। अगर बार-बार ऐसा हो, तो सपोर्ट से संपर्क करें।';

  @override
  String get errorAiModelMissing =>
      'सर्वर पर सेट किया गया AI मॉडल उपलब्ध नहीं है। कृपया एडमिन से संपर्क करें।';

  @override
  String get errorAiProvider =>
      'AI सेवा में अस्थायी आंतरिक त्रुटि हुई। कुछ भी सेव नहीं हुआ — कृपया एक मिनट बाद फिर कोशिश करें।';

  @override
  String get errorAiGateway =>
      'AI सेवा तक समय पर पहुँचा नहीं जा सका (gateway त्रुटि)। यह अस्थायी है — कुछ भी सेव नहीं हुआ, कृपया फिर कोशिश करें।';

  @override
  String get errorAiInterrupted =>
      'AI लिखते-लिखते बीच में रुक गया। अधूरे नोट्स सेव नहीं हुए — कृपया फिर कोशिश करें।';

  @override
  String get errorAiDeclined =>
      'AI ने इस अनुरोध पर लिखने से मना कर दिया। इसी टॉपिक पर दोबारा कोशिश करने से मदद नहीं मिलेगी — कृपया कोई दूसरा टॉपिक चुनें।';

  @override
  String get errorAiInvalid =>
      'AI ने अमान्य जवाब दिया। अधूरी सामग्री न सेव हुई, न पूरी मानी गई — कृपया फिर कोशिश करें।';

  @override
  String get errorAiEmpty =>
      'AI ने खाली जवाब दिया। कुछ भी सेव नहीं हुआ — कृपया फिर कोशिश करें।';

  @override
  String get errorNotesSaveFailed =>
      'आपके नोट्स बन गए, लेकिन उन्हें सेव करने में समस्या आई। सेव करने के लिए Retry दबाएँ — AI से दोबारा बनवाने की ज़रूरत नहीं है।';

  @override
  String get errorNotesSaveFailedLost =>
      'आपके नोट्स बन गए, लेकिन सेव नहीं हो सके, इसलिए उन्हें रखा नहीं जा सका। कृपया फिर कोशिश करें।';

  @override
  String get errorStreamTimeout =>
      'इसमें उम्मीद से बहुत ज़्यादा समय लग रहा है, इसलिए ऐप ने इंतज़ार बंद कर दिया। अगर सर्वर पर नोट्स पूरे हो जाते हैं, तो वे आपकी लाइब्रेरी में मिलेंगे — जाँचने के लिए Retry दबाएँ।';

  @override
  String get errorBadStreamEvent =>
      'सर्वर ने ऐसा अपडेट भेजा जिसे ऐप पढ़ नहीं सका। स्क्रीन पर दिख रही सामग्री सेव नहीं हुई — कृपया फिर कोशिश करें।';

  @override
  String get errorStreamDropped =>
      'कनेक्शन टूट गया। सर्वर आपके नोट्स लिखता रहता है और उन्हें सेव करता है — जारी रखने के लिए Retry दबाएँ। कुछ भी दोबारा नहीं बनेगा।';

  @override
  String get errorFallbackTried => 'एक बैकअप AI मॉडल भी आज़माया गया।';

  @override
  String get genStageChecking => 'आपके सहेजे नोट्स देखे जा रहे हैं…';

  @override
  String get genStageStarting =>
      'शुरू हो रहा है… पहली पंक्तियाँ कुछ ही सेकंड में दिखेंगी।';

  @override
  String genStageWriting(int count) {
    return 'नोट्स लिखे जा रहे हैं · अब तक $count भाग';
  }

  @override
  String get genStageJoined =>
      'यह विषय पहले से लिखा जा रहा है; जैसे-जैसे बनता है, दिखाया जा रहा है।';

  @override
  String get genStageSaving => 'आपकी लाइब्रेरी में सहेजा जा रहा है…';

  @override
  String get genPartialKept =>
      'अब तक लिखे गए नोट्स दिखाए गए हैं। फिर से कोशिश करने पर काम वहीं से जारी रहेगा।';

  @override
  String get genLiveTitle => 'नोट्स लिखे जा रहे हैं';

  @override
  String get notesSelectionTitle => 'आपका चयन';

  @override
  String notesSelTopics(int n) {
    return 'विषय: $n';
  }

  @override
  String notesSelSubtopics(int n) {
    return 'उपविषय: $n';
  }

  @override
  String notesSelMicro(int n) {
    return 'सूक्ष्म-विषय: $n';
  }

  @override
  String get notesSelClear => 'चयन हटाएँ';

  @override
  String notesSelTooMany(int max) {
    return 'एक बार में अधिकतम $max चुनें: हर एक के अलग नोट्स बनते हैं।';
  }

  @override
  String notesGenerateForN(int n) {
    return '$n विषयों के नोट्स बनाएँ';
  }

  @override
  String notesBatchProgress(int done, int total) {
    return '$total में से $done बन रहे हैं…';
  }

  @override
  String notesBatchRetry(int n) {
    return 'विफल दोबारा बनाएँ ($n)';
  }

  @override
  String get notesBatchAllDone => 'चुने गए सभी विषयों के नोट्स सेव हो गए';

  @override
  String get notesBatchOpen => 'खोलें';

  @override
  String get noteStatusGenerated => 'बन गए';

  @override
  String get noteStatusGenerating => 'बन रहे हैं';

  @override
  String get noteStatusFailed => 'विफल';

  @override
  String get noteStatusNotGenerated => 'नहीं बने';

  @override
  String notesProgressCount(int done, int total) {
    return '$done / $total बने';
  }

  @override
  String get setDateLabel => 'तारीख';

  @override
  String get setScoreLabel => 'स्कोर';

  @override
  String scoreWithAttempts(String score, String max, int count) {
    String _temp0 = intl.Intl.pluralLogic(
      count,
      locale: localeName,
      other: '$count प्रयास',
      one: '1 प्रयास',
    );
    return '$score/$max ($_temp0)';
  }

  @override
  String get paletteMarked => 'समीक्षा हेतु चिह्नित';

  @override
  String get paletteNotVisited => 'नहीं देखा';

  @override
  String paletteSummary(int answered, int total, int marked) {
    return '$answered/$total उत्तर दिए · $marked चिह्नित';
  }

  @override
  String get markForReview => 'समीक्षा हेतु चिह्नित करें';

  @override
  String get unmarkReview => 'चिह्न हटाएँ';

  @override
  String get reportQuestion => 'प्रश्न की रिपोर्ट करें';

  @override
  String get reportSent =>
      'धन्यवाद — यह प्रश्न समीक्षा के लिए भेज दिया गया है।';

  @override
  String get reportWrongAnswer => 'उत्तर गलत लगता है';

  @override
  String get reportUnclear => 'प्रश्न स्पष्ट नहीं है';

  @override
  String get reportWrongLanguage => 'भाषा गलत है';

  @override
  String get reportWrongTopic => 'यह इस अध्याय का नहीं है';

  @override
  String get reportDuplicate => 'दोहराया गया प्रश्न';

  @override
  String get reportOther => 'कुछ और';

  @override
  String get subjectWisePerformance => 'विषयवार प्रदर्शन';

  @override
  String subjectStatLine(
    int correct,
    int incorrect,
    int skipped,
    int accuracy,
  ) {
    return '$correct सही · $incorrect गलत · $skipped छोड़े · $accuracy% सटीकता';
  }

  @override
  String get mockExam => 'परीक्षा';

  @override
  String get mockLanguage => 'भाषा';

  @override
  String get mockFullLength => 'पूर्ण मॉक टेस्ट';

  @override
  String get mockFullLengthSub => 'आधिकारिक पैटर्न के अनुसार पूरी परीक्षा';

  @override
  String get mockSubjectWise => 'विषयवार टेस्ट';

  @override
  String get mockSubjectWiseSub => 'एक विषय के सभी अध्याय';

  @override
  String get mockChapterWise => 'अध्यायवार टेस्ट';

  @override
  String get mockChapterWiseSub => 'एक अध्याय पर ध्यान दें';

  @override
  String get mockCustom => 'कस्टम टेस्ट';

  @override
  String get mockCustomSub => 'विषय, अध्याय, प्रश्न और समय चुनें';

  @override
  String mockAvailable(int count) {
    return '$count स्वीकृत प्रश्न उपलब्ध';
  }

  @override
  String mockPatternLine(int questions, int minutes, String marks) {
    return '$questions प्रश्न · $minutes मिनट · $marks अंक';
  }

  @override
  String mockSectionLine(int questions, int available) {
    return '$questions प्रश्न · $available उपलब्ध';
  }

  @override
  String mockMarking(String marks, String negative) {
    return 'प्रति प्रश्न +$marks / −$negative';
  }

  @override
  String get mockPatternUnverified =>
      'इस परीक्षा का आधिकारिक पैटर्न सत्यापन के अधीन है, इसलिए यह फुल-लेंथ टेस्ट अभी उपलब्ध नहीं है।';

  @override
  String get mockPatternUnmapped =>
      'इस परीक्षा पैटर्न का एक भाग (जैसे शाखा का पेपर) अभी पाठ्यक्रम में नहीं है, इसलिए पूर्ण टेस्ट बंद है।';

  @override
  String get mockNoPattern =>
      'इस परीक्षा के लिए अभी कोई आधिकारिक पैटर्न नहीं है। विषयवार, अध्यायवार या कस्टम टेस्ट दें।';

  @override
  String get mockPatternNotReady =>
      'कुछ भागों में अभी पर्याप्त स्वीकृत प्रश्न नहीं हैं। पूर्ण टेस्ट कभी कम प्रश्नों के साथ शुरू नहीं होता।';

  @override
  String get mockStartTest => 'टेस्ट शुरू करें';

  @override
  String get mockStarting => 'आपका टेस्ट तैयार हो रहा है…';

  @override
  String get mockResumeTitle => 'अधूरा मॉक टेस्ट';

  @override
  String get mockResumeBody =>
      'जहाँ छोड़ा था वहीं से जारी रखें। आपके उत्तर सहेजे गए थे।';

  @override
  String get mockResume => 'जारी रखें';

  @override
  String get mockRecent => 'हाल के मॉक टेस्ट';

  @override
  String get mockHistory => 'टेस्ट इतिहास';

  @override
  String get mockRetake => 'फिर से दें';

  @override
  String get mockNotAttempted => 'प्रयास नहीं किया';

  @override
  String mockScore(String score, String max) {
    return 'अंक $score/$max';
  }

  @override
  String get mockSelectSubject => 'विषय चुनें';

  @override
  String get mockSelectSubjects => 'विषय चुनें';

  @override
  String get mockSelectChapter => 'अध्याय चुनें';

  @override
  String get mockSelectChaptersOptional =>
      'अध्याय (वैकल्पिक — पूरे विषय के लिए खाली छोड़ें)';

  @override
  String get mockMixed => 'मिश्रित';

  @override
  String get mockQuestionCount => 'प्रश्नों की संख्या';

  @override
  String get mockDuration => 'अवधि';

  @override
  String mockMinutes(int minutes) {
    return '$minutes मिनट';
  }

  @override
  String mockSelectionAvailable(int count) {
    return '$count स्वीकृत प्रश्न मेल खाते हैं';
  }

  @override
  String get mockInsufficientTitle => 'पर्याप्त प्रश्न नहीं हैं';

  @override
  String mockInsufficientBody(int available, int requested) {
    return 'आपके चयन से केवल $available स्वीकृत प्रश्न मेल खाते हैं (आपने $requested माँगे)। जैसे-जैसे विद्यार्थी प्रश्न बनाते हैं और वे समीक्षा में पास होते हैं, साझा प्रश्न बैंक बढ़ता है।';
  }

  @override
  String mockStartWith(int count) {
    return '$count प्रश्नों के साथ शुरू करें';
  }

  @override
  String get mockTryOther => 'दूसरा टेस्ट चुनें';

  @override
  String get mockNoQuestionsYet =>
      'इस भाषा में इस परीक्षा के लिए अभी कोई स्वीकृत प्रश्न नहीं है। पहले अभ्यास प्रश्न बनाएँ — अच्छे प्रश्न समीक्षा के बाद साझा बैंक में जुड़ते हैं।';

  @override
  String get mockGeneratePractice => 'अभ्यास प्रश्न बनाएँ';

  @override
  String get mockFullConfirmTitle => 'पूर्ण टेस्ट शुरू करें?';

  @override
  String mockFullConfirmBody(int questions, int minutes) {
    return '$questions प्रश्न, $minutes मिनट। टाइमर अभी शुरू होगा और समय समाप्त होने पर टेस्ट अपने-आप जमा हो जाएगा।';
  }

  @override
  String mockPatternSource(String note) {
    return 'स्रोत: $note';
  }

  @override
  String get mockCancel => 'रद्द करें';

  @override
  String get navRevision => 'रिवीजन';

  @override
  String get mockMarkingUnverified =>
      'भाग-वार पैटर्न आधिकारिक है, पर अंकन योजना अभी अधिसूचना से सत्यापित नहीं हुई है, इसलिए पूर्ण टेस्ट बंद है। विषयवार, अध्यायवार और कस्टम टेस्ट उपलब्ध हैं।';

  @override
  String get revisionSearchHint => 'अध्याय और रिवीजन सामग्री खोजें';

  @override
  String get revisionNoSyllabus =>
      'इस परीक्षा का पाठ्यक्रम अभी उपलब्ध नहीं है।';

  @override
  String get revisionRecent => 'हाल ही में देखे गए';

  @override
  String get revisionBookmarked => 'बुकमार्क किए गए';

  @override
  String get revisionAll => 'सभी';

  @override
  String get revisionSubjects => 'विषय';

  @override
  String revisionProgress(int revised, int total) {
    return '$revised/$total अध्याय दोहराए गए';
  }

  @override
  String get revisionRevised => 'दोहराया गया';

  @override
  String get revisionReady => 'पढ़ने के लिए तैयार';

  @override
  String get revisionNotReadyShort => 'पहली बार खोलने पर तैयार होगा';

  @override
  String get revisionNoResults => 'कुछ नहीं मिला। कोई दूसरा शब्द आज़माएँ।';

  @override
  String get revisionLibraryEmpty =>
      'अभी कोई रिवीजन अध्याय नहीं है। क्विक रिवीजन में कोई भी अध्याय खोलें, वह यहाँ दिखेगा।';

  @override
  String get revisionBookmark => 'अध्याय बुकमार्क करें';

  @override
  String get revisionRemoveBookmark => 'बुकमार्क हटाएँ';

  @override
  String get revisionNotReadyTitle => 'इस अध्याय का रिवीजन अभी तैयार नहीं है';

  @override
  String get revisionNotReadyBody =>
      'इसे अभी तैयार करें: यह इस अध्याय और विषय के लिए लिखा जाता है, स्वतः जाँचा जाता है और फिर सभी विद्यार्थियों के साथ साझा होता है — अगली बार यह तुरंत खुलेगा।';

  @override
  String get revisionNotPublished =>
      'रिवीजन पूरी तरह तैयार नहीं हो सका, इसलिए कुछ भी प्रकाशित नहीं किया गया। कृपया फिर से प्रयास करें।';

  @override
  String get revisionPrepare => 'रिवीजन तैयार करें';

  @override
  String get revisionPreparing => 'आपका रिवीजन तैयार हो रहा है…';

  @override
  String get revisionPreparingHint =>
      'सूत्र, उदाहरण और मुख्य बिंदु लिखे और जाँचे जा रहे हैं। इसमें एक मिनट लग सकता है।';

  @override
  String get revisionReviewed => 'समीक्षित';

  @override
  String get revisionAutoChecked => 'स्वतः जाँचा गया';

  @override
  String get revisionMarkRevised => 'अध्याय को दोहराया गया चिह्नित करें';

  @override
  String get revisionRevisedDone => 'दोहराया गया — वापस लेने के लिए टैप करें';

  @override
  String revisionLibraryTitle(String category) {
    return '$category क्विक रिवीजन';
  }

  @override
  String revisionCount(int count) {
    String _temp0 = intl.Intl.pluralLogic(
      count,
      locale: localeName,
      other: '$count अध्याय',
      one: '1 अध्याय',
      zero: 'कोई अध्याय नहीं',
    );
    return '$_temp0';
  }

  @override
  String get revOverview => 'अध्याय परिचय';

  @override
  String get revDefinitions => 'महत्वपूर्ण परिभाषाएँ';

  @override
  String get revConcepts => 'मुख्य अवधारणाएँ और नियम';

  @override
  String get revRules => 'व्याकरण के नियम';

  @override
  String get revFormulas => 'महत्वपूर्ण सूत्र';

  @override
  String get revReactions => 'महत्वपूर्ण अभिक्रियाएँ';

  @override
  String get revSolvedExamples => 'हल किए गए उदाहरण';

  @override
  String get revDifferences => 'महत्वपूर्ण अंतर';

  @override
  String get revDiagram => 'नामांकित चित्र';

  @override
  String get revImportantFacts => 'महत्वपूर्ण तथ्य';

  @override
  String get revVocabulary => 'शब्दावली';

  @override
  String get revTricks => 'ट्रिक्स और शॉर्टकट';

  @override
  String get revConfusions => 'अक्सर भ्रमित होने वाले';

  @override
  String get revMistakes => 'सामान्य गलतियाँ';

  @override
  String get revExamPoints => 'परीक्षा उपयोगी बिंदु';

  @override
  String get revLastMinute => 'अंतिम समय रिवीजन';

  @override
  String get revQuiz => 'त्वरित रिवीजन क्विज़';

  @override
  String revQuizScore(int correct, int answered) {
    return '$answered में से $correct सही';
  }

  @override
  String get revisionOutdated =>
      'यह रिवीज़न पुराने प्रारूप में तैयार किया गया था। आप इसे पढ़ते रह सकते हैं या अपडेटेड संस्करण पा सकते हैं।';

  @override
  String get revisionUpdateFormat => 'अपडेटेड संस्करण पाएँ';

  @override
  String get revisionUpdating => 'अपडेटेड संस्करण तैयार हो रहा है…';

  @override
  String revAsOf(String date) {
    return 'समय-संवेदी तथ्य $date की स्थिति के अनुसार';
  }

  @override
  String get revCorrectExample => 'सही';

  @override
  String get revIncorrectExample => 'गलत';

  @override
  String get revMeaning => 'अर्थ';

  @override
  String get revSymbols => 'प्रतीक';

  @override
  String get revConditions => 'शर्तें';

  @override
  String get revExample => 'उदाहरण';

  @override
  String get revAnswer => 'उत्तर';

  @override
  String get revShortcut => 'शॉर्टकट';

  @override
  String get learnSubtitle =>
      'तुरंत फ़ीडबैक के साथ सीखें। जो प्रश्न आपने नहीं देखे, वे पहले आते हैं।';

  @override
  String get learnStage => 'परीक्षा चरण';

  @override
  String get learnAllStages => 'सभी स्तर';

  @override
  String get learnMode => 'अभ्यास मोड';

  @override
  String get learnModeChapter => 'अध्याय-वार';

  @override
  String get learnModeSubject => 'विषय-वार';

  @override
  String get learnModeMixed => 'मिश्रित';

  @override
  String get learnModeWeak => 'कमज़ोर टॉपिक';

  @override
  String get learnModeWrong => 'गलत प्रश्न';

  @override
  String get learnModeBookmarked => 'बुकमार्क किए गए';

  @override
  String get learnSubject => 'विषय';

  @override
  String get learnChapter => 'अध्याय';

  @override
  String get learnAllSubjects => 'सभी विषय';

  @override
  String get learnDifficulty => 'कठिनाई';

  @override
  String get learnEasy => 'आसान';

  @override
  String get learnIntermediate => 'मध्यम';

  @override
  String get learnAdvanced => 'उन्नत';

  @override
  String get learnMixed => 'मिश्रित';

  @override
  String get learnCount => 'प्रश्नों की संख्या';

  @override
  String learnAvailable(int count) {
    return '$count स्वीकृत प्रश्न';
  }

  @override
  String get learnStart => 'अभ्यास शुरू करें';

  @override
  String get learnExhaustedTitle => 'कोई नया प्रश्न नहीं बचा';

  @override
  String get learnExhaustedBody =>
      'इस चयन के सभी संग्रहित प्रश्न आप हल कर चुके हैं। आप पहले हल किए प्रश्न दोहरा सकते हैं, या कोई दूसरा टॉपिक चुनें।';

  @override
  String get learnRevise => 'पहले के प्रश्न दोहराएँ';

  @override
  String get learnOtherTopic => 'दूसरा टॉपिक चुनें';

  @override
  String learnNoWeak(int count) {
    return 'अभी कोई कमज़ोर टॉपिक नहीं है। कोई टॉपिक कम से कम $count प्रयासों में कम सटीकता के बाद ही कमज़ोर माना जाता है।';
  }

  @override
  String get learnEmptyWrong => 'दोहराने के लिए अभी कोई गलत उत्तर नहीं है।';

  @override
  String get learnEmptyBookmarked => 'अभी कोई बुकमार्क किया प्रश्न नहीं है।';

  @override
  String get learnBankEmpty =>
      'इस चयन के लिए अभी कोई स्वीकृत प्रश्न नहीं है। कोई दूसरा अध्याय, स्तर या भाषा चुनें।';

  @override
  String learnShortBy(int count) {
    return 'केवल $count नए प्रश्न उपलब्ध थे, इसलिए यह सेट छोटा है।';
  }

  @override
  String learnQuestionOf(int current, int total) {
    return 'प्रश्न $current / $total';
  }

  @override
  String get learnCheck => 'उत्तर जाँचें';

  @override
  String get learnCorrect => 'सही!';

  @override
  String get learnIncorrect => 'गलत';

  @override
  String learnCorrectAnswer(String option) {
    return 'सही उत्तर: $option';
  }

  @override
  String get learnExplanation => 'व्याख्या';

  @override
  String get learnSteps => 'चरण';

  @override
  String get learnFormula => 'सूत्र';

  @override
  String get learnConcept => 'अवधारणा';

  @override
  String get learnTip => 'टिप';

  @override
  String get learnWhyWrong => 'बाकी विकल्प गलत क्यों हैं';

  @override
  String get learnNext => 'अगला प्रश्न';

  @override
  String get learnPrevious => 'पिछला';

  @override
  String get learnFinish => 'समाप्त करें';

  @override
  String get learnBookmark => 'बुकमार्क करें';

  @override
  String get learnRemoveBookmark => 'बुकमार्क हटाएँ';

  @override
  String get learnExitTitle => 'अभ्यास छोड़ें?';

  @override
  String get learnExitBody =>
      'अब तक के आपके उत्तर आपके अभ्यास इतिहास में सहेजे गए हैं।';

  @override
  String get learnLeave => 'छोड़ें';

  @override
  String get learnStay => 'रुकें';

  @override
  String get learnSummaryTitle => 'अभ्यास सारांश';

  @override
  String get learnAttempted => 'हल किए';

  @override
  String get learnCorrectLabel => 'सही';

  @override
  String get learnIncorrectLabel => 'गलत';

  @override
  String get learnAccuracy => 'सटीकता';

  @override
  String get learnDone => 'पूर्ण';

  @override
  String get learnPerformance => 'आपका अभ्यास प्रदर्शन';

  @override
  String get learnNoAttempts =>
      'अपनी सटीकता यहाँ देखने के लिए कुछ प्रश्न हल करें।';

  @override
  String get learnWeakTopics => 'कमज़ोर टॉपिक';

  @override
  String learnBookmarkedCount(int count) {
    return '$count बुकमार्क';
  }

  @override
  String learnFrequentlyWrong(int count) {
    return '$count एक से अधिक बार गलत';
  }

  @override
  String get learnSelectChapter => 'एक अध्याय चुनें';

  @override
  String get learnSelectSubject => 'एक विषय चुनें';

  @override
  String get notesStyleLabel => 'नोट्स की शैली';

  @override
  String get notesStyleStandard => 'मानक (साझा)';

  @override
  String get notesStyleShort => 'संक्षिप्त नोट्स';

  @override
  String get notesStyleDetailed => 'विस्तृत नोट्स';

  @override
  String get notesStyleExamFocused => 'परीक्षा-केंद्रित';

  @override
  String get notesStyleImportantQuestions => 'महत्वपूर्ण प्रश्न';

  @override
  String get notesStyleQuickRevision => 'त्वरित पुनरावृत्ति';

  @override
  String get notesStylePersonalHint =>
      'व्यक्तिगत शैली आपकी अपनी प्रति बनाती है और आपका नोट्स कोटा उपयोग करती है। मानक नोट्स साझा होते हैं, इसलिए पहले से मौजूद होने पर मुफ़्त हैं।';

  @override
  String get noInternet => 'इंटरनेट कनेक्शन नहीं है';

  @override
  String get backOnline => 'फिर से ऑनलाइन';

  @override
  String get currentAffairs => 'समसामयिकी';

  @override
  String get currentAffairsSub => 'पिछले 6 महीने, सत्यापित';

  @override
  String get caArchive => 'संग्रह';

  @override
  String get caLanguage => 'भाषा';

  @override
  String get caSearchHint => 'समसामयिकी खोजें';

  @override
  String get caClearSearch => 'खोज साफ़ करें';

  @override
  String get caLastSixMonths => 'पिछले 6 महीने';

  @override
  String get caWholeMonth => 'पूरा महीना';

  @override
  String caWeek(int n) {
    return 'सप्ताह $n';
  }

  @override
  String get caAllCategories => 'सभी श्रेणियाँ';

  @override
  String get caLoadError => 'समसामयिकी लोड नहीं हो सकी';

  @override
  String get caEmptyTitle => 'यहाँ अभी कोई समसामयिकी नहीं है';

  @override
  String get caEmptyBody =>
      'केवल आधिकारिक स्रोत वाली सत्यापित सामग्री दिखाई जाती है। कोई अन्य महीना या श्रेणी चुनें।';

  @override
  String get caArchiveEmpty => 'अभी कोई संग्रहित महीना नहीं';

  @override
  String get caTranslationMissing =>
      'हिंदी संस्करण अभी उपलब्ध नहीं — अंग्रेज़ी में दिखाया गया।';

  @override
  String get caSource => 'स्रोत';

  @override
  String get caCopyLink => 'लिंक कॉपी करें';

  @override
  String get caLinkCopied => 'लिंक कॉपी हो गया';

  @override
  String get limitDailyMocksTitle => 'आज के मॉक टेस्ट पूरे हुए';

  @override
  String limitDailyMocksBody(int max) {
    return 'आपकी योजना में प्रतिदिन $max मॉक टेस्ट शामिल हैं। असीमित मॉक टेस्ट के लिए Pro लें, या कल फिर आएँ।';
  }

  @override
  String get auditTitle => 'पाठ्यक्रम ऑडिट';

  @override
  String get auditEntrySub => 'एडमिन: कवरेज, कमियाँ, शीर्षक, स्थिति और स्रोत';

  @override
  String get auditAll => 'सभी';

  @override
  String get auditIssuesOnly => 'समस्याओं वाले';

  @override
  String get auditNothing => 'दिखाने के लिए कुछ नहीं';

  @override
  String auditCounts(int chapters, int topics, int leaves) {
    return '$chapters अध्याय · $topics विषय · $leaves अंतिम इकाइयाँ';
  }

  @override
  String auditChapterCounts(int topics, int leaves) {
    return '$topics विषय · $leaves इकाइयाँ';
  }

  @override
  String get statusOfficial => 'आधिकारिक';

  @override
  String get statusSupplementary => 'पूरक';

  @override
  String get statusUnverified => 'असत्यापित';

  @override
  String get statusDraft => 'मसौदा';

  @override
  String get auditProblems => 'संरचनात्मक समस्याएँ';

  @override
  String get auditChapters => 'जोड़े गए अध्याय';

  @override
  String get auditMissingChapters =>
      'इस परीक्षा में न जोड़े गए लाइब्रेरी अध्याय';

  @override
  String get auditChaptersWithoutTopics => 'बिना विषयों वाले अध्याय';

  @override
  String get auditTopicsWithoutSubtopics => 'बिना उप-विषयों वाले विषय';

  @override
  String get auditTitleProblems => 'अंग्रेज़ी / हिंदी शीर्षक समस्याएँ';

  @override
  String get auditDuplicates => 'एक अध्याय में दोहराए गए शीर्षक (जाँचें)';

  @override
  String get auditRepeatsParent => 'उप-नोड में मूल नोड का शीर्षक दोहराया गया';

  @override
  String get auditRetired => 'सेवानिवृत्त नोड (अब भी खुलते हैं)';

  @override
  String get auditSuperseded => 'प्रतिस्थापित अध्याय';

  @override
  String get auditNone => 'कोई नहीं';

  @override
  String get auditSources => 'स्रोत';

  @override
  String get auditUnknownSource => 'अज्ञात स्रोत आईडी';

  @override
  String get auditOfficialSource => 'आधिकारिक अधिसूचना';

  @override
  String get auditSecondarySource =>
      'द्वितीयक संदर्भ (आधिकारिक पाठ्यक्रम का प्रमाण नहीं)';

  @override
  String get caExam => 'परीक्षा';

  @override
  String get caRefresh => 'रीफ़्रेश करें';

  @override
  String get caCustomRange => 'तिथि सीमा चुनें';

  @override
  String get caRangeTooLong => 'तिथि सीमा अधिकतम 366 दिनों की हो सकती है।';

  @override
  String get caAllTopics => 'सभी विषय';

  @override
  String get caSelection => 'आपका चयन';

  @override
  String get caClearSelection => 'साफ़ करें';

  @override
  String caRecordCount(int count) {
    return '$count सत्यापित रिकॉर्ड';
  }

  @override
  String get caPeriodHint =>
      'पढ़ने के लिए एक महीना, सप्ताह, कई महीने या तिथि सीमा चुनें।';

  @override
  String get caActionNotes => 'स्टडी नोट्स';

  @override
  String get caActionRevision => 'क्विक रिवीज़न';

  @override
  String get caActionPractice => 'अभ्यास प्रश्न';

  @override
  String get caActionMock => 'मॉक टेस्ट';

  @override
  String get caPreparing =>
      'सत्यापित रिकॉर्ड से तैयार किया जा रहा है… इसमें एक मिनट लग सकता है।';

  @override
  String get caReusedNotes => 'पहले से उपलब्ध — सहेजे गए नोट्स खुल रहे हैं';

  @override
  String get caReusedRevision =>
      'पहले से उपलब्ध — सहेजा गया रिवीज़न खुल रहा है';

  @override
  String get caReusedQuestions =>
      'इस चयन के लिए पहले से तैयार प्रश्न उपयोग किए जा रहे हैं';

  @override
  String get caErrNoRecords =>
      'इस चयन से कोई सत्यापित समसामयिकी मेल नहीं खाती।';

  @override
  String get caErrInsufficient =>
      'इसके लिए पर्याप्त सत्यापित समसामयिकी नहीं है। लंबी अवधि या दूसरी श्रेणी चुनें।';

  @override
  String get caErrTooLarge =>
      'इस चयन में बहुत अधिक रिकॉर्ड हैं। इसे एक सप्ताह, श्रेणी या विषय तक सीमित करें।';

  @override
  String get caErrNoNewQuestions =>
      'आप इस चयन के सभी प्रश्नों का अभ्यास कर चुके हैं। दूसरी अवधि या श्रेणी चुनें।';

  @override
  String get caErrGenerating =>
      'यह अभी किसी अन्य छात्र के लिए तैयार हो रहा है। कृपया एक मिनट बाद फिर प्रयास करें।';

  @override
  String get mockPatternUnderVerification => 'पैटर्न सत्यापन के अधीन';

  @override
  String get mockFullOnlyNote =>
      'मॉक टेस्ट में केवल फुल-लेंथ परीक्षाएँ हैं। विषय, अध्याय या टॉपिक के अनुसार टेस्ट के लिए प्रैक्टिस का उपयोग करें।';

  @override
  String get mockSelectExam => 'अपनी परीक्षा चुनें';

  @override
  String get mockSelectStage => 'परीक्षा चरण चुनें';

  @override
  String mockVerifiedSource(String title, String date) {
    return '$title से सत्यापित · जाँच $date';
  }

  @override
  String get mockSectionalTiming => 'हर सेक्शन का अलग टाइमर';

  @override
  String get mockOverallTiming => 'पूरे टेस्ट के लिए एक टाइमर';

  @override
  String get mockNegativeNone => 'कोई नकारात्मक अंकन नहीं';

  @override
  String get mockTestsAvailable => 'नए टेस्ट के लिए प्रश्न तैयार';

  @override
  String get mockTestsNotReady => 'अभी पर्याप्त स्वीकृत प्रश्न नहीं हैं';

  @override
  String get mockLatestPerformance => 'नवीनतम प्रदर्शन';

  @override
  String get mockInstructionsTitle => 'परीक्षा निर्देश';

  @override
  String get mockInstrQuestions => 'कुल प्रश्न';

  @override
  String get mockInstrMarks => 'कुल अंक';

  @override
  String get mockInstrDuration => 'अवधि';

  @override
  String get mockInstrLanguage => 'भाषा';

  @override
  String get mockInstrDistribution => 'विषयवार वितरण';

  @override
  String get mockInstrMarking => 'अंकन योजना';

  @override
  String get mockInstrImportant => 'महत्वपूर्ण निर्देश';

  @override
  String mockInstrMinutes(int minutes) {
    return '$minutes मिनट';
  }

  @override
  String mockInstrSectionRow(int questions, String marks) {
    return '$questions प्रश्न · $marks अंक';
  }

  @override
  String mockInstrCorrect(String marks) {
    return 'सही उत्तर: +$marks';
  }

  @override
  String mockInstrWrong(String negative) {
    return 'गलत उत्तर: −$negative';
  }

  @override
  String get mockInstrBlank => 'उत्तर नहीं दिया: 0';

  @override
  String get mockInstr1 =>
      'टाइमर तभी शुरू होगा जब आप शुरू करने की पुष्टि करेंगे। समय सर्वर पर रखा जाता है और ऐप छोड़ने पर भी चलता रहता है।';

  @override
  String get mockInstr2 =>
      'समय समाप्त होने पर आपके सहेजे गए उत्तरों के साथ टेस्ट अपने आप सबमिट हो जाएगा।';

  @override
  String get mockInstrSectional =>
      'हर सेक्शन का अपना समय है। समय पूरा होने पर सेक्शन बंद हो जाता है और अगला खुल जाता है। बंद सेक्शन में वापस नहीं जा सकते।';

  @override
  String get mockInstrOverall =>
      'आप सभी प्रश्नों और सेक्शनों के बीच स्वतंत्र रूप से जा सकते हैं।';

  @override
  String get mockInstr4 =>
      'उत्तर अपने आप सहेजे जाते हैं। जिन प्रश्नों को फिर से देखना है उनके लिए \"समीक्षा हेतु चिह्नित करें\" का उपयोग करें।';

  @override
  String get mockInstr5 =>
      'सही उत्तर और व्याख्या केवल सबमिट करने के बाद दिखाए जाते हैं।';

  @override
  String get mockAcknowledge => 'मैंने परीक्षा निर्देश पढ़ और समझ लिए हैं।';

  @override
  String get mockStartMockTest => 'मॉक टेस्ट शुरू करें';

  @override
  String get mockStartConfirmBody =>
      'क्या आप वाकई यह फुल-लेंथ मॉक टेस्ट शुरू करना चाहते हैं?';

  @override
  String get mockYesStart => 'हाँ, टेस्ट शुरू करें';

  @override
  String mockQuestionOf(int n, int total) {
    return 'प्रश्न $n / $total';
  }

  @override
  String mockTimeRemaining(String time) {
    return 'शेष समय: $time';
  }

  @override
  String mockSectionTime(String section, String time) {
    return '$section · $time शेष';
  }

  @override
  String get mockPrevious => 'पिछला';

  @override
  String get mockNext => 'अगला';

  @override
  String get mockSaveNext => 'सहेजें और अगला';

  @override
  String get mockMarkReview => 'समीक्षा हेतु चिह्नित करें';

  @override
  String get mockUnmarkReview => 'चिह्न हटाएँ';

  @override
  String get mockClearResponse => 'उत्तर हटाएँ';

  @override
  String get mockSubmitTest => 'टेस्ट सबमिट करें';

  @override
  String mockQuestionMarks(String marks, String negative) {
    return '+$marks / −$negative';
  }

  @override
  String get cbtAnsweredMarked => 'उत्तर दिया और समीक्षा हेतु चिह्नित';

  @override
  String get mockSaveOffline =>
      'अभी सहेजा नहीं गया — कनेक्शन नहीं है। आपके उत्तर यहाँ सुरक्षित हैं और कनेक्शन आने पर सहेजे जाएँगे।';

  @override
  String get mockSubmitConfirmTitle => 'टेस्ट सबमिट करें?';

  @override
  String get mockSubmitConfirmBody =>
      'क्या आप वाकई अपना फुल-लेंथ मॉक टेस्ट सबमिट करना चाहते हैं? सबमिट करने के बाद आप अपने उत्तर नहीं बदल सकेंगे।';

  @override
  String get mockContinueTest => 'टेस्ट जारी रखें';

  @override
  String get mockFinalSubmit => 'अंतिम सबमिट';

  @override
  String get mockSumTotal => 'कुल प्रश्न';

  @override
  String get mockSumAnswered => 'उत्तर दिए';

  @override
  String get mockSumNotAnswered => 'उत्तर नहीं दिए';

  @override
  String get mockSumMarked => 'समीक्षा हेतु चिह्नित';

  @override
  String get mockSumNotVisited => 'नहीं देखे';

  @override
  String get mockTimeUpSubmitting => 'समय समाप्त। आपका टेस्ट सबमिट हो रहा है…';

  @override
  String get mockSubmitFailedRetry =>
      'आपका टेस्ट अभी सबमिट नहीं हो सका। आपके सहेजे गए उत्तर सर्वर पर सुरक्षित हैं। कनेक्शन जाँचें और फिर प्रयास करें।';

  @override
  String get mockClosedBody => 'यह टेस्ट पहले ही सबमिट हो चुका है।';

  @override
  String get mockLeaveTitle => 'टेस्ट छोड़ें?';

  @override
  String get mockLeaveBody =>
      'आपके उत्तर सहेजे गए हैं और टाइमर चलता रहेगा। आप मॉक टेस्ट से फिर शुरू कर सकते हैं।';

  @override
  String get mockLeave => 'छोड़ें';

  @override
  String get mockResultTitle => 'स्कोरकार्ड';

  @override
  String get mockFinalScore => 'अंतिम स्कोर';

  @override
  String get mockMaxMarks => 'अधिकतम अंक';

  @override
  String get mockMarksObtained => 'सही उत्तरों के अंक';

  @override
  String get mockNegativeMarks => 'नकारात्मक अंक';

  @override
  String get mockAttempted => 'प्रयास किए';

  @override
  String get mockCorrect => 'सही';

  @override
  String get mockIncorrect => 'गलत';

  @override
  String get mockUnattempted => 'छोड़े गए';

  @override
  String get mockAccuracy => 'सटीकता';

  @override
  String get mockTimeTaken => 'लिया गया समय';

  @override
  String get mockCompletion => 'स्थिति';

  @override
  String get mockCompletedManual => 'सबमिट किया गया';

  @override
  String get mockCompletedAuto => 'स्वतः सबमिट (समय समाप्त)';

  @override
  String get mockSectionAnalysis => 'सेक्शनवार विश्लेषण';

  @override
  String mockSectionStats(
    int attempted,
    int total,
    int correct,
    int incorrect,
    int unattempted,
  ) {
    return '$attempted/$total प्रयास · $correct सही · $incorrect गलत · $unattempted छोड़े';
  }

  @override
  String mockSectionMarks(String score, String max, String accuracy) {
    return '$score / $max अंक · $accuracy% सटीकता';
  }

  @override
  String get mockPerformanceAnalysis => 'प्रदर्शन विश्लेषण';

  @override
  String get mockAiSummary => 'इस प्रयास का AI सारांश';

  @override
  String get mockRuleBased => 'केवल इस टेस्ट में आपके उत्तरों पर आधारित।';

  @override
  String get mockAnalysisUnavailable =>
      'विश्लेषण लोड नहीं हो सका। आपके स्कोर पर कोई असर नहीं है।';

  @override
  String get mockStrong => 'मज़बूत क्षेत्र';

  @override
  String get mockWeak => 'सुधार की ज़रूरत';

  @override
  String mockInsLowAccuracy(String value) {
    return 'सटीकता $value% है। कम अनुमान लगाकर नकारात्मक अंक बचाए जा सकते हैं।';
  }

  @override
  String mockInsHighAccuracy(String value) {
    return 'सटीकता $value% है — आपके प्रयास किए गए उत्तर भरोसेमंद हैं।';
  }

  @override
  String mockInsLowAttempt(String value) {
    return 'आपने $value% प्रश्नों का प्रयास किया।';
  }

  @override
  String mockInsNegative(String value) {
    return 'नकारात्मक अंकन से आपके $value अंक कटे।';
  }

  @override
  String get mockInsTimeRanOut => 'सबमिट करने से पहले समय समाप्त हो गया।';

  @override
  String mockInsFinishedEarly(String value) {
    return 'आपने केवल $value% समय का उपयोग किया और प्रश्न छोड़ दिए।';
  }

  @override
  String get mockInsNoAttempts => 'किसी प्रश्न का प्रयास नहीं किया गया।';

  @override
  String get mockRevisionTitle => 'आपके लिए क्विक रिवीजन';

  @override
  String mockRevisionReason(int incorrect, int attempted, String accuracy) {
    return '$attempted प्रयास में $incorrect गलत ($accuracy% सटीकता)';
  }

  @override
  String get mockOpenRevision => 'क्विक रिवीजन';

  @override
  String get mockOpenNotes => 'स्टडी नोट्स';

  @override
  String get mockPractiseTopic => 'प्रैक्टिस';

  @override
  String get mockNoWeakTopics => 'इस प्रयास में कोई कमज़ोर टॉपिक नहीं।';

  @override
  String get mockViewReview => 'उत्तर समीक्षा';

  @override
  String get mockBackToMocks => 'मॉक टेस्ट पर वापस';

  @override
  String get mockViewResult => 'परिणाम देखें';

  @override
  String get mockNoAttemptYet => 'अभी कोई प्रयास सबमिट नहीं हुआ।';

  @override
  String get errorAccountSuspended =>
      'यह खाता निलंबित है। कृपया सहायता से संपर्क करें।';

  @override
  String get previous => 'पिछला';

  @override
  String get adminDashboardTitle => 'एडमिन डैशबोर्ड';

  @override
  String get adminEntrySub =>
      'उपयोगकर्ता, भूमिकाएँ, परीक्षा पैटर्न और लाइव आँकड़े';

  @override
  String get adminDeniedTitle => 'केवल एडमिन';

  @override
  String get adminDeniedBody => 'आपके खाते को इस पेज की अनुमति नहीं है।';

  @override
  String get adminFullAccess => 'पूर्ण अनुमति';

  @override
  String get adminOverview => 'अवलोकन';

  @override
  String get adminManage => 'प्रबंधन';

  @override
  String get adminRoleSuper => 'सुपर एडमिन';

  @override
  String get adminRoleAdmin => 'एडमिन';

  @override
  String get adminRoleUser => 'छात्र';

  @override
  String get adminStatusActive => 'सक्रिय';

  @override
  String get adminStatusSuspended => 'निलंबित';

  @override
  String get adminUsersTitle => 'उपयोगकर्ता और भूमिकाएँ';

  @override
  String get adminUsersSub => 'खाते खोजें, एडमिन बनाएँ, निलंबित करें';

  @override
  String get adminPatternsTitle => 'परीक्षा पैटर्न';

  @override
  String get adminPatternsSub => 'हर परीक्षा चरण की सत्यापन स्थिति';

  @override
  String get adminPatternsHelp =>
      'केवल सत्यापित पैटर्न और सत्यापित अंकन वाले चरणों पर ही फुल-लेंथ मॉक टेस्ट चलते हैं। पैटर्न बैकएंड रिसर्च फ़ाइल में अपडेट होते हैं।';

  @override
  String get adminActivityTitle => 'एडमिन गतिविधि';

  @override
  String get adminActivitySub => 'भूमिका और खाता स्थिति में बदलाव';

  @override
  String get adminStudentPreview => 'छात्र ऐप खोलें';

  @override
  String get adminStudentPreviewSub =>
      'इसी खाते से छात्र के रूप में ऐप उपयोग करें';

  @override
  String get adminStatUsers => 'पंजीकृत उपयोगकर्ता';

  @override
  String get adminStatActive => 'सक्रिय (30 दिन)';

  @override
  String get adminStatAdmins => 'एडमिन';

  @override
  String get adminStatSuspended => 'निलंबित';

  @override
  String get adminStatExams => 'परीक्षाएँ';

  @override
  String get adminStatPatterns => 'तैयार / कुल पैटर्न';

  @override
  String get adminStatBankApproved => 'स्वीकृत प्रश्न';

  @override
  String get adminStatBankPending => 'समीक्षा हेतु प्रश्न';

  @override
  String get adminStatMockAttempts => 'पूर्ण मॉक पूरे / शुरू';

  @override
  String get adminStatAiCalls => 'AI कॉल (24 घंटे)';

  @override
  String get adminPermQuestions => 'प्रश्न बैंक';

  @override
  String get adminPermPapers => 'मॉक पेपर';

  @override
  String get adminPermPatterns => 'परीक्षा पैटर्न';

  @override
  String get adminPermContent => 'नोट्स और रिवीजन';

  @override
  String get adminPermAnalytics => 'विश्लेषण';

  @override
  String get adminPermUsers => 'उपयोगकर्ता देखें';

  @override
  String get adminPermissionsTitle => 'एडमिन अनुमतियाँ';

  @override
  String get adminUserSearchHint => 'नाम, ईमेल या मोबाइल';

  @override
  String get adminFilterAll => 'सभी';

  @override
  String get adminNoUsers => 'कोई उपयोगकर्ता नहीं मिला';

  @override
  String adminUsersCount(int count) {
    return '$count उपयोगकर्ता';
  }

  @override
  String get adminManageUser => 'उपयोगकर्ता प्रबंधित करें';

  @override
  String get adminMakeAdmin => 'एडमिन बनाएँ…';

  @override
  String get adminEditPermissions => 'अनुमतियाँ बदलें…';

  @override
  String get adminMakeSuper => 'सुपर एडमिन बनाएँ';

  @override
  String get adminRevoke => 'एडमिन अनुमति हटाएँ';

  @override
  String get adminSuspend => 'खाता निलंबित करें';

  @override
  String get adminReactivate => 'खाता फिर सक्रिय करें';

  @override
  String get adminConfirm => 'पुष्टि करें';

  @override
  String get adminSaved => 'सहेजा गया';

  @override
  String get adminErrLastSuper =>
      'अंतिम सक्रिय सुपर एडमिन को हटाया या निलंबित नहीं किया जा सकता।';

  @override
  String get adminErrSelf => 'आप अपनी भूमिका या स्थिति नहीं बदल सकते।';

  @override
  String get adminErrNoPermission => 'इस कार्य की अनुमति आपके पास नहीं है।';

  @override
  String get adminReasonNotVerified => 'पैटर्न सत्यापन में है';

  @override
  String get adminReasonMarking => 'अंकन योजना सत्यापित नहीं';

  @override
  String get adminReasonNoSections => 'अनुभाग या अवधि नहीं';

  @override
  String get adminReasonUnmapped => 'एक अनुभाग पाठ्यक्रम से नहीं जुड़ा';

  @override
  String get adminReasonNoPattern => 'अभी कोई पैटर्न शोधित नहीं';

  @override
  String get adminPatternReady => 'फुल-लेंथ मॉक के लिए तैयार';

  @override
  String get adminPatternPending => 'छात्रों के लिए उपलब्ध नहीं';

  @override
  String adminPatternFigures(int questions, String marks, int minutes) {
    return '$questions प्रश्न · $marks अंक · $minutes मिनट';
  }

  @override
  String adminVerifiedOn(String date) {
    return '$date को सत्यापित';
  }

  @override
  String get adminNoActivity => 'अभी कोई एडमिन गतिविधि नहीं';

  @override
  String adminBy(String name) {
    return '$name द्वारा';
  }

  @override
  String get mockInProgress => 'जारी';

  @override
  String get mockExpired => 'समय समाप्त — जमा नहीं';

  @override
  String get mockCompleted => 'पूर्ण';

  @override
  String get mockFinish => 'समाप्त करें और जमा करें';

  @override
  String get mockPapersTitle => 'उपलब्ध मॉक टेस्ट';

  @override
  String get mockNoPapers =>
      'इस परीक्षा के लिए अभी कोई स्वीकृत फुल-लेंथ मॉक टेस्ट उपलब्ध नहीं है। नए पेपर तैयार किए जा रहे हैं।';

  @override
  String mockSectionQuestions(int count) {
    return '$count प्रश्न';
  }

  @override
  String get paperBankTitle => 'मॉक पेपर बैंक';

  @override
  String get paperBankSub =>
      'फुल-लेंथ पेपर बनाएँ, जाँचें, स्वीकृत और प्रकाशित करें';

  @override
  String get paperJobsTitle => 'जनरेशन जॉब';

  @override
  String get paperJobsSub => 'कतार, चल रहे और विफल जनरेशन, पुनः प्रयास सहित';

  @override
  String get paperAutomationTitle => 'पेपर ऑटोमेशन';

  @override
  String get paperAutomationSub => 'इन्वेंटरी, पुनःपूर्ति, AI बजट, ऑटो-प्रकाशन';

  @override
  String get paperAutomationHelp =>
      'हर बना पेपर एडमिन की स्वीकृति का इंतज़ार करता है। ऑटो-प्रकाशन तब तक बंद रहता है जब तक सुपर एडमिन किसी परीक्षा चरण के लिए इसे चालू न करें; तब भी केवल बिना त्रुटि, बिना चेतावनी और बिना AI-लिखित प्रश्नों वाले पेपर ही अपने आप प्रकाशित होते हैं।';

  @override
  String get paperStatusFailed => 'जाँच विफल';

  @override
  String get paperStatusPending => 'समीक्षा लंबित';

  @override
  String get paperStatusApproved => 'स्वीकृत';

  @override
  String get paperStatusPublished => 'प्रकाशित';

  @override
  String get paperStatusUnpublished => 'अप्रकाशित';

  @override
  String get paperStatusRejected => 'अस्वीकृत';

  @override
  String get paperGenerate => 'पेपर बनाएँ';

  @override
  String get paperGenerateHelp =>
      'पेपर सत्यापित पैटर्न पर स्वीकृत बैंक प्रश्नों से बनते हैं। AI केवल कम पड़ने वाले अनुभाग को मासिक बजट के भीतर भरता है। नए पेपर समीक्षा का इंतज़ार करते हैं।';

  @override
  String get paperExamStage => 'परीक्षा चरण और भाषा';

  @override
  String get paperCount => 'पेपरों की संख्या';

  @override
  String get paperFewer => 'कम';

  @override
  String get paperMore => 'अधिक';

  @override
  String get paperQueue => 'जनरेशन कतार में डालें';

  @override
  String get paperQueued =>
      'जनरेशन कतार में है। ऐप बंद करने पर भी यह सर्वर पर चलेगा।';

  @override
  String get paperNone => 'अभी यहाँ कोई पेपर नहीं';

  @override
  String paperVersion(int version) {
    return 'v$version';
  }

  @override
  String paperErrors(int count) {
    return '$count त्रुटियाँ';
  }

  @override
  String paperWarnings(int count) {
    return '$count चेतावनियाँ';
  }

  @override
  String paperAiQuestions(int count) {
    return '$count AI प्रश्न';
  }

  @override
  String get paperAutoPublished => 'स्वतः प्रकाशित';

  @override
  String paperAiBudget(int used, int budget) {
    return 'इस महीने AI प्रश्न: $budget में से $used';
  }

  @override
  String get paperMostAttempted => 'सबसे अधिक प्रयास';

  @override
  String paperUsageLine(int attempts, int completed, String average) {
    return '$attempts प्रयास · $completed पूर्ण · औसत $average%';
  }

  @override
  String get paperPreviewTitle => 'पेपर पूर्वावलोकन';

  @override
  String get paperApprove => 'स्वीकृत करें';

  @override
  String get paperPublish => 'प्रकाशित करें';

  @override
  String get paperUnpublish => 'अप्रकाशित करें';

  @override
  String get paperReject => 'अस्वीकार करें';

  @override
  String get paperRejectReason => 'कारण (आवश्यक)';

  @override
  String get paperNewVersion => 'नया संस्करण';

  @override
  String get paperNewVersionDone => 'समीक्षा के लिए नया संस्करण बना';

  @override
  String get paperRevalidate => 'जाँच फिर चलाएँ';

  @override
  String paperReviewNote(String note) {
    return 'समीक्षा टिप्पणी: $note';
  }

  @override
  String get paperValidation => 'सत्यापन रिपोर्ट';

  @override
  String get paperAllChecksPassed => 'सभी जाँच सफल';

  @override
  String paperQuestions(int count) {
    return 'प्रश्न ($count)';
  }

  @override
  String get paperReplace => 'बदलें';

  @override
  String get paperReplaced => 'प्रश्न बदला और जाँच फिर चली';

  @override
  String get paperAiTag => 'AI-लिखित';

  @override
  String paperExplanation(String text) {
    return 'व्याख्या: $text';
  }

  @override
  String get jobQueued => 'कतार में';

  @override
  String get jobRunning => 'चल रहा';

  @override
  String get jobSucceeded => 'सफल';

  @override
  String get jobFailed => 'विफल जॉब';

  @override
  String get jobNone => 'कोई जनरेशन जॉब नहीं';

  @override
  String jobProgress(int done, int total) {
    return '$total में से $done पेपर';
  }

  @override
  String jobTrigger(String trigger) {
    return '$trigger द्वारा';
  }

  @override
  String jobFailedPapers(int count) {
    return '$count जाँच विफल';
  }

  @override
  String get jobRetry => 'पुनः प्रयास';

  @override
  String get paperEmergencyStop => 'सारा ऑटो-प्रकाशन रोकें';

  @override
  String get paperEmergencyStopSub =>
      'आपात स्विच: चालू होने पर कोई भी पेपर एडमिन के बिना प्रकाशित नहीं होगा।';

  @override
  String get paperSuperOnly => 'इसे केवल सुपर एडमिन बदल सकते हैं।';

  @override
  String get paperAiBudgetTitle => 'मासिक AI प्रश्न बजट';

  @override
  String get paperAiBudgetLabel => 'प्रति माह प्रश्न';

  @override
  String get paperEditBudget => 'बजट बदलें';

  @override
  String paperInventory(int published, int review, int failed) {
    return 'प्रकाशित $published · समीक्षा में $review · विफल $failed';
  }

  @override
  String paperActiveJob(String status) {
    return 'जॉब: $status';
  }

  @override
  String get paperReplenish => 'स्वचालित पुनःपूर्ति';

  @override
  String get paperReplenishSub =>
      'प्रकाशित पेपर न्यूनतम से कम होने पर पेपर बनाएँ';

  @override
  String get paperTarget => 'लक्ष्य पेपर';

  @override
  String get paperMinimum => 'न्यूनतम प्रकाशित';

  @override
  String get paperBatch => 'प्रति रन पेपर';

  @override
  String get paperAllowAi => 'AI से पूर्ति की अनुमति';

  @override
  String get paperAllowAiSub => 'केवल बैंक में कमी होने पर AI से प्रश्न लिखें';

  @override
  String get paperAutoPublish => 'साफ़ पेपर स्वतः प्रकाशित करें';

  @override
  String get paperAutoPublishSub =>
      'डिफ़ॉल्ट रूप से बंद। पर्याप्त समीक्षित पेपर के बाद ही चालू करें।';

  @override
  String get paperSave => 'सहेजें';

  @override
  String get mockPaperUnavailable =>
      'यह मॉक टेस्ट अब उपलब्ध नहीं है। सूची ताज़ा कर दी गई है।';

  @override
  String paperReviewWarnings(int count) {
    return '$count चेतावनियाँ देखें';
  }

  @override
  String get paperReviewWarningsBody =>
      'केवल तभी आगे बढ़ें जब आपने इन्हें जाँच लिया हो और पेपर को इसी रूप में स्वीकार करते हों। आपका निर्णय दर्ज किया जाएगा।';

  @override
  String get visualUnavailable =>
      'इस प्रश्न का चार्ट नहीं दिखाया जा सका। यदि आप उत्तर नहीं दे पा रहे हैं तो प्रश्न रिपोर्ट करें।';

  @override
  String visualUnit(String unit) {
    return 'मान $unit में';
  }

  @override
  String get visualBar => 'दंड आरेख';

  @override
  String get visualGroupedBar => 'समूहित दंड आरेख';

  @override
  String get visualStackedBar => 'स्टैक्ड दंड आरेख';

  @override
  String get visualLine => 'रेखा ग्राफ';

  @override
  String get visualPie => 'पाई चार्ट';

  @override
  String get visualDoughnut => 'डोनट चार्ट';

  @override
  String get visualTable => 'डेटा तालिका';

  @override
  String get noteFigureUnavailable => 'यह चित्र नहीं दिखाया जा सका';

  @override
  String get noteIllustrativeData =>
      'उदाहरण के लिए आँकड़े (हल किया गया उदाहरण)';

  @override
  String get noteFigureZoom => 'ज़ूम';

  @override
  String get noteWriting => 'लिखा जा रहा है…';

  @override
  String get noteNewSection => 'नया भाग जुड़ा';

  @override
  String get adminFullAccessControl => 'पूर्ण अनुमति और नियंत्रण';

  @override
  String get adminQuestionStatus => 'प्रश्नों की स्थिति';

  @override
  String get adminMockStatus => 'फुल-लेंथ मॉक टेस्ट';

  @override
  String get adminStarted => 'शुरू किए';

  @override
  String adminCompletionRate(int percent) {
    return 'शुरू किए गए मॉक में से $percent% पूरे';
  }

  @override
  String adminApprovedShare(int percent) {
    return 'बैंक के $percent% प्रश्न स्वीकृत';
  }

  @override
  String get adminFilterAllRoles => 'सभी भूमिकाएँ';

  @override
  String get adminFilterAllStatus => 'सभी स्थितियाँ';

  @override
  String adminSuspendConfirm(String name) {
    return 'खाता दोबारा सक्रिय होने तक $name साइन इन नहीं कर पाएँगे।';
  }

  @override
  String adminReactivateConfirm(String name) {
    return '$name फिर से साइन इन कर पाएँगे।';
  }

  @override
  String adminRoleConfirm(String name, String role) {
    return '$name की भूमिका बदलकर $role करें?';
  }

  @override
  String get adminUserDetail => 'उपयोगकर्ता विवरण';

  @override
  String get adminUserAccount => 'खाता';

  @override
  String get adminMobileLabel => 'मोबाइल';

  @override
  String get adminEmailLabel => 'ईमेल';

  @override
  String get adminTargetExam => 'लक्ष्य परीक्षा';

  @override
  String get adminJoined => 'जुड़े';

  @override
  String get adminLastLogin => 'अंतिम साइन-इन';

  @override
  String get adminNoPermissions => 'कोई एडमिन अनुमति नहीं दी गई';

  @override
  String get adminActionsTitle => 'कार्रवाइयाँ';

  @override
  String get adminReadOnlyUsers =>
      'केवल सुपर एडमिन भूमिका या खाते की स्थिति बदल सकते हैं।';

  @override
  String get adminHistoryTitle => 'गतिविधि इतिहास';

  @override
  String get adminNoHistory => 'अभी तक भूमिका या स्थिति में कोई बदलाव नहीं';

  @override
  String get adminActionRole => 'भूमिका बदली';

  @override
  String get adminActionStatus => 'खाते की स्थिति बदली';

  @override
  String get adminActionProvision => 'सुपर एडमिन बनाया गया';

  @override
  String get adminPatternStages => 'परीक्षा चरण';

  @override
  String get adminPatternVerified => 'सत्यापित';

  @override
  String get adminPatternUnverified => 'असत्यापित';

  @override
  String get adminPatternReadyShort => 'तैयार';

  @override
  String get adminPatternPendingShort => 'तैयार नहीं';

  @override
  String get adminPatternSearchHint => 'परीक्षा या चरण खोजें';

  @override
  String get adminNoPatterns => 'इन फ़िल्टर से कोई पैटर्न नहीं मिला';

  @override
  String get adminPatternSummary => 'पैटर्न सारांश';

  @override
  String get adminPatternQuestions => 'प्रश्न';

  @override
  String get adminPatternMarks => 'कुल अंक';

  @override
  String get adminPatternDuration => 'अवधि';

  @override
  String get adminPatternNegative => 'नकारात्मक अंकन';

  @override
  String get adminNoNegative => 'कोई नकारात्मक अंकन नहीं';

  @override
  String get adminNegativeBySection => 'खंड के अनुसार अलग';

  @override
  String get adminPatternSections => 'खंड';

  @override
  String get adminPatternVersion => 'संस्करण';

  @override
  String get adminPatternVerification => 'सत्यापन';

  @override
  String get adminPatternStructure => 'खंड संरचना';

  @override
  String get adminSources => 'स्रोत';

  @override
  String get adminNoSources => 'कोई स्रोत दर्ज नहीं';

  @override
  String get adminPatternReadOnly =>
      'पैटर्न यहाँ केवल देखने के लिए हैं। ये सर्वर पर सत्यापित पैटर्न डेटा से ही बदलते हैं।';

  @override
  String adminMinutes(int minutes) {
    return '$minutes मिनट';
  }

  @override
  String adminQuestionsCount(int count) {
    return '$count प्रश्न';
  }

  @override
  String adminMarksEach(String marks) {
    return 'प्रत्येक $marks अंक';
  }

  @override
  String get adminActivitySearchHint => 'एडमिन या उपयोगकर्ता खोजें';

  @override
  String get adminNoMatches => 'इन फ़िल्टर से कुछ नहीं मिला';

  @override
  String get adminActivityLatest => 'नवीनतम 30 बदलाव दिखाए जा रहे हैं';

  @override
  String get refresh => 'रीफ़्रेश करें';

  @override
  String get jobStatusFailed => 'विफल';

  @override
  String paperBudgetUsed(int count) {
    return 'उपयोग $count';
  }

  @override
  String paperBudgetLimit(int count) {
    return 'बजट $count';
  }

  @override
  String paperBudgetRemaining(int count) {
    return 'शेष $count';
  }

  @override
  String get paperAiThisMonth => 'इस महीने AI प्रश्न';

  @override
  String get paperListTitle => 'पेपर';

  @override
  String get paperSearchHint => 'पेपर या परीक्षा खोजें';

  @override
  String get paperAllExams => 'सभी परीक्षाएँ';

  @override
  String get paperAllStages => 'सभी चरण';

  @override
  String get paperAllLanguages => 'सभी भाषाएँ';

  @override
  String get paperChecksOk => 'जाँच पास';

  @override
  String get paperNoReadyStage =>
      'अभी किसी परीक्षा चरण का पैटर्न सत्यापित नहीं है।';

  @override
  String get paperUnpublishConfirm =>
      'छात्र अब यह पेपर नहीं देखेंगे। पहले के प्रयास सुरक्षित रहेंगे।';

  @override
  String paperErrorsTitle(int count) {
    return '$count त्रुटियाँ';
  }

  @override
  String get paperErrorsHint =>
      'त्रुटियाँ स्वीकृति रोकती हैं। प्रश्न बदलें या पेपर अस्वीकार करें।';

  @override
  String paperWarningsTitle(int count) {
    return '$count चेतावनियाँ';
  }

  @override
  String get paperWarningsHint =>
      'स्वीकृति से पहले चेतावनियों की समीक्षा और स्वीकार करना ज़रूरी है।';

  @override
  String get jobSearchHint => 'परीक्षा या चरण खोजें';

  @override
  String get jobCreated => 'बनाया गया';

  @override
  String get jobUpdated => 'अपडेट';

  @override
  String get jobStarted => 'शुरू';

  @override
  String get jobFinished => 'समाप्त';

  @override
  String get jobTriggerManual => 'एडमिन अनुरोध';

  @override
  String get jobTriggerReplenish => 'स्वचालित पूर्ति';

  @override
  String get jobTriggerRetry => 'पुनः प्रयास';

  @override
  String get jobTriggerLabel => 'किसके द्वारा';

  @override
  String get jobDetail => 'जॉब विवरण';

  @override
  String get jobScope => 'दायरा';

  @override
  String get paperLanguage => 'भाषा';

  @override
  String get jobPapers => 'पेपर';

  @override
  String get jobAttempts => 'प्रयास';

  @override
  String get jobRetryOf => 'इसका पुनः प्रयास';

  @override
  String get jobFailureReason => 'विफलता का कारण';

  @override
  String get jobLog => 'सर्वर लॉग';

  @override
  String get jobNoLog => 'अभी कोई लॉग नहीं';

  @override
  String get paperAutomationAdminNote =>
      'आप पूर्ति और AI टॉप-अप बदल सकते हैं। AI बजट, आपात रोक और ऑटो-पब्लिश केवल सुपर एडमिन के लिए हैं।';

  @override
  String get paperAutoPublishTitle => 'ऑटो-पब्लिशिंग';

  @override
  String get paperStopOnConfirm =>
      'जब तक आप इसे बंद नहीं करते, कोई पेपर एडमिन के बिना प्रकाशित नहीं होगा।';

  @override
  String get paperStopOffConfirm =>
      'जिन चरणों में ऑटो-पब्लिश चालू है, वे बिना समीक्षा के साफ़ पेपर फिर प्रकाशित करेंगे।';

  @override
  String get paperStopActive => 'आपात रोक चालू';

  @override
  String get paperStopInactive => 'आपात रोक बंद';

  @override
  String paperAutoPublishStages(int count) {
    return '$count चरणों में ऑटो-पब्लिश चालू';
  }

  @override
  String get paperStageSettings => 'परीक्षा चरण के अनुसार सेटिंग';

  @override
  String get paperNoStages => 'कोई परीक्षा चरण सेट नहीं';

  @override
  String get paperInReview => 'समीक्षा में';

  @override
  String get paperReplenishGroup => 'पूर्ति';

  @override
  String get paperAiGroup => 'AI निर्माण';

  @override
  String get paperAutoPublishWarning =>
      'इस चरण के साफ़ पेपर बिना एडमिन समीक्षा के छात्रों तक पहुँचेंगे। पर्याप्त समीक्षित पेपर के बाद ही इसे चालू करें।';

  @override
  String get paperAutoPublishEnable => 'चालू करें';

  @override
  String get paperAutoPublishOnNote =>
      'सहेजने के बाद इस चरण में ऑटो-पब्लिश चालू होगा।';

  @override
  String get paperUnsaved => 'बिना सहेजे बदलाव';

  @override
  String get auditSubjectTrees => 'विषय वृक्ष';

  @override
  String get auditExams => 'ऑडिट की गई परीक्षाएँ';

  @override
  String get auditChaptersTotal => 'सभी वृक्षों में अध्याय';

  @override
  String get auditIssuesTotal => 'खुली समस्याएँ';

  @override
  String get auditOfficialChapters => 'आधिकारिक अध्याय';

  @override
  String get auditUnverifiedChapters => 'असत्यापित या ड्राफ़्ट';

  @override
  String get auditSearchHint => 'परीक्षा या विषय खोजें';

  @override
  String get auditClean => 'कोई समस्या नहीं';

  @override
  String auditIssueCount(int count) {
    return '$count समस्याएँ';
  }

  @override
  String get auditChaptersLabel => 'अध्याय';

  @override
  String get auditTopicsLabel => 'विषय';

  @override
  String get auditUnitsLabel => 'अंतिम इकाइयाँ';

  @override
  String get auditIssueSections => 'जाँचें';
}
