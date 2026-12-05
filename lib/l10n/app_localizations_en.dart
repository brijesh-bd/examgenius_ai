// ignore: unused_import
import 'package:intl/intl.dart' as intl;

import 'app_localizations.dart';

// ignore_for_file: type=lint

/// The translations for English (`en`).
class AppLocalizationsEn extends AppLocalizations {
  AppLocalizationsEn([String locale = 'en']) : super(locale);

  @override
  String get appName => 'ExamGenius AI';

  @override
  String get appTagline => 'Your Bridge to Government Success';

  @override
  String get skip => 'Skip';

  @override
  String get next => 'Next';

  @override
  String get getStarted => 'Get Started';

  @override
  String get chooseLanguage => 'Choose your language';

  @override
  String get chooseLanguageSubtitle =>
      'You can change this anytime from your profile.';

  @override
  String get onboarding1Title => 'AI-Powered Practice';

  @override
  String get onboarding1Body =>
      'Get exam-level questions instantly with the power of AI';

  @override
  String get onboarding2Title => 'Mock Tests';

  @override
  String get onboarding2Body =>
      'Full-length and topic-wise tests with real exam pattern';

  @override
  String get onboarding3Title => 'Performance Analytics';

  @override
  String get onboarding3Body =>
      'Track accuracy, find weak chapters and improve every day';

  @override
  String get welcomeBack => 'Welcome Back';

  @override
  String get loginSubtitle => 'Login to continue your preparation';

  @override
  String get mobileNumber => 'Mobile Number';

  @override
  String get password => 'Password';

  @override
  String get forgotPassword => 'Forgot Password?';

  @override
  String get login => 'Login';

  @override
  String get loginWithOtp => 'Continue with OTP';

  @override
  String get noAccount => 'Don\'t have an account?';

  @override
  String get register => 'Register';

  @override
  String get createAccount => 'Create account';

  @override
  String get registerSubtitle => 'Start your journey to a government job';

  @override
  String get fullName => 'Full name';

  @override
  String get email => 'Email (optional)';

  @override
  String get confirmPassword => 'Confirm password';

  @override
  String get targetExam => 'Target exam';

  @override
  String get alreadyHaveAccount => 'Already have an account?';

  @override
  String get agreeTerms => 'I agree to the Terms of Service and Privacy Policy';

  @override
  String get errorRequired => 'This field is required';

  @override
  String get errorMobile => 'Enter a valid 10-digit Indian mobile number';

  @override
  String get errorPassword => 'Password must be at least 8 characters';

  @override
  String get errorPasswordMatch => 'Passwords do not match';

  @override
  String get errorEmail => 'Enter a valid email address';

  @override
  String get errorName => 'Enter your full name';

  @override
  String get errorTerms => 'Please accept the terms to continue';

  @override
  String get errorGeneric => 'Something went wrong. Please try again.';

  @override
  String get errorInvalidCredentials => 'Invalid email/mobile or password';

  @override
  String get errorNetwork =>
      'Cannot reach the ExamGenius server. Check your internet connection and try again.';

  @override
  String get errorMobileTaken =>
      'This mobile number is already registered. Please log in.';

  @override
  String get errorEmailTaken =>
      'This email is already registered. Please log in.';

  @override
  String get errorAiBusy =>
      'AI is busy right now. Please try again in a minute.';

  @override
  String get errorSessionExpired =>
      'Your session expired. Please log in again.';

  @override
  String get proName => 'ExamGenius Pro';

  @override
  String get proTagline => 'Unlimited practice with AI explanations';

  @override
  String get planFree => 'Free';

  @override
  String get planPro => 'Pro';

  @override
  String get myPlan => 'My Plan';

  @override
  String get seePlans => 'See Pro plans';

  @override
  String get upgradeToPro => 'Upgrade to Pro';

  @override
  String get maybeLater => 'Maybe later';

  @override
  String startTrial(int days) {
    return 'Start $days-day free trial';
  }

  @override
  String get trialStarted =>
      'Your Pro trial has started. Enjoy unlimited practice!';

  @override
  String get trialFailed => 'Could not start the trial. Please try again.';

  @override
  String proUntil(String date) {
    return 'Pro until $date';
  }

  @override
  String trialUntil(String date) {
    return 'Free trial until $date';
  }

  @override
  String freeSetsLeft(int left, int total) {
    return '$left of $total free sets left today';
  }

  @override
  String perMonth(int price) {
    return '₹$price/month';
  }

  @override
  String planMonths(int months) {
    String _temp0 = intl.Intl.pluralLogic(
      months,
      locale: localeName,
      other: '$months Months',
      one: '1 Month',
    );
    return '$_temp0';
  }

  @override
  String priceInr(int price) {
    return '₹$price';
  }

  @override
  String savePercent(int percent) {
    return 'Save $percent%';
  }

  @override
  String get mostPopular => 'Most Popular';

  @override
  String choosePlan(String plan) {
    return 'Choose $plan';
  }

  @override
  String get paymentsComingSoon =>
      'Online payment is coming soon. Start the free trial to use Pro now.';

  @override
  String get featureCompare => 'Free vs Pro';

  @override
  String get featurePracticeSets => 'Practice sets';

  @override
  String featureFreeSets(int count) {
    return '$count per day';
  }

  @override
  String get featureUnlimited => 'Unlimited';

  @override
  String get featureQuestionsPerSet => 'Questions per set';

  @override
  String featureUpTo(int count) {
    return 'Up to $count';
  }

  @override
  String get featureReview => 'Scorecard & explanations';

  @override
  String get featureSaved => 'Saved practice';

  @override
  String get featureFreshAi => 'Brand-new AI questions';

  @override
  String get pricesIncludeGst => 'Prices include GST. Cancel anytime.';

  @override
  String get limitDailySetsTitle => 'You have used today\'s free sets';

  @override
  String limitDailySetsBody(int max) {
    return 'Free plan includes $max practice sets per day. New sets unlock at midnight, or go Pro for unlimited practice.';
  }

  @override
  String get limitDailyQuestionsTitle => 'Daily limit reached';

  @override
  String limitDailyQuestionsBody(int max) {
    return 'You have practised $max questions today. Great work! More unlock at midnight.';
  }

  @override
  String get limitSetSizeTitle => 'Bigger sets are a Pro feature';

  @override
  String limitSetSizeBody(int max) {
    return 'Free plan allows up to $max questions per set. Go Pro for sets of up to 30.';
  }

  @override
  String get limitSavedTitle => 'Saved practice is full';

  @override
  String limitSavedBody(int max) {
    return 'Free plan keeps $max saved sets. Delete one or go Pro for unlimited saved practice.';
  }

  @override
  String get limitFreshTitle => 'Brand-new AI questions are Pro';

  @override
  String get limitFreshBody =>
      'Free plan uses our question bank. Go Pro to get freshly generated AI questions every time.';

  @override
  String get freshAiToggle => 'Brand-new AI questions';

  @override
  String get freshAiToggleHint =>
      'Skip the question bank and generate new ones (Pro)';

  @override
  String get proLocked => 'Pro';

  @override
  String get createPractice => 'Create Practice';

  @override
  String get changeExam => 'Change exam';

  @override
  String get stepSubject => 'Subject';

  @override
  String get stepTopics => 'Topics';

  @override
  String get stepLevel => 'Level';

  @override
  String get stepQuestions => 'Questions';

  @override
  String selectedCount(int count) {
    return '$count selected';
  }

  @override
  String subjectWithCount(String name, int count) {
    return '$name ($count)';
  }

  @override
  String practiceSummary(String subjects, int topics, String level, int count) {
    String _temp0 = intl.Intl.pluralLogic(
      topics,
      locale: localeName,
      other: '$topics topics',
      one: '1 topic',
    );
    return '$subjects · $_temp0 · $level · $count Qs';
  }

  @override
  String get selectAtLeastOneTopic => 'Select at least 1 topic to start';

  @override
  String get quick10 => 'Quick 10';

  @override
  String get quick10Hint => 'Mixed from the whole exam';

  @override
  String get lastPractice => 'Last practice';

  @override
  String get lastPracticeHint => 'Repeat your last setup';

  @override
  String get weakTopics => 'Weak Topics';

  @override
  String get weakTopicsHint => 'Focus where you lose marks';

  @override
  String get noLastPractice => 'No previous practice for this exam yet.';

  @override
  String get noWeakTopics =>
      'Practise a few sets first. We will then find your weak topics.';

  @override
  String get quickStart => 'Quick start';

  @override
  String get orBuildYourOwn => 'Or build your own';

  @override
  String get retry => 'Retry';

  @override
  String get comingSoon => 'Coming soon';

  @override
  String get comingSoonBody =>
      'This feature is being built and will be available in the next update.';

  @override
  String greeting(String name) {
    return 'Hello, $name';
  }

  @override
  String preparingFor(String exam) {
    return 'Preparing for $exam';
  }

  @override
  String get dailyGoal => 'Today\'s goal';

  @override
  String dailyGoalProgress(int done, int total) {
    return '$done of $total questions';
  }

  @override
  String streakDays(int count) {
    return '$count day streak';
  }

  @override
  String get continuePreparation => 'Continue preparation';

  @override
  String get resume => 'Resume';

  @override
  String get aiGeneratorTitle => 'AI Question Generator';

  @override
  String get aiGeneratorSubtitle => 'Generate exam-level questions instantly';

  @override
  String get generateNow => 'Generate Now';

  @override
  String get quickActions => 'Quick actions';

  @override
  String get mockTests => 'Mock Tests';

  @override
  String get dailyPractice => 'Daily Practice';

  @override
  String get previousYear => 'Previous Year Questions';

  @override
  String get analytics => 'Analytics';

  @override
  String get examCategories => 'Exam categories';

  @override
  String get seeAll => 'See all';

  @override
  String get railwayExams => 'Railway Exams';

  @override
  String get sscExams => 'SSC Exams';

  @override
  String get bankingExams => 'Banking Exams';

  @override
  String examsCount(int count) {
    return '$count exams';
  }

  @override
  String get performance => 'Performance';

  @override
  String get accuracy => 'Accuracy';

  @override
  String get testsTaken => 'Tests taken';

  @override
  String get avgScore => 'Avg score';

  @override
  String get recentResults => 'Recent results';

  @override
  String get noResultsYet => 'No tests attempted yet';

  @override
  String get noResultsBody => 'Take your first mock test to see results here.';

  @override
  String get subscriptionFree => 'Free plan';

  @override
  String subscriptionFreeBody(int left) {
    return '$left AI questions left today';
  }

  @override
  String get upgrade => 'Upgrade';

  @override
  String get navHome => 'Home';

  @override
  String get navSaved => 'Library';

  @override
  String get navPractice => 'Practice';

  @override
  String get navAnalytics => 'Analytics';

  @override
  String get navProfile => 'Profile';

  @override
  String get notifications => 'Notifications';

  @override
  String get profile => 'Profile';

  @override
  String get language => 'Language';

  @override
  String get theme => 'Theme';

  @override
  String get themeSystem => 'System';

  @override
  String get themeLight => 'Light';

  @override
  String get themeDark => 'Dark';

  @override
  String get logout => 'Log out';

  @override
  String get english => 'English';

  @override
  String get hindi => 'हिन्दी';

  @override
  String get orDivider => 'or';

  @override
  String get greetingSubtitle => 'Let\'s prepare smart for your dream job!';

  @override
  String get bookmarks => 'Bookmarks';

  @override
  String get subscription => 'Subscription';

  @override
  String get changeLanguage => 'Change language';

  @override
  String get aiPowered => 'AI Powered';

  @override
  String get startNow => 'Start Now';

  @override
  String get chooseYourExam => 'Choose Your Exam';

  @override
  String get viewAll => 'View All';

  @override
  String get myProgress => 'My Progress';

  @override
  String get prepProgressTitle => 'Your Preparation Progress';

  @override
  String get prepProgressBody => 'Keep going! You are doing great.';

  @override
  String get recentTestResults => 'Recent Test Results';

  @override
  String questionsCount(int count) {
    return '$count Questions';
  }

  @override
  String get goPremium => 'Go Premium';

  @override
  String get goPremiumBody =>
      'Unlock unlimited AI questions, full mock tests & more';

  @override
  String get upgradeNow => 'Upgrade Now';

