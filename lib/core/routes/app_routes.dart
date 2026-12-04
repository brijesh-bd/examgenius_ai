abstract final class AppRoutes {
  static const splash = '/splash';
  static const onboarding = '/onboarding';
  static const login = '/login';
  static const register = '/register';
  static const forgotPassword = '/forgot-password';

  /// Free vs Pro plans and the free trial.
  static const plans = '/plans';

  static const home = '/home';
  static const practice = '/practice';

  /// Old Analytics tab path: redirects to Quick Revision (analytics data is kept on the server).
  static const analytics = '/analytics';

  /// Quick Revision tab; the reader takes a RevisionKey as extra.
  static const revision = '/revision';
  static const revisionRead = '/revision/read';
  static const profile = '/profile';

  /// Placeholder for modules scheduled in later phases.
  static const comingSoon = '/coming-soon';

  /// Exam selection for one category, e.g. `/exams/railway`.
  static const exams = '/exams/:categoryId';
  static String examsFor(String categoryId) => '/exams/$categoryId';

  /// Create Practice for one exam (subjects, topics, level, count), e.g. `/syllabus/rrb_ntpc`.
  static const syllabus = '/syllabus/:examId';
  static String syllabusFor(String examId) => '/syllabus/$examId';

  /// One-screen preparation for a category: exam chips → subject → topics
  /// → count → Start Practice.
  static const prepare = '/prepare/:categoryId';
  static String prepareFor(String categoryId) => '/prepare/$categoryId';

  /// Generated questions; the GenerationRequest is passed as `extra`.
  static const generatedQuestions = '/generate/questions';

  /// Scorecard after submission; the PracticeResult is passed as `extra`.
  static const practiceResult = '/practice/result';

  /// Detailed answer review; the PracticeResult is passed as `extra`.
  static const practiceReview = '/practice/review';

  /// Re-attempt selected questions; a RetrySource is passed as `extra`.
  static const practiceRetry = '/practice/retry';

  /// My Learning Library — third bottom tab (Saved).
  static const savedPractice = '/saved';

  /// One category's library inside the Saved tab, e.g. `/saved/c/banking`.
  static const libraryCategory = 'c/:category';
  static String libraryCategoryFor(String category) => '/saved/c/$category';

  /// One category's study notes inside the Saved tab, e.g. `/saved/notes/ssc`.
  static const libraryNotes = 'notes/:category';
  static String libraryNotesFor(String category) => '/saved/notes/$category';

  /// My Library → Quick Revision of one category, e.g. `/saved/revision/ssc`.
  static const libraryRevision = 'revision/:category';
  static String libraryRevisionFor(String category) =>
      '/saved/revision/$category';

  /// Practice Again on a Library set; a LibrarySetSource is passed as `extra`.
  static const libraryPractice = '/practice/set';

  /// Universal mock tests (any exam). Setup takes a MockKind as extra; the
  /// test route takes a PreparedSource (session already created).
  static const mockTests = '/mock';
  static const currentAffairs = '/current-affairs';
  static const syllabusAudit = '/admin/syllabus-audit';

  /// Admin console (role checked on the server; see AdminGate).
  static const adminDashboard = '/admin';
  static const adminUsers = '/admin/users';
  static const adminPatterns = '/admin/patterns';
  static const adminActivity = '/admin/activity';
  static const adminPapers = '/admin/papers';
  static const adminPaperPreview = '/admin/papers/view/:paperId';
  static const adminPaperJobs = '/admin/paper-jobs';
  static const adminPaperAutomation = '/admin/paper-automation';
  static const mockSetup = '/mock/setup';
  static const mockTest = '/mock/test';

  /// Full-length mock: instructions (MockInstructionsArgs), CBT exam
  /// (PracticeSession) and scorecard (MockResultArgs), each as `extra`.
  static const mockInstructions = '/mock/instructions';
  static const mockExam = '/mock/exam';
  static const mockResult = '/mock/result';

  /// Question-wise review of a mock result (PracticeResult as `extra`).
  static const mockReview = '/mock/review';

  /// Learning practice session (Practice tab).
  static const learnSession = '/learn/:sessionId';
  static String learnSessionPath(String id) =>
      '/learn/${Uri.encodeComponent(id)}';

  // ── AI Study Notes ──
  /// Category picker (Home → AI Study Notes).
  static const notes = '/notes';

  /// Exams of one category in notes mode, e.g. `/notes/exams/ssc`.
  static const notesExams = '/notes/exams/:categoryId';
  static String notesExamsFor(String categoryId) => '/notes/exams/$categoryId';

  /// Subject → topic picker for one exam.
  static const notesTopics = '/notes/topics/:examId';
  static String notesTopicsFor(String examId) => '/notes/topics/$examId';

  /// Hierarchical syllabus picker of one subject (AI Study Notes).
  static const notesConcepts = '/notes/concepts/:examId/:subjectId';
  static String notesConceptsFor(String examId, String subjectId) =>
      '/notes/concepts/$examId/$subjectId';

  /// Create Notes configuration for one topic.
  static const notesCreate = '/notes/create/:examId/:topicId';
  static String notesCreateFor(String examId, String topicId) =>
      '/notes/create/$examId/${Uri.encodeComponent(topicId)}';

  /// A saved note; the StudyNote may be passed as `extra` to skip a fetch.
  static const noteView = '/notes/view/:noteId';
  static String noteViewFor(String noteId) =>
      '/notes/view/${Uri.encodeComponent(noteId)}';

  /// Curated outline (chapters → sections) of one unit.
  static const notesOutline = '/notes/outline/:examId/:unitId';
  static String notesOutlineFor(String examId, String unitId) =>
      '/notes/outline/${Uri.encodeComponent(examId)}/${Uri.encodeComponent(unitId)}';

  /// One outline section; language and learning mode as query parameters.
  static const notesSection =
      '/notes/outline/:examId/:unitId/:chapterId/:sectionId';
  static String notesSectionPath(
    String examId,
    String unitId,
    String chapterId,
    String sectionId, {
    required String language,
    required String mode,
  }) => Uri(
    path:
        '${notesOutlineFor(examId, unitId)}/'
        '${Uri.encodeComponent(chapterId)}/${Uri.encodeComponent(sectionId)}',
    queryParameters: {'language': language, 'mode': mode},
  ).toString();

  /// Syllabus learning path of one subject, e.g. `/notes/path/ibps_so_it/professional_it`.
  static const notesPath = '/notes/path/:examId/:subjectId';
  static String notesPathFor(String examId, String subjectId) =>
      '/notes/path/$examId/$subjectId';

  /// Quick revision / flashcards of a saved note (StudyNote as `extra`).
  static const noteRevision = '/notes/revision/:noteId';
  static String noteRevisionFor(String noteId) =>
      '/notes/revision/${Uri.encodeComponent(noteId)}';
  static const noteFlashcards = '/notes/flashcards/:noteId';
  static String noteFlashcardsFor(String noteId) =>
      '/notes/flashcards/${Uri.encodeComponent(noteId)}';

  static const publicRoutes = {
    splash,
    onboarding,
    login,
    register,
    forgotPassword,
  };
}