  @override
  String get menu => 'Menu';

  @override
  String get selectExam => 'Select exam';

  @override
  String get dailyPrepTitle => 'Today\'s Preparation';

  @override
  String get premiumActive => 'Premium active';

  @override
  String get premiumActiveBody => 'Unlimited AI questions and full mock tests';

  @override
  String get selectedExam => 'Selected exam';

  @override
  String get goalComplete => 'Goal complete! Great work.';

  @override
  String get chooseExamPrompt => 'Choose an exam and start your preparation';

  @override
  String get generateQuestions => 'Generate Questions';

  @override
  String get quickAccess => 'Quick access';

  @override
  String get selectExamBody => 'Select the exam you are preparing for';

  @override
  String get currentTarget => 'Current target';

  @override
  String get syllabusTitle => 'Syllabus';

  @override
  String get selectTopics => 'Select topics';

  @override
  String get clear => 'Clear';

  @override
  String subjectsCount(int count) {
    return '$count subjects';
  }

  @override
  String topicsCount(int count) {
    return '$count topics';
  }

  @override
  String topicsSelected(int count) {
    return '$count selected';
  }

  @override
  String get difficultyLevel => 'Difficulty level';

  @override
  String get difficultyEasy => 'Easy';

  @override
  String get difficultyMedium => 'Medium';

  @override
  String get difficultyHard => 'Hard';

  @override
  String get numberOfQuestions => 'Number of questions';

  @override
  String get generatorIncomplete =>
      'Select topics, difficulty and number of questions';

  @override
  String get generatedQuestionsTitle => 'Practice Questions';

  @override
  String get generatingQuestions => 'AI is preparing exam-level questions…';

  @override
  String get noQuestionsForSelection =>
      'No questions available for this selection yet. Try another topic or level.';

  @override
  String get sampleQuestionsNote =>
      'Preview mode: these are sample exam-level questions. Live AI generation starts once the ExamGenius server is connected.';

  @override
  String fewerQuestionsNote(int available, int requested) {
    return '$available of $requested questions available for this selection';
  }

  @override
  String scoreSoFar(int correct, int attempted) {
    return 'Score: $correct/$attempted';
  }

  @override
  String questionNumber(int number) {
    return 'Q$number';
  }

  @override
  String get correctAnswer => 'Correct!';

  @override
  String get incorrectAnswer => 'Incorrect';

  @override
  String get explanation => 'Explanation';

  @override
  String greetingMorning(String name) {
    return 'Good Morning, $name!';
  }

  @override
  String greetingAfternoon(String name) {
    return 'Good Afternoon, $name!';
  }

  @override
  String greetingEvening(String name) {
    return 'Good Evening, $name!';
  }

  @override
  String get defaultStudentName => 'Aspirant';

  @override
  String get keepLearning => 'Keep learning, keep improving!';

  @override
  String get homeChooseExam => 'Choose Your Exam';

  @override
  String get railway => 'Railway';

  @override
  String get ssc => 'SSC';

  @override
  String get banking => 'Banking';

  @override
  String get mockTestsSub => 'Full-length & Topic-wise';

  @override
  String get dailyPracticeSub => 'Small sets, big progress';

  @override
  String get previousYearPapers => 'Previous Year Papers';

  @override
  String get previousYearSub => 'Real Exam Questions (PYQs)';

  @override
  String get more => 'More';

  @override
  String get aiLabel => 'AI';

  @override
  String get doneButton => 'Done';

  @override
  String get singleSelection => 'Single';

  @override
  String get multipleSelection => 'Multiple';

  @override
  String get selectionType => 'Selection type';

  @override
  String get singleSelectionHint => 'Choose one topic';

  @override
  String get multipleSelectionHint => 'Choose one or more topics';

  @override
  String get selectAll => 'Select all';

  @override
  String get emailOrMobile => 'Email or Mobile Number';

  @override
  String get errorEmailOrMobile =>
      'Enter a valid email or 10-digit mobile number';

  @override
  String get rememberMe => 'Remember Me';

  @override
  String get showPassword => 'Show password';

  @override
  String get hidePassword => 'Hide password';

  @override
  String get loginHeadlinePrepare => 'Prepare';

  @override
  String get loginHeadlineSmarter => 'smarter.';

  @override
  String get loginHeadlineAchieve => 'Achieve';

  @override
  String get loginHeadlineMore => 'more.';

  @override
  String get loginTagline =>
      'Your Railway, SSC & Banking preparation starts here.';

  @override
  String get signUp => 'Sign Up';

  @override
  String get continueWithMobileOtp => 'Continue with Mobile OTP';

  @override
  String get forgotTitle => 'Forgot Password?';

  @override
  String get forgotSubtitle =>
      'Enter your registered email or mobile number. We will send you a reset link or OTP.';

  @override
  String get sendResetLink => 'Send Reset Link';

  @override
  String get rememberPassword => 'Remember your password?';

  @override
  String get resetSentTitle => 'Check your inbox';

  @override
  String resetSentBody(String target) {
    return 'We have sent password reset instructions to $target';
  }

  @override
  String get backToLogin => 'Back to Login';

  @override
  String get didntReceive => 'Didn\'t receive it?';

  @override
  String get resend => 'Resend';

  @override
  String get resetSecureNote =>
      'For your security, the link expires in 15 minutes.';

  @override
  String questionOfTotal(int current, int total) {
    return 'Question $current of $total';
  }

  @override
  String answeredOfTotal(int answered, int total) {
    return '$answered/$total answered';
  }

  @override
  String get previousQuestion => 'Previous';

  @override
  String get nextQuestion => 'Next';

  @override
  String get clearAnswer => 'Clear Answer';

  @override
  String get questionPalette => 'Question Palette';

  @override
  String get paletteAnswered => 'Answered';

  @override
  String get paletteNotAnswered => 'Not Answered';

  @override
  String get paletteCurrent => 'Current';

  @override
  String get submitTest => 'Submit Test';

  @override
  String answerAllToSubmit(int left) {
    return 'Answer all questions to enable Submit ($left left)';
  }

  @override
  String get allAnsweredReady => 'All questions answered. You can submit now.';

  @override
  String timeLeftLabel(String time) {
    return 'Time left $time';
  }

  @override
  String get timeUpSubmitting => 'Time is up! Submitting your test…';

  @override
  String get leaveTestTitle => 'Leave this test?';

  @override
  String get leaveTestBody => 'Your answers will not be saved.';

  @override
  String get leaveTest => 'Leave';

  @override
  String get continueTest => 'Continue Test';

  @override
  String get selectOptionHint => 'Select one option';

  @override
  String get submitConfirmTitle => 'Submit Test';

  @override
  String get submitConfirmBody => 'Are you sure you want to submit your test?';

  @override
  String get totalQuestions => 'Total Questions';

  @override
  String get answeredQuestions => 'Answered';

  @override
  String get unansweredQuestions => 'Unanswered';

  @override
  String get timeRemaining => 'Time Remaining';

  @override
  String get submitWarningUnanswered => 'Unanswered questions get 0 marks.';

  @override
  String get submitNoChanges => 'You cannot change answers after submitting.';

  @override
  String get cancel => 'Cancel';

  @override
  String get submittingTest => 'Submitting your test…';

  @override
  String get submitFailed =>
      'Could not submit your test. Check your connection and try again.';

  @override
  String get testCompleted => 'Test Completed';

  @override
  String get finalScore => 'Final Score';

  @override
  String get correctAnswers => 'Correct';

  @override
  String get incorrectAnswers => 'Incorrect';

  @override
  String get backToDashboard => 'Back to Dashboard';

  @override
  String get autoSubmittedNote =>
      'Time ran out, so your test was submitted automatically.';

  @override
  String get congratulations => 'Congratulations!';

  @override
  String completedOn(String date) {
    return 'Completed on $date';
  }

  @override
  String get unattempted => 'Unattempted';

  @override
  String get accuracyLabel => 'Accuracy';

  @override
  String scoreOutOf(String max) {
    return 'out of $max';
  }

  @override
  String get markingScheme => '+1 correct · −0.25 incorrect · 0 unattempted';

  @override
  String get answerBreakdown => 'Correct vs Incorrect';

  @override
  String get timeTaken => 'Time Taken';

  @override
  String get avgPerQuestion => 'Avg per Question';

  @override
  String get performanceAnalysis => 'Performance Analysis';

  @override
  String get strongTopics => 'Strong Topics';

  @override
  String get quickWeakTopics => 'Weak topics';

  @override
  String get noneYet => 'None yet';

  @override
  String get topicWiseAccuracy => 'Topic-wise Accuracy';

  @override
  String topicScore(int correct, int total) {
    return '$correct/$total correct';
  }

  @override
  String get recommendedPractice => 'Recommended Practice';

  @override
  String recommendRevise(String topic, int correct, int total) {
    return 'Revise $topic: you got $correct of $total right. Practise it again at the same level.';
  }

  @override
  String get recommendNextLevel =>
      'Great work! Try the next difficulty level to keep improving.';

  @override
  String get recommendKeepGoing =>
      'Good effort! Review the explanations and practise your mistakes once more.';

  @override
  String get reviewAnswers => 'Review Answers';

  @override
  String get savePractice => 'Save Practice';

  @override
  String get retryWrong => 'Retry Wrong Questions';

  @override
  String get reviewTitle => 'Answer Review';

  @override
  String get filterAll => 'All';

  @override
  String filterWithCount(String label, int count) {
    return '$label ($count)';
  }

  @override
  String get yourAnswer => 'Your answer';

  @override
  String get correctAnswerLabel => 'Correct answer';

  @override
  String get notAnswered => 'Not answered';

  @override
  String get statusCorrect => 'Correct';

  @override
  String get statusIncorrect => 'Incorrect';

  @override
  String get statusUnattempted => 'Unattempted';

  @override
  String get whyCorrect => 'Why this is correct';

  @override
  String get whyWrong => 'Why your answer was wrong';

  @override
  String wrongChoiceNote(String yours, String correct) {
    return 'You chose $yours, but the correct answer is $correct.';
  }

  @override
  String unattemptedNote(String correct) {
    return 'You skipped this question. The correct answer is $correct.';
  }

  @override
  String get explanationTitle => 'Explanation';

  @override
  String get stepByStep => 'Step-by-step Solution';

  @override
  String get formulaTitle => 'Formula';

  @override
  String get conceptTitle => 'Short Concept';

  @override
  String get tipTitle => 'Learning Tip';

  @override
  String stepLabel(int n) {
    return 'Step $n';
  }

  @override
  String get noReviewItems => 'No questions in this filter.';

  @override
  String optionCorrectLabel(String letter, String text) {
    return 'Option $letter, correct answer: $text';
  }

  @override
  String optionWrongLabel(String letter, String text) {
    return 'Option $letter, your wrong answer: $text';
  }

  @override
  String get noWrongToRetry => 'No wrong answers to retry. Great job!';

  @override
  String get savingPractice => 'Saving…';

  @override
  String get practiceSaved => 'Saved to My Practice';

  @override
  String get saveSuccess =>
      'Practice saved with all questions, answers, explanations and your scorecard.';

  @override
  String get saveFailed =>
      'Could not save your practice. Check your connection and try again.';

  @override
  String get mySavedPractice => 'My Saved Practice';

  @override
  String get viewAction => 'View';

  @override
  String get savedEmptyTitle => 'Your Library is empty';

  @override
  String get savedEmptyBody =>
      'After a test, tap Save Practice on the scorecard to keep it here for revision.';

  @override
  String savedOn(String date) {
    return 'Saved $date';
  }

  @override
  String questionsShort(int count) {
    return '$count Qs';
  }

  @override
  String get reviewPractice => 'Review';

  @override
  String get practiceAgain => 'Practice Again';

  @override
  String get retryWrongShort => 'Retry Wrong';

  @override
  String get deletePractice => 'Delete';

  @override
  String get deletePracticeTitle => 'Delete this practice?';

  @override
  String get deletePracticeBody =>
      'This practice set, its attempt history, bookmarks and notes will be permanently removed.';

  @override
  String get practiceDeleted => 'Practice deleted.';

  @override
  String get deleteFailed =>
      'Could not delete. Check your connection and try again.';

  @override
  String get scoreLabel => 'Score';

  @override
  String get moreActions => 'More actions';

  @override
  String accuracyChartLabel(String percent) {
    return 'Accuracy $percent';
  }

  @override
  String optionLabel(String letter, String text) {
    return 'Option $letter: $text';
  }

  @override
  String get orUpper => 'OR';

  @override
  String get myLibrary => 'My Learning Library';

  @override
  String get libraryStatSets => 'Practice sets';

  @override
  String get libraryStatQuestions => 'Questions';

  @override
  String get libraryStatNotes => 'Notes';

  @override
  String get libraryCategories => 'Your libraries';

  @override
  String librarySetsCount(int count) {
    String _temp0 = intl.Intl.pluralLogic(
      count,
      locale: localeName,
      other: '$count sets',
      one: '1 set',
      zero: 'No sets yet',
    );
    return '$_temp0';
  }

  @override
  String get recentPracticeSets => 'Recently generated';

  @override
  String get libraryEmptyTitle => 'Your Library is empty';

  @override
  String get libraryEmptyBody =>
      'Every practice set you generate is saved here automatically, with its questions, answers and explanations.';

  @override
  String categoryLibraryTitle(String category) {
    return '$category Library';
  }

  @override
  String categoryEmptyTitle(String category) {
    return 'No $category practice yet';
  }

  @override
  String get categoryEmptyBody =>
      'Generate a practice set for an exam in this category and it will appear here.';

  @override
  String get noMatchingSets => 'No practice sets match these filters';

  @override
  String get clearFilters => 'Clear filters';

  @override
  String get searchSetsHint => 'Search exam, subject or topic';

  @override
  String get filterExam => 'Exam';

  @override
  String get filterSubject => 'Subject';

  @override
  String get filterTopic => 'Topic';

  @override
  String get filterDifficulty => 'Difficulty';

  @override
  String get filterLanguage => 'Language';

  @override
  String get filterDate => 'Date';

  @override
  String get filterAny => 'All';

  @override
  String get sortLatest => 'Latest first';

  @override
  String get sortOldest => 'Oldest first';

  @override
  String get dateLast7 => 'Last 7 days';

  @override
  String get dateLast30 => 'Last 30 days';

  @override
  String get dateCustom => 'Choose dates…';

  @override
  String get dateAny => 'Any time';

  @override
  String get notAttempted => 'Not attempted';

  @override
  String attemptsCount(int count) {
    String _temp0 = intl.Intl.pluralLogic(
      count,
      locale: localeName,
      other: '$count attempts',
      one: '1 attempt',
    );
    return '$_temp0';
  }

  @override
  String get latestScore => 'Latest score';

  @override
  String get viewHistory => 'History';

  @override
  String get attemptFirstToReview =>
      'Attempt this set first — answers and explanations unlock after you submit.';

  @override
  String get loadMore => 'Load more';

  @override
  String get savedToLibrary => 'Saved to your Library automatically';

  @override
  String get openLibrary => 'Open Library';

  @override
  String get openingPractice => 'Opening practice…';

  @override
  String get aiStudyNotes => 'AI Study Notes';

  @override
  String get aiStudyNotesSub => 'Detailed Notes with Examples';

  @override
  String get notesChooseCategory => 'Choose a category';

  @override
  String get notesChooseCategoryBody =>
      'Pick your exam category, then an exam and a topic to study.';

  @override
  String get notesChooseTopic => 'Choose a topic';

  @override
  String notesChooseTopicBody(String exam) {
    return 'Pick one topic from the $exam syllabus to create notes.';
  }

  @override
  String get createNotesTitle => 'Create Notes';

  @override
  String get notesExam => 'Exam';

  @override
  String get notesSubject => 'Subject';

  @override
  String get notesTopic => 'Topic';

  @override
  String get notesLevel => 'Explanation level';

  @override
  String get noteLevelBasic => 'Basic';

  @override
  String get noteLevelExam => 'Exam Standard';

  @override
  String get noteLevelAdvanced => 'Advanced';

  @override
  String get notesSections => 'Include in your notes';

  @override
  String get notesSectionsReset => 'Reset';

  @override
  String get secExplanation => 'Detailed concept explanation';

  @override
  String get secDefinitions => 'Definitions';

  @override
  String get secExamples => 'Real-life examples';

  @override
  String get secStepByStep => 'Step-by-step explanations';

  @override
  String get secDiagrams => 'Diagrams & flowcharts';

  @override
  String get secGraphs => 'Graphs (where useful)';

  @override
  String get secFormulas => 'Formulas & tables';

  @override
  String get secTips => 'Exam tips & tricks';

  @override
  String get secMistakes => 'Common mistakes';

  @override
  String get secKeyPoints => 'Important exam points';

  @override
  String get secRevision => 'Quick revision notes';

  @override
  String get secMcqs => 'Topic MCQs with explanations';

  @override
  String get notesPickOneSection => 'Select at least one section.';

  @override
  String get generateNotes => 'Generate Complete Notes';

  @override
  String get generatingNotes =>
      'Writing your notes… this can take up to a minute.';

  @override
  String get notesFailed => 'Notes could not be generated. Nothing was saved.';

  @override
  String get notesSaved => 'Saved to your Library';

  @override
  String get notesContents => 'Contents';

  @override
  String get nOverview => 'Topic Overview';

  @override
  String get nDetailed => 'Detailed Explanation';

  @override
  String get nConcepts => 'Important Concepts';

  @override
  String get nExamples => 'Examples';

  @override
  String get nDiagrams => 'Diagrams, Flowcharts & Graphs';

  @override
  String get nFormulas => 'Formulas & Tables';

  @override
  String get nTips => 'Exam Tips & Tricks';

  @override
  String get nMistakes => 'Common Mistakes';

  @override
  String get nKeyPoints => 'Important Exam Points';

  @override
  String get nRevision => 'Quick Revision';

  @override
  String get nMcqs => 'Important Questions & MCQs';

  @override
  String get nNext => 'What to Study Next';

  @override
  String noteStep(int n) {
    return 'Step $n';
  }

  @override
  String noteAnswer(String answer) {
    return 'Answer: $answer';
  }

  @override
  String get noteShowAnswer => 'Show answer';

  @override
  String get noteHideAnswer => 'Hide answer';

  @override
  String get noteNotFound => 'This note could not be opened.';

  @override
  String get noteExpandAll => 'Expand all';

  @override
  String get noteCollapseAll => 'Collapse all';

  @override
  String get myPracticeSets => 'My Practice Sets';

  @override
  String get myStudyNotes => 'My Study Notes';

  @override
  String notesLibraryTitle(String category) {
    return '$category Notes';
  }

  @override
  String notesCount(int count) {
    String _temp0 = intl.Intl.pluralLogic(
      count,
      locale: localeName,
      other: '$count notes',
      one: '1 note',
      zero: 'No notes yet',
    );
    return '$_temp0';
  }

  @override
  String get searchNotesHint => 'Search by topic, subject or exam';

  @override
  String notesEmptyTitle(String category) {
    return 'No $category notes yet';
  }

  @override
  String get notesEmptyBody =>
      'Create AI Study Notes for any topic and they are saved here automatically.';

  @override
  String get noMatchingNotes => 'No notes match these filters';

  @override
  String get createNotesCta => 'Create notes';

  @override
  String noteCreatedOn(String date) {
    return 'Created $date';
  }

  @override
  String get noteBookmark => 'Bookmark';

  @override
  String get noteRemoveBookmark => 'Remove bookmark';

  @override
  String get noteBookmarked => 'Note bookmarked';

  @override
  String get noteUnbookmarked => 'Bookmark removed';

  @override
  String get noteMoreActions => 'More actions';

  @override
  String get personalNote => 'Personal note';

  @override
  String get personalNoteHint => 'Write your own points, shortcuts or doubts…';

  @override
  String get personalNoteAdd => 'Add personal note';

  @override
  String get personalNoteEdit => 'Edit';

  @override
  String get personalNoteSaved => 'Personal note saved';

  @override
  String get noteSave => 'Save';

  @override
  String get noteDelete => 'Delete note';

  @override
  String get noteDeleteTitle => 'Delete this note?';

  @override
  String get noteDeleteBody =>
      'This note and your personal note on it will be permanently removed.';

  @override
  String get noteDeleted => 'Note deleted';

  @override
  String get quickRevision => 'Quick revision';

  @override
  String get flashcards => 'Flashcards';

  @override
  String get flashcardTapToFlip => 'Tap the card to see the answer';

  @override
  String flashcardCount(int n, int total) {
    return '$n / $total';
  }

  @override
  String get flashcardPrev => 'Previous';

  @override
  String get flashcardNext => 'Next';

  @override
  String get noFlashcards =>
      'This note has no concepts or formulas to turn into flashcards.';

  @override
  String get noRevision => 'This note has no revision points.';

  @override
  String get notesViewAll => 'All';

  @override
  String get notesViewBookmarked => 'Bookmarked';

  @override
  String get notesViewPersonal => 'Personal notes';

  @override
  String get noBookmarkedNotes => 'No bookmarked notes here yet';

  @override
  String get noBookmarkedNotesBody =>
      'Tap the bookmark icon on a note to keep it here.';

  @override
  String get noPersonalNotes => 'No personal notes here yet';

  @override
  String get noPersonalNotesBody =>
      'Open a note and add your own points — they will appear here.';

  @override
  String get historyTitle => 'Practice history';

  @override
  String get historyEmpty =>
      'No attempts yet. Practise this set to build its history.';

  @override
  String historyAttempt(int n) {
    return 'Attempt $n';
  }

  @override
  String historyLine(String score, String max, String percent) {
    return 'Score $score/$max · Accuracy $percent';
  }

  @override
  String get learningPath => 'Learning path';

  @override
  String get openLearningPath => 'Learning path';

  @override
  String learningPathProgress(int done, int total) {
    return '$done of $total topics completed';
  }

  @override
  String learningTopicPosition(int n, int total) {
    return 'Topic $n of $total';
  }

  @override
  String get markCompleted => 'Mark as completed';

  @override
  String get markedCompleted => 'Marked as completed';

  @override
  String get markedNotCompleted => 'Marked as not completed';

  @override
  String get continueNextTopic => 'Continue to Next Topic';

  @override
  String get statusCompleted => 'Completed';

  @override
  String get statusCurrent => 'Current';

  @override
  String get statusUpcoming => 'Upcoming';

  @override
  String get notesReady => 'Notes ready';

  @override
  String get allTopicsCompleted => 'All topics completed — great work!';

  @override
  String get nextTopicHint => 'Tap a topic to create its notes';

  @override
  String get errorAiQuota =>
      'Today\'s AI limit has been reached. Your selection is kept — please try again later.';

  @override
  String get sampleContentLabel =>
      'Development sample — placeholder content. Not AI-generated, not verified study material.';

  @override
  String get outlineDraft => 'Draft outline — under review';

  @override
  String outlineProgress(int done, int total) {
    return '$done of $total sections completed';
  }

  @override
  String get outlineContinue => 'Continue';

  @override
  String get outlineCoverageComplete => 'All sections completed';

  @override
  String get learningModeQuick => 'Quick revision';

  @override
  String get learningModeDetailed => 'Detailed';

  @override
  String get learningModeComplete => 'Complete prep';

  @override
  String get sectionStatePending => 'Not started';

  @override
  String get sectionStateGenerated => 'Ready to read';

  @override
  String get sectionStateCompleted => 'Completed';

  @override
  String get sectionStateFailed => 'Could not load — tap to retry';

  @override
  String get sectionRecommended => 'Recommended';

  @override
  String get sectionAiSuggested => 'AI-suggested';

  @override
  String get sectionOftenTested => 'Often tested';

  @override
  String get sectionPreparing => 'Preparing this section…';

  @override
  String get sectionMarkComplete => 'Mark complete';

  @override
  String get sectionMarkedComplete => 'Completed';

  @override
  String get sectionPrevious => 'Previous';

  @override
  String get sectionNext => 'Next';

  @override
  String sectionOf(int index, int total) {
    return 'Section $index of $total';
  }

  @override
  String get limitDailyAiTitle => 'Today\'s AI set is used';

  @override
  String limitDailyAiBody(int max) {
    return 'Your plan includes $max AI-generated practice set(s) per day. You can still practise from the Question Bank, or go Premium for more AI sets.';
  }

  @override
  String get limitAiNotInPlanTitle => 'AI questions are a Premium feature';

  @override
  String get limitAiNotInPlanBody =>
      'Your plan uses the Question Bank. Go Premium for freshly generated AI questions.';

  @override
  String get planBadgeFree => 'FREE';

  @override
  String get planBadgePro => 'PREMIUM';

  @override
  String get practiceTypeTitle => 'Practice type';

  @override
  String get practiceTypeQuick => 'Quick Practice';

  @override
  String get practiceTypeQuickHint =>
      'Mixed questions across this exam\'s subjects';

  @override
  String get practiceTypeTopics => 'Topic-wise';

  @override
  String get practiceTypeTopicsHint => 'Choose subjects and topics';

  @override
  String get questionSourceTitle => 'Question source';

  @override
  String get sourceBank => 'Question Bank';

  @override
  String get sourceBankHint => 'Stored practice questions';

  @override
  String get sourceAi => 'AI-Generated';

  @override
  String get sourceAiHint => 'Fresh questions for you';

  @override
  String get sourceAiNote =>
      'AI-generated practice questions — not previous-year papers.';

  @override
  String usageSetsLeft(int left, int total) {
    return '$left of $total practice sets left today';
  }

  @override
  String usageQuestionsLeft(int left) {
    return '$left questions left today (fair use)';
  }

  @override
  String aiCreditsLeft(int left) {
    return 'AI sets left today: $left';
  }

  @override
  String get aiCreditsIncluded => 'AI sets included';

  @override
  String startPracticeCount(int count) {
    return 'Start Practice – $count Questions';
  }

  @override
  String generateAiCount(int count) {
    return 'Generate AI Questions – $count Questions';
  }

  @override
  String get searchTopics => 'Search topics';

  @override
  String get noTopicsMatch => 'No topics match your search';

  @override
  String get customCount => 'Custom';

  @override
  String get customCountTitle => 'Number of questions';

  @override
  String customCountHint(int max) {
    return 'Between 1 and $max';
  }

  @override
  String get apply => 'Apply';

  @override
  String get bankInsufficientTitle => 'Not enough stored questions';

  @override
  String bankInsufficientBody(int available, int requested) {
    return 'Only $available stored questions match your selection. You asked for $requested.';
  }

  @override
  String get bankNoneBody => 'No stored questions match your selection yet.';

  @override
  String bankUseAvailable(int available) {
    return 'Practise $available questions';
  }

  @override
  String get bankUseAi => 'Use AI-generated questions';

  @override
  String get changeSelection => 'Change selection';

  @override
  String lastPracticeDetails(int count, String level) {
    return '$count questions · $level';
  }

  @override
  String get questionsLabel => 'Questions';

  @override
  String get aiQuestionsBadge => 'AI-generated';

  @override
  String get bankQuestionsBadge => 'Question Bank';

  @override
  String get nObjectives => 'Learning Objectives';

  @override
  String get nTimeline => 'Timeline';

  @override
  String get nSql => 'SQL Examples';

  @override
  String get nSqlOutput => 'Expected output';

  @override
  String get nDerivations => 'Derivations';

  @override
  String get nKeyFacts => 'Important Facts';

  @override
  String get nPractice => 'Practice Exercises';

  @override
  String get nRelated => 'Related Concepts';

  @override
  String get nFurther => 'Further learning';

  @override
  String get showAnswer => 'Show answer';

  @override
  String get treeNextRecommended => 'Next recommended';

  @override
  String treeSectionsProgress(int done, int total) {
    return '$done of $total sections studied';
  }

  @override
  String treeContentReady(int ready, int total) {
    return 'Content ready: $ready of $total';
  }

  @override
  String get contentReady => 'Content ready';

  @override
  String get contentNotGenerated => 'Not prepared yet';

  @override
  String get contentGenerating => 'Being prepared';

  @override
  String get contentIncomplete => 'Incomplete — retry';

  @override
  String get contentFailed => 'Could not be prepared';

  @override
  String get progressStudied => 'Studied';

  @override
  String outlineContentCoverage(int ready, int total) {
    return 'Content coverage: $ready of $total sections ready';
  }

  @override
  String outlineYourProgress(int done, int total) {
    return 'Your progress: $done of $total sections studied';
  }

  @override
  String get sectionGeneratingTitle => 'This section is being prepared';

  @override
  String get sectionGeneratingBody =>
      'It is being prepared right now. Check again in a few seconds.';

  @override
  String get checkAgain => 'Check again';

  @override
  String get errorContentIncomplete =>
      'This section could not be completed to our quality standard yet. Nothing was saved — please try again.';

  @override
  String sectionMissingList(String items) {
    return 'Still missing: $items';
  }

  @override
  String get statusAiChecked => 'AI-checked · not human-reviewed';

  @override
  String get statusReviewed => 'Reviewed by an expert';

  @override
  String get statusUnderReview => 'Preview — awaiting review';

  @override
  String get statusFactsUnverified => 'Facts not independently verified';

  @override
  String get statusStructureOnly =>
      'Checked for structure only (no coverage list yet)';

  @override
  String get draftLabel => 'Draft';

  @override
  String get recContinue => 'Continue where you left off';

  @override
  String get recRevise => 'Revise these topics';

  @override
  String recAccuracy(int pct, int attempted) {
    return '$pct% accuracy in practice ($attempted questions)';
  }

  @override
  String get recStudyFirst => 'Study the notes';

  @override
  String get recReviseNotes => 'Revise the notes';

  @override
  String progressTopicsDone(int done, int total) {
    return '$done of $total topics completed';
  }

  @override
  String prepTitle(String category) {
    return '$category Preparation';
  }

  @override
  String get stepExam => 'Examination';

  @override
  String get chooseSubjectFirst => 'Choose a subject to see its topics';

  @override
  String get clearTopics => 'Clear';

  @override
  String showAllTopics(int count) {
    return 'Show all ($count)';
  }

  @override
  String get showFewer => 'Show fewer';

  @override
  String get moreQuestionsPremium =>
      '20, 30 and 40 questions per set are available with Premium.';

  @override
  String get conceptSearchHint => 'Search chapters and concepts';

  @override
  String get clearSearch => 'Clear search';

  @override
  String get conceptNoMatch => 'No chapter or concept matches your search.';

  @override
  String get expand => 'Expand';

  @override
  String get collapse => 'Collapse';

  @override
  String get stepConcepts => 'Chapters & concepts';

  @override
  String conceptsSelected(int count) {
    String _temp0 = intl.Intl.pluralLogic(
      count,
      locale: localeName,
      other: '$count concepts',
      one: '1 concept',
    );
    return '$_temp0';
  }

  @override
  String get selectConceptHint =>
      'Open a chapter and select one final-level concept';

  @override
  String get notesExactConcept => 'Choose an exact concept';

  @override
  String get notesExactConceptBody =>
      'Notes for one chapter, topic or concept of Railway Mathematics';

  @override
  String get notesConceptPickerTitle => 'Mathematics concepts';

  @override
  String get syllabusUnverifiedNote =>
      'Syllabus built from exam-preparation sources; official verification pending.';

  @override
  String get summaryAll => 'all';

  @override
  String summaryMore(int count) {
    return '+$count more';
  }

  @override
  String get chapterIndexMissingTitle => 'No chapter index for this topic yet';

  @override
  String get chapterIndexMissingBody =>
      'AI can build one: the topic split into parts, from basic to advanced. A reviewer checks it before you start learning.';

  @override
  String get chapterIndexBuild => 'Build chapter index';

  @override
  String get chapterIndexPendingTitle => 'Chapter index waiting for review';

  @override
  String get chapterIndexPendingBody =>
      'It opens here as soon as a reviewer approves it. Please check back later.';

  @override
  String get outlineAiReviewed => 'AI-built index · reviewed';

  @override
  String get outlineRevisionPlan => 'Final revision plan';

  @override
  String get notesStepCategory => 'Exam category';

  @override
  String get notesStepTopic => 'Topic';

  @override
  String get notesTopicHint =>
      'Open a chapter and topic, then select ONE final-level subtopic. Chapters and topics only open and close.';

  @override
  String get notesSelectedSubtopic => 'Selected subtopic';

  @override
  String get revisionChooseUnit => 'choose one unit';

  @override
  String get notesNoTreeHint => 'Select one topic.';

  @override
  String get notesLanguageLabel => 'Notes language';

  @override
  String get topicSummaryTitle => 'Topic overview';

  @override
  String get topicSummaryCovers => 'What this topic covers';

  @override
  String get topicSummarySubtopics => 'Subtopics included';

  @override
  String get topicSummaryConcepts => 'Important concepts';

  @override
  String get topicSummaryDefinitions => 'Important definitions';

  @override
  String get topicSummaryFormulas => 'Formulas';

  @override
  String get topicSummaryPrinciples => 'Principles and laws';

  @override
  String get topicSummaryExamFocus => 'Exam-oriented areas';

  @override
  String get topicSummaryUnavailable =>
      'The overview could not be loaded. You can still generate the notes.';

  @override
  String get generateCompleteNotes => 'Generate complete notes';

  @override
  String get notesSelectTopicFirst =>
      'Select one final-level subtopic to generate notes';

  @override
  String genElapsed(String time) {
    return '$time elapsed';
  }

  @override
  String get genLeaveHint =>
      'You can leave this screen. When the notes are ready they are saved in your Library.';

  @override
  String get genFailedTitle => 'Notes were not generated';

  @override
  String get genNothingSaved =>
      'Nothing was saved and nothing was counted. Your selection is kept.';

  @override
  String get errorAiOverloaded =>
      'The AI model is overloaded right now (high demand). Please try again in a minute.';

  @override
  String get errorAiTimeout =>
      'The AI took too long to answer. Please try again.';

  @override
  String get errorAiTruncated =>
      'The AI answer was cut off before it finished, so it was not saved. Please try again.';

  @override
  String get errorAiIncomplete =>
      'The AI notes did not cover the whole topic, so they were not saved. Please try again.';

  @override
  String get errorAiNetwork =>
      'The server could not reach the AI service. Please try again.';

  @override
  String get errorAiNotConfigured =>
      'AI Study Notes are not available on this server yet.';

  @override
  String get errorAiAuthFailed =>
      'AI service authentication failed. This is a server setup problem — please contact the administrator. Trying again will not help.';

  @override
  String get errorAiBadRequest =>
      'The AI service rejected this request. Nothing was saved. Please contact support if it keeps happening.';

  @override
  String get errorAiModelMissing =>
      'The AI model set on the server is not available. Please contact the administrator.';

  @override
  String get errorAiProvider =>
      'The AI service had a temporary internal error. Nothing was saved — please try again in a minute.';

  @override
  String get errorAiGateway =>
      'The AI service could not be reached in time (gateway error). This is temporary — nothing was saved, please try again.';

  @override
  String get errorAiInterrupted =>
      'The AI stopped in the middle of writing. The incomplete notes were not saved — please try again.';

  @override
  String get errorAiDeclined =>
      'The AI declined to write about this request. Trying the same topic again will not help — please choose another topic.';

  @override
  String get errorAiInvalid =>
      'The AI returned an invalid response. The incomplete content was not saved or marked as completed — please try again.';

  @override
  String get errorAiEmpty =>
      'The AI returned an empty response. Nothing was saved — please try again.';

  @override
  String get errorNotesSaveFailed =>
      'Your notes were generated, but saving them failed. Tap Retry to save them — no new AI generation is needed.';

  @override
  String get errorNotesSaveFailedLost =>
      'Your notes were generated, but saving them failed, so they could not be kept. Please try again.';

  @override
  String get errorStreamTimeout =>
      'This is taking much longer than expected, so the app stopped waiting. If the notes finish on the server they will be in your Library — tap Retry to check.';

  @override
  String get errorBadStreamEvent =>
      'The server sent an update the app could not read. Nothing on screen was saved — please try again.';

  @override
  String get errorStreamDropped =>
      'Connection interrupted. The server keeps writing your notes and saves them — tap Retry to continue. Nothing is generated twice.';

  @override
  String get errorFallbackTried => 'A backup AI model was also tried.';

  @override
  String get genStageChecking => 'Checking your saved notes…';

  @override
  String get genStageStarting =>
      'Starting… the first lines appear in a few seconds.';

  @override
  String genStageWriting(int count) {
    return 'Writing your notes · $count parts so far';
  }

  @override
  String get genStageJoined =>
      'This topic is already being written; showing it as it arrives.';

  @override
  String get genStageSaving => 'Saving to your Library…';

  @override
  String get genPartialKept =>
      'The notes written so far are shown. Retry continues without starting again.';

  @override
  String get genLiveTitle => 'Writing notes';

  @override
  String get notesSelectionTitle => 'Your selection';

  @override
  String notesSelTopics(int n) {
    return 'Topics: $n';
  }

  @override
  String notesSelSubtopics(int n) {
    return 'Subtopics: $n';
  }

  @override
  String notesSelMicro(int n) {
    return 'Micro-topics: $n';
  }

  @override
  String get notesSelClear => 'Clear selection';

  @override
  String notesSelTooMany(int max) {
    return 'Select up to $max at a time: each one is a separate set of notes.';
  }

  @override
  String notesGenerateForN(int n) {
    return 'Generate notes for $n topics';
  }

  @override
  String notesBatchProgress(int done, int total) {
    return 'Generating $done of $total…';
  }

  @override
  String notesBatchRetry(int n) {
    return 'Retry failed ($n)';
  }

  @override
  String get notesBatchAllDone => 'Notes for all selected topics are saved';

  @override
  String get notesBatchOpen => 'Open';

  @override
  String get noteStatusGenerated => 'Generated';

  @override
  String get noteStatusGenerating => 'Generating';

  @override
  String get noteStatusFailed => 'Failed';

  @override
  String get noteStatusNotGenerated => 'Not generated';

  @override
  String notesProgressCount(int done, int total) {
    return '$done / $total generated';
  }

  @override
  String get setDateLabel => 'Date';

  @override
  String get setScoreLabel => 'Score';

  @override
  String scoreWithAttempts(String score, String max, int count) {
    String _temp0 = intl.Intl.pluralLogic(
      count,
      locale: localeName,
      other: '$count Attempts',
      one: '1 Attempt',
    );
    return '$score/$max ($_temp0)';
  }

  @override
  String get paletteMarked => 'Marked for Review';

  @override
  String get paletteNotVisited => 'Not Visited';

  @override
  String paletteSummary(int answered, int total, int marked) {
    return '$answered/$total answered · $marked marked';
  }

  @override
  String get markForReview => 'Mark for Review';

  @override
  String get unmarkReview => 'Unmark';

  @override
  String get reportQuestion => 'Report question';

  @override
  String get reportSent => 'Thanks — this question was sent for review.';

  @override
  String get reportWrongAnswer => 'The answer seems wrong';

  @override
  String get reportUnclear => 'The question is unclear';

  @override
  String get reportWrongLanguage => 'Wrong language';

  @override
  String get reportWrongTopic => 'Not from this chapter';

  @override
  String get reportDuplicate => 'Repeated question';

  @override
  String get reportOther => 'Something else';

  @override
  String get subjectWisePerformance => 'Subject-wise performance';

  @override
  String subjectStatLine(
    int correct,
    int incorrect,
    int skipped,
    int accuracy,
  ) {
    return '$correct correct · $incorrect wrong · $skipped skipped · $accuracy% accuracy';
  }

  @override
  String get mockExam => 'Examination';

  @override
  String get mockLanguage => 'Language';

  @override
  String get mockFullLength => 'Full-Length Mock Test';

  @override
  String get mockFullLengthSub =>
      'The complete exam, as per the official pattern';

  @override
  String get mockSubjectWise => 'Subject-Wise Test';

  @override
  String get mockSubjectWiseSub => 'All chapters of one subject';

  @override
  String get mockChapterWise => 'Chapter-Wise Test';

  @override
  String get mockChapterWiseSub => 'Focus on one chapter';

  @override
  String get mockCustom => 'Custom Test';

  @override
  String get mockCustomSub => 'Choose subjects, chapters, questions and time';

  @override
  String mockAvailable(int count) {
    return '$count approved questions available';
  }

  @override
  String mockPatternLine(int questions, int minutes, String marks) {
    return '$questions questions · $minutes min · $marks marks';
  }

  @override
  String mockSectionLine(int questions, int available) {
    return '$questions Q · $available available';
  }

  @override
  String mockMarking(String marks, String negative) {
    return '+$marks / −$negative per question';
  }

  @override
  String get mockPatternUnverified =>
      'The official pattern for this exam is under verification, so this full-length test is not available yet.';

  @override
  String get mockPatternUnmapped =>
      'Part of this exam pattern (for example a branch paper) is not in the syllabus yet, so the full-length test is off.';

  @override
  String get mockNoPattern =>
      'No official pattern is set up for this exam yet. Use subject-wise, chapter-wise or custom tests.';

  @override
  String get mockPatternNotReady =>
      'Some sections do not have enough approved questions yet. A full-length test is never started with fewer questions.';

  @override
  String get mockStartTest => 'Start Test';

  @override
  String get mockStarting => 'Preparing your test…';

  @override
  String get mockResumeTitle => 'Unfinished mock test';

  @override
  String get mockResumeBody =>
      'Continue where you left off. Your answers were saved.';

  @override
  String get mockResume => 'Resume';

  @override
  String get mockRecent => 'Recent mock tests';

  @override
  String get mockHistory => 'Test history';

  @override
  String get mockRetake => 'Retake';

  @override
  String get mockNotAttempted => 'Not attempted';

  @override
  String mockScore(String score, String max) {
    return 'Score $score/$max';
  }

  @override
  String get mockSelectSubject => 'Select subject';

  @override
  String get mockSelectSubjects => 'Select subjects';

  @override
  String get mockSelectChapter => 'Select chapter';

  @override
  String get mockSelectChaptersOptional =>
      'Chapters (optional — leave empty for whole subjects)';

  @override
  String get mockMixed => 'Mixed';

  @override
  String get mockQuestionCount => 'Number of questions';

  @override
  String get mockDuration => 'Duration';

  @override
  String mockMinutes(int minutes) {
    return '$minutes min';
  }

  @override
  String mockSelectionAvailable(int count) {
    return '$count approved questions match';
  }

  @override
  String get mockInsufficientTitle => 'Not enough questions';

  @override
  String mockInsufficientBody(int available, int requested) {
    return 'Only $available approved questions match your selection (you asked for $requested). The shared bank grows as students generate questions that pass review.';
  }

  @override
  String mockStartWith(int count) {
    return 'Start with $count questions';
  }

  @override
  String get mockTryOther => 'Choose another test';

  @override
  String get mockNoQuestionsYet =>
      'No approved questions for this exam in this language yet. Generate practice questions first — good questions join the shared bank after review.';

  @override
  String get mockGeneratePractice => 'Generate practice questions';

  @override
  String get mockFullConfirmTitle => 'Start full-length test?';

  @override
  String mockFullConfirmBody(int questions, int minutes) {
    return '$questions questions, $minutes minutes. The timer starts now and the test submits automatically when time is up.';
  }

  @override
  String mockPatternSource(String note) {
    return 'Source: $note';
  }

  @override
  String get mockCancel => 'Cancel';

  @override
  String get navRevision => 'Revision';

  @override
  String get mockMarkingUnverified =>
      'The section pattern is official, but the marking scheme has not been verified from the notification yet, so the full-length test is off. Subject-wise, chapter-wise and custom tests are available.';

  @override
  String get revisionSearchHint => 'Search chapters and revision content';

  @override
  String get revisionNoSyllabus =>
      'No syllabus is available for this exam yet.';

  @override
  String get revisionRecent => 'Recently viewed';

  @override
  String get revisionBookmarked => 'Bookmarked';

  @override
  String get revisionAll => 'All';

  @override
  String get revisionSubjects => 'Subjects';

  @override
  String revisionProgress(int revised, int total) {
    return '$revised/$total chapters revised';
  }

  @override
  String get revisionRevised => 'Revised';

  @override
  String get revisionReady => 'Ready to read';

  @override
  String get revisionNotReadyShort => 'Prepare on first open';

  @override
  String get revisionNoResults => 'Nothing found. Try another word.';

  @override
  String get revisionLibraryEmpty =>
      'No revision chapters yet. Open any chapter in Quick Revision and it appears here.';

  @override
  String get revisionBookmark => 'Bookmark chapter';

  @override
  String get revisionRemoveBookmark => 'Remove bookmark';

  @override
  String get revisionNotReadyTitle =>
      'Revision for this chapter is not ready yet';

  @override
  String get revisionNotReadyBody =>
      'Prepare it now: it is written for this chapter and subject, checked automatically, and then shared with every student — next time it opens instantly.';

  @override
  String get revisionNotPublished =>
      'The revision could not be prepared completely, so nothing was published. Please try again.';

  @override
  String get revisionPrepare => 'Prepare revision';

  @override
  String get revisionPreparing => 'Preparing your revision…';

  @override
  String get revisionPreparingHint =>
      'Writing and checking formulas, examples and key points. This can take a minute.';

  @override
  String get revisionReviewed => 'Reviewed';

  @override
  String get revisionAutoChecked => 'Automatically checked';

  @override
  String get revisionMarkRevised => 'Mark chapter as revised';

  @override
  String get revisionRevisedDone => 'Revised — tap to undo';

  @override
  String revisionLibraryTitle(String category) {
    return '$category Quick Revision';
  }

  @override
  String revisionCount(int count) {
    String _temp0 = intl.Intl.pluralLogic(
      count,
      locale: localeName,
      other: '$count chapters',
      one: '1 chapter',
      zero: 'No chapters',
    );
    return '$_temp0';
  }

  @override
  String get revOverview => 'Chapter overview';

  @override
  String get revDefinitions => 'Important definitions';

  @override
  String get revConcepts => 'Key concepts and rules';

  @override
  String get revRules => 'Grammar rules';

  @override
  String get revFormulas => 'Important formulas';

  @override
  String get revReactions => 'Important reactions';

  @override
  String get revSolvedExamples => 'Solved examples';

  @override
  String get revDifferences => 'Important differences';

  @override
  String get revDiagram => 'Labelled diagram';

  @override
  String get revImportantFacts => 'Important facts';

  @override
  String get revVocabulary => 'Vocabulary';

  @override
  String get revTricks => 'Tricks and shortcuts';

  @override
  String get revConfusions => 'Commonly confused';

  @override
  String get revMistakes => 'Common mistakes';

  @override
  String get revExamPoints => 'Exam-oriented points';

  @override
  String get revLastMinute => 'Last-minute revision';

  @override
  String get revQuiz => 'Rapid revision quiz';

  @override
  String revQuizScore(int correct, int answered) {
    return '$correct of $answered correct';
  }

  @override
  String get revisionOutdated =>
      'This revision was prepared in an older format. You can keep reading it or get the updated version.';

  @override
  String get revisionUpdateFormat => 'Get updated version';

  @override
  String get revisionUpdating => 'Preparing the updated version…';

  @override
  String revAsOf(String date) {
    return 'Time-sensitive facts as of $date';
  }

  @override
  String get revCorrectExample => 'Correct';

  @override
  String get revIncorrectExample => 'Incorrect';

  @override
  String get revMeaning => 'Meaning';

  @override
  String get revSymbols => 'Symbols';

  @override
  String get revConditions => 'Conditions';

  @override
  String get revExample => 'Example';

  @override
  String get revAnswer => 'Answer';

  @override
  String get revShortcut => 'Shortcut';

  @override
  String get learnSubtitle =>
      'Learn with instant feedback. Questions you have not seen come first.';

  @override
  String get learnStage => 'Exam stage';

  @override
  String get learnAllStages => 'All levels';

  @override
  String get learnMode => 'Practice mode';

  @override
  String get learnModeChapter => 'Chapter-wise';

  @override
  String get learnModeSubject => 'Subject-wise';

  @override
  String get learnModeMixed => 'Mixed';

  @override
  String get learnModeWeak => 'Weak topics';

  @override
  String get learnModeWrong => 'Wrong questions';

  @override
  String get learnModeBookmarked => 'Bookmarked';

  @override
  String get learnSubject => 'Subject';

  @override
  String get learnChapter => 'Chapter';

  @override
  String get learnAllSubjects => 'All subjects';

  @override
  String get learnDifficulty => 'Difficulty';

  @override
  String get learnEasy => 'Easy';

  @override
  String get learnIntermediate => 'Intermediate';

  @override
  String get learnAdvanced => 'Advanced';

  @override
  String get learnMixed => 'Mixed';

  @override
  String get learnCount => 'Number of questions';

  @override
  String learnAvailable(int count) {
    return '$count approved questions';
  }

  @override
  String get learnStart => 'Start practice';

  @override
  String get learnExhaustedTitle => 'No new questions left';

  @override
  String get learnExhaustedBody =>
      'You have attempted every stored question for this selection. You can revise questions you attempted before, or choose another topic.';

  @override
  String get learnRevise => 'Revise earlier questions';

  @override
  String get learnOtherTopic => 'Choose another topic';

  @override
  String learnNoWeak(int count) {
    return 'No weak topics yet. A topic counts as weak only after at least $count attempts with low accuracy.';
  }

  @override
  String get learnEmptyWrong => 'No wrong answers to revise yet.';

  @override
  String get learnEmptyBookmarked => 'No bookmarked questions yet.';

  @override
  String get learnBankEmpty =>
      'No approved questions for this selection yet. Try another chapter, level or language.';

  @override
  String learnShortBy(int count) {
    return 'Only $count new questions were available, so this set is shorter.';
  }

  @override
  String learnQuestionOf(int current, int total) {
    return 'Question $current of $total';
  }

  @override
  String get learnCheck => 'Check answer';

  @override
  String get learnCorrect => 'Correct!';

  @override
  String get learnIncorrect => 'Incorrect';

  @override
  String learnCorrectAnswer(String option) {
    return 'Correct answer: $option';
  }

  @override
  String get learnExplanation => 'Explanation';

  @override
  String get learnSteps => 'Steps';

  @override
  String get learnFormula => 'Formula';

  @override
  String get learnConcept => 'Concept';

  @override
  String get learnTip => 'Tip';

  @override
  String get learnWhyWrong => 'Why the other options are wrong';

  @override
  String get learnNext => 'Next question';

  @override
  String get learnPrevious => 'Previous';

  @override
  String get learnFinish => 'Finish';

  @override
  String get learnBookmark => 'Bookmark';

  @override
  String get learnRemoveBookmark => 'Remove bookmark';

  @override
  String get learnExitTitle => 'Leave practice?';

  @override
  String get learnExitBody =>
      'Your answers so far are saved in your practice history.';

  @override
  String get learnLeave => 'Leave';

  @override
  String get learnStay => 'Stay';

  @override
  String get learnSummaryTitle => 'Practice summary';

  @override
  String get learnAttempted => 'Attempted';

  @override
  String get learnCorrectLabel => 'Correct';

  @override
  String get learnIncorrectLabel => 'Incorrect';

  @override
  String get learnAccuracy => 'Accuracy';

  @override
  String get learnDone => 'Done';

  @override
  String get learnPerformance => 'Your practice performance';

  @override
  String get learnNoAttempts =>
      'Answer a few questions to see your accuracy here.';

  @override
  String get learnWeakTopics => 'Weak topics';

  @override
  String learnBookmarkedCount(int count) {
    return '$count bookmarked';
  }

  @override
  String learnFrequentlyWrong(int count) {
    return '$count answered wrong more than once';
  }

  @override
  String get learnSelectChapter => 'Select a chapter';

  @override
  String get learnSelectSubject => 'Select a subject';

  @override
  String get notesStyleLabel => 'Notes style';

  @override
  String get notesStyleStandard => 'Standard (shared)';

  @override
  String get notesStyleShort => 'Short notes';

  @override
  String get notesStyleDetailed => 'Detailed notes';

  @override
  String get notesStyleExamFocused => 'Exam-focused';

  @override
  String get notesStyleImportantQuestions => 'Important questions';

  @override
  String get notesStyleQuickRevision => 'Quick revision';

  @override
  String get notesStylePersonalHint =>
      'A personalised style makes your own copy and uses your notes quota. Standard notes are shared, so they are free when they already exist.';

  @override
  String get noInternet => 'No internet connection';

  @override
  String get backOnline => 'Back online';

  @override
  String get currentAffairs => 'Current Affairs';

  @override
  String get currentAffairsSub => 'Latest 6 months, verified';

  @override
  String get caArchive => 'Archive';

  @override
  String get caLanguage => 'Language';

  @override
  String get caSearchHint => 'Search current affairs';

  @override
  String get caClearSearch => 'Clear search';

  @override
  String get caLastSixMonths => 'Last 6 months';

  @override
  String get caWholeMonth => 'Whole month';

  @override
  String caWeek(int n) {
    return 'Week $n';
  }

  @override
  String get caAllCategories => 'All categories';

  @override
  String get caLoadError => 'Could not load current affairs';

  @override
  String get caEmptyTitle => 'No current affairs here yet';

  @override
  String get caEmptyBody =>
      'Only verified items with an official source are shown. Try another month or category.';

  @override
  String get caArchiveEmpty => 'No archived months yet';

  @override
  String get caTranslationMissing =>
      'Hindi version not available yet — shown in English.';

  @override
  String get caSource => 'Source';

  @override
  String get caCopyLink => 'Copy link';

  @override
  String get caLinkCopied => 'Link copied';

  @override
  String get limitDailyMocksTitle => 'Daily mock tests used';

  @override
  String limitDailyMocksBody(int max) {
    return 'Your plan allows $max mock test(s) per day. Upgrade to Pro for unlimited mock tests, or come back tomorrow.';
  }

  @override
  String get auditTitle => 'Syllabus audit';

  @override
  String get auditEntrySub =>
      'Admin: coverage, gaps, titles, status and sources';

  @override
  String get auditAll => 'All';

  @override
  String get auditIssuesOnly => 'With issues';

  @override
  String get auditNothing => 'Nothing to show';

  @override
  String auditCounts(int chapters, int topics, int leaves) {
    return '$chapters chapters · $topics topics · $leaves final units';
  }

  @override
  String auditChapterCounts(int topics, int leaves) {
    return '$topics topics · $leaves units';
  }

  @override
  String get statusOfficial => 'Official';

  @override
  String get statusSupplementary => 'Supplementary';

  @override
  String get statusUnverified => 'Unverified';

  @override
  String get statusDraft => 'Draft';

  @override
  String get auditProblems => 'Structural problems';

  @override
  String get auditChapters => 'Mapped chapters';

  @override
  String get auditMissingChapters =>
      'Library chapters not mapped for this exam';

  @override
  String get auditChaptersWithoutTopics => 'Chapters without topics';

  @override
  String get auditTopicsWithoutSubtopics => 'Topics without subtopics';

  @override
  String get auditTitleProblems => 'English / Hindi title problems';

  @override
  String get auditDuplicates => 'Repeated titles in a chapter (review)';

  @override
  String get auditRepeatsParent => 'Child repeats its parent’s title';

  @override
  String get auditRetired => 'Retired nodes (still resolve)';

  @override
  String get auditSuperseded => 'Superseded chapters';

  @override
  String get auditNone => 'None';

  @override
  String get auditSources => 'Sources';

  @override
  String get auditUnknownSource => 'Unknown source id';

  @override
  String get auditOfficialSource => 'Official notification';

  @override
  String get auditSecondarySource =>
      'Secondary reference (not proof of official syllabus)';

  @override
  String get caExam => 'Exam';

  @override
  String get caRefresh => 'Refresh';

  @override
  String get caCustomRange => 'Custom range';

  @override
  String get caRangeTooLong => 'A date range can cover at most 366 days.';

  @override
  String get caAllTopics => 'All topics';

  @override
  String get caSelection => 'Your selection';

  @override
  String get caClearSelection => 'Clear';

  @override
  String caRecordCount(int count) {
    return '$count verified records';
  }

  @override
  String get caPeriodHint =>
      'Choose a month, a week, several months or a date range to study.';

  @override
  String get caActionNotes => 'Study Notes';

  @override
  String get caActionRevision => 'Quick Revision';

  @override
  String get caActionPractice => 'Practice Questions';

  @override
  String get caActionMock => 'Mock Test';

  @override
  String get caPreparing =>
      'Preparing from verified records… this can take a minute.';

  @override
  String get caReusedNotes => 'Already available — loading saved notes';

  @override
  String get caReusedRevision => 'Already available — loading saved revision';

  @override
  String get caReusedQuestions =>
      'Using questions already prepared for this selection';

  @override
  String get caErrNoRecords =>
      'No verified current affairs match this selection.';

  @override
  String get caErrInsufficient =>
      'Not enough verified current affairs for this. Choose a wider period or another category.';

  @override
  String get caErrTooLarge =>
      'This selection has too many records. Narrow it to a week, a category or a topic.';

  @override
  String get caErrNoNewQuestions =>
      'You have already practised every question for this selection. Choose another period or category.';

  @override
  String get caErrGenerating =>
      'This is being prepared for another student right now. Please try again in a minute.';

  @override
  String get mockPatternUnderVerification => 'Pattern Under Verification';

  @override
  String get mockFullOnlyNote =>
      'Mock Tests are full-length exams only. For subject-wise, chapter-wise or topic-wise tests, use Practice.';

  @override
  String get mockSelectExam => 'Select your examination';

  @override
  String get mockSelectStage => 'Select exam stage';

  @override
  String mockVerifiedSource(String title, String date) {
    return 'Verified from $title · checked $date';
  }

  @override
  String get mockSectionalTiming => 'Separate timer for each section';

  @override
  String get mockOverallTiming => 'One timer for the whole test';

  @override
  String get mockNegativeNone => 'No negative marking';

  @override
  String get mockTestsAvailable => 'Questions ready for a new test';

  @override
  String get mockTestsNotReady => 'Not enough approved questions yet';

  @override
  String get mockLatestPerformance => 'Latest performance';

  @override
  String get mockInstructionsTitle => 'Exam instructions';

  @override
  String get mockInstrQuestions => 'Total questions';

  @override
  String get mockInstrMarks => 'Total marks';

  @override
  String get mockInstrDuration => 'Duration';

  @override
  String get mockInstrLanguage => 'Language';

  @override
  String get mockInstrDistribution => 'Subject-wise distribution';

  @override
  String get mockInstrMarking => 'Marking scheme';

  @override
  String get mockInstrImportant => 'Important instructions';

  @override
  String mockInstrMinutes(int minutes) {
    return '$minutes minutes';
  }

  @override
  String mockInstrSectionRow(int questions, String marks) {
    return '$questions Q · $marks marks';
  }

  @override
  String mockInstrCorrect(String marks) {
    return 'Correct answer: +$marks';
  }

  @override
  String mockInstrWrong(String negative) {
    return 'Wrong answer: −$negative';
  }

  @override
  String get mockInstrBlank => 'Not answered: 0';

  @override
  String get mockInstr1 =>
      'The timer starts only after you confirm the start. The server keeps the time, and it keeps running if you leave the app.';

  @override
  String get mockInstr2 =>
      'When the time is over, the test is submitted automatically with your saved answers.';

  @override
  String get mockInstrSectional =>
      'Each section has its own time. When it is over, the section closes and the next one opens. You cannot go back to a closed section.';

  @override
  String get mockInstrOverall =>
      'You can move freely between all questions and sections.';

  @override
  String get mockInstr4 =>
      'Answers are saved automatically. Use Mark for Review for questions you want to check again.';

  @override
  String get mockInstr5 =>
      'Correct answers and explanations are shown only after you submit.';

  @override
  String get mockAcknowledge =>
      'I have read and understood the examination instructions.';

  @override
  String get mockStartMockTest => 'Start Mock Test';

  @override
  String get mockStartConfirmBody =>
      'Are you sure you want to start this Full-Length Mock Test?';

  @override
  String get mockYesStart => 'Yes, Start Test';

  @override
  String mockQuestionOf(int n, int total) {
    return 'Question $n of $total';
  }

  @override
  String mockTimeRemaining(String time) {
    return 'Time Remaining: $time';
  }

  @override
  String mockSectionTime(String section, String time) {
    return '$section · $time left';
  }

  @override
  String get mockPrevious => 'Previous';

  @override
  String get mockNext => 'Next';

  @override
  String get mockSaveNext => 'Save & Next';

  @override
  String get mockMarkReview => 'Mark for Review';

  @override
  String get mockUnmarkReview => 'Unmark Review';

  @override
  String get mockClearResponse => 'Clear Response';

  @override
  String get mockSubmitTest => 'Submit Test';

  @override
  String mockQuestionMarks(String marks, String negative) {
    return '+$marks / −$negative';
  }

  @override
  String get cbtAnsweredMarked => 'Answered & Marked for Review';

  @override
  String get mockSaveOffline =>
      'Not saved yet — no connection. Your answers are kept here and will be saved when the connection returns.';

  @override
  String get mockSubmitConfirmTitle => 'Submit test?';

  @override
  String get mockSubmitConfirmBody =>
      'Are you sure you want to submit your Full-Length Mock Test? You will not be able to change your answers after submission.';

  @override
  String get mockContinueTest => 'Continue Test';

  @override
  String get mockFinalSubmit => 'Final Submit';

  @override
  String get mockSumTotal => 'Total questions';

  @override
  String get mockSumAnswered => 'Answered';

  @override
  String get mockSumNotAnswered => 'Not Answered';

  @override
  String get mockSumMarked => 'Marked for Review';

  @override
  String get mockSumNotVisited => 'Not Visited';

  @override
  String get mockTimeUpSubmitting => 'Time is over. Submitting your test…';

  @override
  String get mockSubmitFailedRetry =>
      'Your test could not be submitted yet. Your saved answers are safe on the server. Check your connection and try again.';

  @override
  String get mockClosedBody => 'This test has already been submitted.';

  @override
  String get mockLeaveTitle => 'Leave the test?';

  @override
  String get mockLeaveBody =>
      'Your answers are saved and the timer keeps running. You can resume from Mock Tests.';

  @override
  String get mockLeave => 'Leave';

  @override
  String get mockResultTitle => 'Scorecard';

  @override
  String get mockFinalScore => 'Final score';

  @override
  String get mockMaxMarks => 'Maximum marks';

  @override
  String get mockMarksObtained => 'Marks for correct answers';

  @override
  String get mockNegativeMarks => 'Negative marks';

  @override
  String get mockAttempted => 'Attempted';

  @override
  String get mockCorrect => 'Correct';

  @override
  String get mockIncorrect => 'Incorrect';

  @override
  String get mockUnattempted => 'Unattempted';

  @override
  String get mockAccuracy => 'Accuracy';

  @override
  String get mockTimeTaken => 'Time taken';

  @override
  String get mockCompletion => 'Completion';

  @override
  String get mockCompletedManual => 'Submitted';

  @override
  String get mockCompletedAuto => 'Auto-submitted (time over)';

  @override
  String get mockSectionAnalysis => 'Section-wise analysis';

  @override
  String mockSectionStats(
    int attempted,
    int total,
    int correct,
    int incorrect,
    int unattempted,
  ) {
    return '$attempted/$total attempted · $correct correct · $incorrect wrong · $unattempted skipped';
  }

  @override
  String mockSectionMarks(String score, String max, String accuracy) {
    return '$score / $max marks · $accuracy% accuracy';
  }

  @override
  String get mockPerformanceAnalysis => 'Performance analysis';

  @override
  String get mockAiSummary => 'AI summary of this attempt';

  @override
  String get mockRuleBased => 'Based only on your answers in this test.';

  @override
  String get mockAnalysisUnavailable =>
      'The analysis could not be loaded. Your score is not affected.';

  @override
  String get mockStrong => 'Strong areas';

  @override
  String get mockWeak => 'Needs work';

  @override
  String mockInsLowAccuracy(String value) {
    return 'Accuracy is $value%. Fewer guesses can save negative marks.';
  }

  @override
  String mockInsHighAccuracy(String value) {
    return 'Accuracy is $value% — your attempted answers are reliable.';
  }

  @override
  String mockInsLowAttempt(String value) {
    return 'You attempted $value% of the questions.';
  }

  @override
  String mockInsNegative(String value) {
    return 'You lost $value marks to negative marking.';
  }

  @override
  String get mockInsTimeRanOut => 'Time ran out before you submitted.';

  @override
  String mockInsFinishedEarly(String value) {
    return 'You used only $value% of the time and left questions unanswered.';
  }

  @override
  String get mockInsNoAttempts => 'No questions were attempted.';

  @override
  String get mockRevisionTitle => 'Quick Revision for you';

  @override
  String mockRevisionReason(int incorrect, int attempted, String accuracy) {
    return '$incorrect wrong of $attempted attempted ($accuracy% accuracy)';
  }

  @override
  String get mockOpenRevision => 'Quick Revision';

  @override
  String get mockOpenNotes => 'Study notes';

  @override
  String get mockPractiseTopic => 'Practice';

  @override
  String get mockNoWeakTopics => 'No weak topics in this attempt.';

  @override
  String get mockViewReview => 'Answer review';

  @override
  String get mockBackToMocks => 'Back to Mock Tests';

  @override
  String get mockViewResult => 'View result';

  @override
  String get mockNoAttemptYet => 'No attempt submitted yet.';

  @override
  String get errorAccountSuspended =>
      'This account is suspended. Please contact support.';

  @override
  String get previous => 'Previous';

  @override
  String get adminDashboardTitle => 'Admin Dashboard';

  @override
  String get adminEntrySub => 'Users, roles, exam patterns and live statistics';

  @override
  String get adminDeniedTitle => 'Admins only';

  @override
  String get adminDeniedBody =>
      'Your account does not have access to this page.';

  @override
  String get adminFullAccess => 'Full access';

  @override
  String get adminOverview => 'Overview';

  @override
  String get adminManage => 'Manage';

  @override
  String get adminRoleSuper => 'Super Admin';

  @override
  String get adminRoleAdmin => 'Admin';

  @override
  String get adminRoleUser => 'Student';

  @override
  String get adminStatusActive => 'Active';

  @override
  String get adminStatusSuspended => 'Suspended';

  @override
  String get adminUsersTitle => 'Users & roles';

  @override
  String get adminUsersSub => 'Search accounts, assign Admin, suspend';

  @override
  String get adminPatternsTitle => 'Exam patterns';

  @override
  String get adminPatternsSub => 'Verification status of every exam stage';

  @override
  String get adminPatternsHelp =>
      'Only verified patterns with verified marking can run full-length mock tests. Patterns are updated in the backend research file.';

  @override
  String get adminActivityTitle => 'Admin activity';

  @override
  String get adminActivitySub => 'Role and account status changes';

  @override
  String get adminStudentPreview => 'Open student app';

  @override
  String get adminStudentPreviewSub =>
      'Use the app as a student with this account';

  @override
  String get adminStatUsers => 'Registered users';

  @override
  String get adminStatActive => 'Active (30 days)';

  @override
  String get adminStatAdmins => 'Admins';

  @override
  String get adminStatSuspended => 'Suspended';

  @override
  String get adminStatExams => 'Exams';

  @override
  String get adminStatPatterns => 'Patterns ready / total';

  @override
  String get adminStatBankApproved => 'Approved questions';

  @override
  String get adminStatBankPending => 'Questions to review';

  @override
  String get adminStatMockAttempts => 'Full mocks completed / started';

  @override
  String get adminStatAiCalls => 'AI calls (24 h)';

  @override
  String get adminPermQuestions => 'Question bank';

  @override
  String get adminPermPapers => 'Mock papers';

  @override
  String get adminPermPatterns => 'Exam patterns';

  @override
  String get adminPermContent => 'Notes & revision';

  @override
  String get adminPermAnalytics => 'Analytics';

  @override
  String get adminPermUsers => 'View users';

  @override
  String get adminPermissionsTitle => 'Admin permissions';

  @override
  String get adminUserSearchHint => 'Name, email or mobile';

  @override
  String get adminFilterAll => 'All';

  @override
  String get adminNoUsers => 'No matching users';

  @override
  String adminUsersCount(int count) {
    return '$count users';
  }

  @override
  String get adminManageUser => 'Manage user';

  @override
  String get adminMakeAdmin => 'Make Admin…';

  @override
  String get adminEditPermissions => 'Edit permissions…';

  @override
  String get adminMakeSuper => 'Make Super Admin';

  @override
  String get adminRevoke => 'Revoke admin access';

  @override
  String get adminSuspend => 'Suspend account';

  @override
  String get adminReactivate => 'Reactivate account';

  @override
  String get adminConfirm => 'Confirm';

  @override
  String get adminSaved => 'Saved';

  @override
  String get adminErrLastSuper =>
      'The last active Super Admin cannot be removed or suspended.';

  @override
  String get adminErrSelf => 'You cannot change your own role or status.';

  @override
  String get adminErrNoPermission =>
      'You do not have permission for this action.';

  @override
  String get adminReasonNotVerified => 'Pattern under verification';

  @override
  String get adminReasonMarking => 'Marking scheme not verified';

  @override
  String get adminReasonNoSections => 'Sections or duration missing';

  @override
  String get adminReasonUnmapped => 'A section is not mapped to the syllabus';

  @override
  String get adminReasonNoPattern => 'No pattern researched yet';

  @override
  String get adminPatternReady => 'Ready for full-length mocks';

  @override
  String get adminPatternPending => 'Not available to students';

  @override
  String adminPatternFigures(int questions, String marks, int minutes) {
    return '$questions questions · $marks marks · $minutes min';
  }

  @override
  String adminVerifiedOn(String date) {
    return 'Verified on $date';
  }

  @override
  String get adminNoActivity => 'No admin activity yet';

  @override
  String adminBy(String name) {
    return 'by $name';
  }

  @override
  String get mockInProgress => 'In progress';

  @override
  String get mockExpired => 'Time over — not submitted';

  @override
  String get mockCompleted => 'Completed';

  @override
  String get mockFinish => 'Finish and submit';

  @override
  String get mockPapersTitle => 'Available mock tests';

  @override
  String get mockNoPapers =>
      'No approved full-length mock test is currently available for this examination. New papers are being prepared.';

  @override
  String mockSectionQuestions(int count) {
    return '$count questions';
  }

  @override
  String get paperBankTitle => 'Mock Paper Bank';

  @override
  String get paperBankSub =>
      'Generate, review, approve and publish full-length papers';

  @override
  String get paperJobsTitle => 'Generation jobs';

  @override
  String get paperJobsSub =>
      'Queued, running and failed generation, with retry';

  @override
  String get paperAutomationTitle => 'Paper automation';

  @override
  String get paperAutomationSub =>
      'Inventory, replenishment, AI budget, auto-publish';

  @override
  String get paperAutomationHelp =>
      'Every generated paper waits for admin approval. Auto-publish stays off unless a Super Admin turns it on for an exam stage; even then only papers with no errors, no warnings and no AI-written questions are published automatically.';

  @override
  String get paperStatusFailed => 'Failed checks';

  @override
  String get paperStatusPending => 'Pending review';

  @override
  String get paperStatusApproved => 'Approved';

  @override
  String get paperStatusPublished => 'Published';

  @override
  String get paperStatusUnpublished => 'Unpublished';

  @override
  String get paperStatusRejected => 'Rejected';

  @override
  String get paperGenerate => 'Generate papers';

  @override
  String get paperGenerateHelp =>
      'Papers are built from approved bank questions on the verified pattern. AI only fills a short section, within the monthly budget. New papers wait for review.';

  @override
  String get paperExamStage => 'Exam stage and language';

  @override
  String get paperCount => 'Number of papers';

  @override
  String get paperFewer => 'Fewer';

  @override
  String get paperMore => 'More';

  @override
  String get paperQueue => 'Queue generation';

  @override
  String get paperQueued =>
      'Generation queued. It runs on the server even if you close the app.';

  @override
  String get paperNone => 'No papers here yet';

  @override
  String paperVersion(int version) {
    return 'v$version';
  }

  @override
  String paperErrors(int count) {
    return '$count errors';
  }

  @override
  String paperWarnings(int count) {
    return '$count warnings';
  }

  @override
  String paperAiQuestions(int count) {
    return '$count AI questions';
  }

  @override
  String get paperAutoPublished => 'Auto-published';

  @override
  String paperAiBudget(int used, int budget) {
    return 'AI questions this month: $used of $budget';
  }

  @override
  String get paperMostAttempted => 'Most attempted';

  @override
  String paperUsageLine(int attempts, int completed, String average) {
    return '$attempts attempts · $completed completed · average $average%';
  }

  @override
  String get paperPreviewTitle => 'Paper preview';

  @override
  String get paperApprove => 'Approve';

  @override
  String get paperPublish => 'Publish';

  @override
  String get paperUnpublish => 'Unpublish';

  @override
  String get paperReject => 'Reject';

  @override
  String get paperRejectReason => 'Reason (required)';

  @override
  String get paperNewVersion => 'New version';

  @override
  String get paperNewVersionDone => 'New version created for review';

  @override
  String get paperRevalidate => 'Re-run checks';

  @override
  String paperReviewNote(String note) {
    return 'Review note: $note';
  }

  @override
  String get paperValidation => 'Validation report';

  @override
  String get paperAllChecksPassed => 'All checks passed';

  @override
  String paperQuestions(int count) {
    return 'Questions ($count)';
  }

  @override
  String get paperReplace => 'Replace';

  @override
  String get paperReplaced => 'Question replaced and checks re-run';

  @override
  String get paperAiTag => 'AI-written';

  @override
  String paperExplanation(String text) {
    return 'Explanation: $text';
  }

  @override
  String get jobQueued => 'Queued';

  @override
  String get jobRunning => 'Running';

  @override
  String get jobSucceeded => 'Succeeded';

  @override
  String get jobFailed => 'Failed jobs';

  @override
  String get jobNone => 'No generation jobs';

  @override
  String jobProgress(int done, int total) {
    return '$done of $total papers';
  }

  @override
  String jobTrigger(String trigger) {
    return 'by $trigger';
  }

  @override
  String jobFailedPapers(int count) {
    return '$count failed checks';
  }

  @override
  String get jobRetry => 'Retry';

  @override
  String get paperEmergencyStop => 'Stop all auto-publishing';

  @override
  String get paperEmergencyStopSub =>
      'Emergency switch: when on, no paper is ever published without an admin.';

  @override
  String get paperSuperOnly => 'Only a Super Admin can change this.';

  @override
  String get paperAiBudgetTitle => 'Monthly AI question budget';

  @override
  String get paperAiBudgetLabel => 'Questions per month';

  @override
  String get paperEditBudget => 'Edit budget';

  @override
  String paperInventory(int published, int review, int failed) {
    return 'Published $published · in review $review · failed $failed';
  }

  @override
  String paperActiveJob(String status) {
    return 'Job: $status';
  }

  @override
  String get paperReplenish => 'Automatic replenishment';

  @override
  String get paperReplenishSub =>
      'Generate papers when published ones fall below the minimum';

  @override
  String get paperTarget => 'Target papers';

  @override
  String get paperMinimum => 'Minimum published';

  @override
  String get paperBatch => 'Papers per run';

  @override
  String get paperAllowAi => 'Allow AI top-up';

  @override
  String get paperAllowAiSub =>
      'Write questions with AI only when the bank is short';

  @override
  String get paperAutoPublish => 'Auto-publish clean papers';

  @override
  String get paperAutoPublishSub =>
      'Off by default. Turn on only after enough reviewed papers.';

  @override
  String get paperSave => 'Save';

  @override
  String get mockPaperUnavailable =>
      'This mock test is no longer available. The list has been refreshed.';

  @override
  String paperReviewWarnings(int count) {
    return 'Review $count warnings';
  }

  @override
  String get paperReviewWarningsBody =>
      'Continue only if you have checked these and accept the paper as it is. Your decision is recorded.';

  @override
  String get visualUnavailable =>
      'The chart for this question could not be shown. Report the question if you cannot answer it.';

  @override
  String visualUnit(String unit) {
    return 'Values in $unit';
  }

  @override
  String get visualBar => 'Bar chart';

  @override
  String get visualGroupedBar => 'Grouped bar chart';

  @override
  String get visualStackedBar => 'Stacked bar chart';

  @override
  String get visualLine => 'Line graph';

  @override
  String get visualPie => 'Pie chart';

  @override
  String get visualDoughnut => 'Doughnut chart';

  @override
  String get visualTable => 'Data table';

  @override
  String get noteFigureUnavailable => 'this figure could not be shown';

  @override
  String get noteIllustrativeData => 'Illustrative data (worked example)';

  @override
  String get noteFigureZoom => 'Zoom';

  @override
  String get noteWriting => 'Writing…';

  @override
  String get noteNewSection => 'New section added';

  @override
  String get adminFullAccessControl => 'Full Access & Control';

  @override
  String get adminQuestionStatus => 'Question status';

  @override
  String get adminMockStatus => 'Full-length mock tests';

  @override
  String get adminStarted => 'Started';

  @override
  String adminCompletionRate(int percent) {
    return '$percent% of started mocks completed';
  }

  @override
  String adminApprovedShare(int percent) {
    return '$percent% of bank questions approved';
  }

  @override
  String get adminFilterAllRoles => 'All roles';

  @override
  String get adminFilterAllStatus => 'All statuses';

  @override
  String adminSuspendConfirm(String name) {
    return '$name will not be able to sign in until the account is reactivated.';
  }

  @override
  String adminReactivateConfirm(String name) {
    return '$name will be able to sign in again.';
  }

  @override
  String adminRoleConfirm(String name, String role) {
    return 'Change the role of $name to $role?';
  }

  @override
  String get adminUserDetail => 'User details';

  @override
  String get adminUserAccount => 'Account';

  @override
  String get adminMobileLabel => 'Mobile';

  @override
  String get adminEmailLabel => 'Email';

  @override
  String get adminTargetExam => 'Target exam';

  @override
  String get adminJoined => 'Joined';

  @override
  String get adminLastLogin => 'Last sign-in';

  @override
  String get adminNoPermissions => 'No admin permissions assigned';

  @override
  String get adminActionsTitle => 'Actions';

  @override
  String get adminReadOnlyUsers =>
      'Only a Super Admin can change roles or account status.';

  @override
  String get adminHistoryTitle => 'Activity history';

  @override
  String get adminNoHistory => 'No role or status changes yet';

  @override
  String get adminActionRole => 'Role changed';

  @override
  String get adminActionStatus => 'Account status changed';

  @override
  String get adminActionProvision => 'Super Admin set up';

  @override
  String get adminPatternStages => 'Exam stages';

  @override
  String get adminPatternVerified => 'Verified';

  @override
  String get adminPatternUnverified => 'Not verified';

  @override
  String get adminPatternReadyShort => 'Ready';

  @override
  String get adminPatternPendingShort => 'Not ready';

  @override
  String get adminPatternSearchHint => 'Search exam or stage';

  @override
  String get adminNoPatterns => 'No patterns match these filters';

  @override
  String get adminPatternSummary => 'Pattern summary';

  @override
  String get adminPatternQuestions => 'Questions';

  @override
  String get adminPatternMarks => 'Total marks';

  @override
  String get adminPatternDuration => 'Duration';

  @override
  String get adminPatternNegative => 'Negative marking';

  @override
  String get adminNoNegative => 'No negative marking';

  @override
  String get adminNegativeBySection => 'Varies by section';

  @override
  String get adminPatternSections => 'Sections';

  @override
  String get adminPatternVersion => 'Version';

  @override
  String get adminPatternVerification => 'Verification';

  @override
  String get adminPatternStructure => 'Section structure';

  @override
  String get adminSources => 'Sources';

  @override
  String get adminNoSources => 'No source recorded';

  @override
  String get adminPatternReadOnly =>
      'Patterns are read-only here. They change only through the verified pattern data on the server.';

  @override
  String adminMinutes(int minutes) {
    return '$minutes min';
  }

  @override
  String adminQuestionsCount(int count) {
    return '$count questions';
  }

  @override
  String adminMarksEach(String marks) {
    return '$marks marks each';
  }

  @override
  String get adminActivitySearchHint => 'Search admin or user';

  @override
  String get adminNoMatches => 'Nothing matches these filters';

  @override
  String get adminActivityLatest => 'Showing the latest 30 changes';

  @override
  String get refresh => 'Refresh';

  @override
  String get jobStatusFailed => 'Failed';

  @override
  String paperBudgetUsed(int count) {
    return 'Used $count';
  }

  @override
  String paperBudgetLimit(int count) {
    return 'Budget $count';
  }

  @override
  String paperBudgetRemaining(int count) {
    return 'Remaining $count';
  }

  @override
  String get paperAiThisMonth => 'AI questions this month';

  @override
  String get paperListTitle => 'Papers';

  @override
  String get paperSearchHint => 'Search paper or exam';

  @override
  String get paperAllExams => 'All exams';

  @override
  String get paperAllStages => 'All stages';

  @override
  String get paperAllLanguages => 'All languages';

  @override
  String get paperChecksOk => 'Checks passed';

  @override
  String get paperNoReadyStage => 'No exam stage has a verified pattern yet.';

  @override
  String get paperUnpublishConfirm =>
      'Students will no longer see this paper. Attempts already made are kept.';

  @override
  String paperErrorsTitle(int count) {
    return '$count errors';
  }

  @override
  String get paperErrorsHint =>
      'Errors block approval. Replace the questions or reject the paper.';

  @override
  String paperWarningsTitle(int count) {
    return '$count warnings';
  }

  @override
  String get paperWarningsHint =>
      'Warnings must be reviewed and accepted before approval.';

  @override
  String get jobSearchHint => 'Search exam or stage';

  @override
  String get jobCreated => 'Created';

  @override
  String get jobUpdated => 'Updated';

  @override
  String get jobStarted => 'Started';

  @override
  String get jobFinished => 'Finished';

  @override
  String get jobTriggerManual => 'admin request';

  @override
  String get jobTriggerReplenish => 'automatic replenishment';

  @override
  String get jobTriggerRetry => 'retry';

  @override
  String get jobTriggerLabel => 'Started by';

  @override
  String get jobDetail => 'Job details';

  @override
  String get jobScope => 'Scope';

  @override
  String get paperLanguage => 'Language';

  @override
  String get jobPapers => 'Papers';

  @override
  String get jobAttempts => 'Attempts';

  @override
  String get jobRetryOf => 'Retry of';

  @override
  String get jobFailureReason => 'Failure reason';

  @override
  String get jobLog => 'Server log';

  @override
  String get jobNoLog => 'No log entries yet';

  @override
  String get paperAutomationAdminNote =>
      'You can change replenishment and AI top-up. The AI budget, the emergency stop and auto-publishing are Super Admin only.';

  @override
  String get paperAutoPublishTitle => 'Auto-publishing';

  @override
  String get paperStopOnConfirm =>
      'No paper will be published without an admin until you turn this off again.';

  @override
  String get paperStopOffConfirm =>
      'Stages with auto-publish turned on will publish clean papers again without review.';

  @override
  String get paperStopActive => 'Emergency stop on';

  @override
  String get paperStopInactive => 'Emergency stop off';

  @override
  String paperAutoPublishStages(int count) {
    return 'Auto-publish on in $count stages';
  }

  @override
  String get paperStageSettings => 'Settings by exam stage';

  @override
  String get paperNoStages => 'No exam stages configured';

  @override
  String get paperInReview => 'In review';

  @override
  String get paperReplenishGroup => 'Replenishment';

  @override
  String get paperAiGroup => 'AI generation';

  @override
  String get paperAutoPublishWarning =>
      'Clean papers of this stage will reach students without an admin review. Turn this on only after enough reviewed papers. You can still save without it.';

  @override
  String get paperAutoPublishEnable => 'Turn on';

  @override
  String get paperAutoPublishOnNote =>
      'Auto-publish will be on for this stage after you save.';

  @override
  String get paperUnsaved => 'Unsaved changes';

  @override
  String get auditSubjectTrees => 'Subject trees';

  @override
  String get auditExams => 'Exams audited';

  @override
  String get auditChaptersTotal => 'Chapters in all trees';

  @override
  String get auditIssuesTotal => 'Open issues';

  @override
  String get auditOfficialChapters => 'Official chapters';

  @override
  String get auditUnverifiedChapters => 'Unverified or draft';

  @override
  String get auditSearchHint => 'Search exam or subject';

  @override
  String get auditClean => 'No issues';

  @override
  String auditIssueCount(int count) {
    return '$count issues';
  }

  @override
  String get auditChaptersLabel => 'Chapters';

  @override
  String get auditTopicsLabel => 'Topics';

  @override
  String get auditUnitsLabel => 'Final units';

  @override
  String get auditIssueSections => 'Checks';
}
