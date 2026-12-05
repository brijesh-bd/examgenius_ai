import 'package:flutter/material.dart';

import '../../features/admin_audit/presentation/screens/syllabus_audit_screen.dart';
import '../../features/current_affairs/presentation/screens/current_affairs_screen.dart';
import '../../features/learn_practice/presentation/screens/learn_practice_screen.dart';
import '../../features/learn_practice/presentation/screens/learn_session_screen.dart';

import 'package:flutter_riverpod/flutter_riverpod.dart';
import 'package:go_router/go_router.dart';

import '../../features/authentication/presentation/providers/auth_providers.dart';
import '../../features/authentication/presentation/screens/login_screen.dart';
import '../../features/authentication/presentation/screens/forgot_password_screen.dart';
import '../../features/authentication/presentation/screens/register_screen.dart';
import '../../features/dashboard/presentation/screens/dashboard_screen.dart';
import '../../features/dashboard/presentation/screens/exam_selection_screen.dart';
import '../../features/onboarding/onboarding_screen.dart';
import '../../features/question_generator/domain/generated_question.dart';
import '../../features/practice_test/domain/practice_models.dart';
import '../../features/practice_test/domain/practice_result.dart';
import '../../features/practice_test/presentation/screens/answer_review_screen.dart';
import '../../features/practice_test/presentation/screens/practice_result_screen.dart';
import '../../features/practice_test/presentation/screens/practice_test_screen.dart';
import '../../features/library/presentation/screens/category_library_screen.dart';
import '../../features/library/presentation/screens/library_screen.dart';
import '../../features/question_generator/presentation/screens/preparation_screen.dart';
import '../../features/shell/coming_soon_screen.dart';
import '../../features/shell/main_shell.dart';
import '../../features/shell/profile_screen.dart';
import '../../features/subscription/presentation/screens/plans_screen.dart';
import '../../features/splash/splash_screen.dart';
import '../../features/study_notes/domain/study_note.dart';
import '../../features/study_notes/presentation/providers/study_notes_providers.dart';
import '../../features/study_notes/presentation/screens/category_notes_screen.dart';
import '../../features/study_notes/presentation/screens/learning_path_screen.dart';
import '../../features/study_notes/presentation/screens/note_view_screen.dart';
import '../../features/study_notes/presentation/screens/notes_studio_screen.dart';
import '../../features/study_notes/presentation/providers/notes_studio_providers.dart';
import '../../features/question_generator/domain/concept_hierarchy.dart'
    show conceptSubjectOf;
import '../../features/study_notes/presentation/screens/revision_screens.dart';
import '../../features/study_notes/presentation/screens/outline_screen.dart';
import '../../features/study_notes/presentation/screens/section_reader_screen.dart';
import '../../features/study_notes/domain/note_outline.dart';
import '../../features/mock_test/presentation/screens/mock_setup_screen.dart';
import '../../features/mock_test/presentation/screens/mock_test_dashboard_screen.dart';
import '../../features/mock_test/presentation/screens/mock_exam_screen.dart';
import '../../features/mock_test/presentation/screens/mock_instructions_screen.dart';
import '../../features/mock_test/presentation/screens/mock_result_screen.dart';
import '../../features/mock_test/presentation/screens/mock_review_screen.dart';
import '../../features/quick_revision/domain/revision_models.dart';
import '../../features/quick_revision/presentation/screens/quick_revision_screen.dart';
import '../../features/quick_revision/presentation/screens/revision_library_screen.dart';
import '../../features/quick_revision/presentation/screens/revision_reader_screen.dart';
import '../../features/admin/presentation/providers/admin_providers.dart';
import '../../features/admin/presentation/screens/admin_paper_screens.dart';
import '../../features/admin/presentation/screens/admin_screens.dart';
import 'app_routes.dart';

final _rootKey = GlobalKey<NavigatorState>(debugLabel: 'root');

final appRouterProvider = Provider<GoRouter>((ref) {
  // Re-run redirects whenever login state changes, without rebuilding GoRouter.
  final authChanges = ValueNotifier<bool>(ref.read(sessionProvider) != null);
  ref.listen(sessionProvider, (_, user) => authChanges.value = user != null);
  ref.onDispose(authChanges.dispose);

  final router = GoRouter(
    navigatorKey: _rootKey,
    initialLocation: AppRoutes.splash,
    refreshListenable: authChanges,
    redirect: (context, state) {
      final loc = state.matchedLocation;
      if (loc == AppRoutes.splash) return null; // splash decides itself
      final loggedIn = authChanges.value;
      final isPublic = AppRoutes.publicRoutes.contains(loc);
      if (!loggedIn && !isPublic) return AppRoutes.login;
      if (loggedIn && isPublic) return AppRoutes.home;
      // Admin pages: once the server has said "not an admin", send students
      // home. While the check is loading, AdminGate shows the page's own
      // guard; every admin API is enforced on the server regardless.
      if (loc.startsWith('/admin')) {
        final access = ref.read(adminAccessProvider).value;
        if (access != null && !access.isAdmin) return AppRoutes.home;
      }
      return null;
    },
    routes: [
      GoRoute(path: AppRoutes.splash, builder: (_, _) => const SplashScreen()),
      GoRoute(
        path: AppRoutes.onboarding,
        pageBuilder: (_, s) => _fade(s, const OnboardingScreen()),
      ),
      GoRoute(
        path: AppRoutes.login,
        pageBuilder: (_, s) => _fade(s, const LoginScreen()),
      ),
      GoRoute(
        path: AppRoutes.register,
        builder: (_, _) => const RegisterScreen(),
      ),
      GoRoute(
        path: AppRoutes.forgotPassword,
        builder: (_, _) => const ForgotPasswordScreen(),
      ),
      GoRoute(
        path: AppRoutes.profile,
        parentNavigatorKey: _rootKey,
        builder: (_, _) => const ProfileScreen(),
      ),
      GoRoute(
        path: AppRoutes.comingSoon,
        parentNavigatorKey: _rootKey,
        builder: (_, s) =>
            ComingSoonScreen(title: s.uri.queryParameters['title']),
      ),
      GoRoute(
        path: AppRoutes.exams,
        parentNavigatorKey: _rootKey,
        builder: (_, s) => ExamSelectionScreen(
          categoryId: s.pathParameters['categoryId'] ?? '',
        ),
      ),
      GoRoute(
        path: AppRoutes.syllabus,
        parentNavigatorKey: _rootKey,
        builder: (_, s) =>
            PreparationScreen(examId: s.pathParameters['examId'] ?? ''),
      ),
      GoRoute(
        path: AppRoutes.prepare,
        parentNavigatorKey: _rootKey,
        builder: (_, s) =>
            PreparationScreen(categoryId: s.pathParameters['categoryId'] ?? ''),
      ),
      GoRoute(
        path: AppRoutes.generatedQuestions,
        parentNavigatorKey: _rootKey,
        builder: (_, s) => PracticeTestScreen(
          source: s.extra is GenerationRequest
              ? GenerateSource(s.extra as GenerationRequest)
              : null,
        ),
      ),
      GoRoute(
        path: AppRoutes.practiceRetry,
        parentNavigatorKey: _rootKey,
        builder: (_, s) => PracticeTestScreen(
          source: s.extra is RetrySource ? s.extra as RetrySource : null,
        ),
      ),
      GoRoute(
        path: AppRoutes.libraryPractice,
        parentNavigatorKey: _rootKey,
        builder: (_, s) => PracticeTestScreen(
          source: s.extra is LibrarySetSource
              ? s.extra as LibrarySetSource
              : null,
        ),
      ),
      GoRoute(
        path: AppRoutes.analytics,
        redirect: (_, _) => AppRoutes.revision,
      ),
      GoRoute(
        path: AppRoutes.revisionRead,
        parentNavigatorKey: _rootKey,
        builder: (_, s) => RevisionReaderScreen(
          revisionKey: s.extra is RevisionKey ? s.extra as RevisionKey : null,
          preloaded: s.extra is RevisionCopy ? s.extra as RevisionCopy : null,
        ),
      ),
      GoRoute(
        path: AppRoutes.syllabusAudit,
        parentNavigatorKey: _rootKey,
        builder: (_, _) => const SyllabusAuditScreen(),
      ),
      GoRoute(
        path: AppRoutes.adminDashboard,
        parentNavigatorKey: _rootKey,
        builder: (_, _) => const AdminDashboardScreen(),
      ),
      GoRoute(
        path: AppRoutes.adminUsers,
        parentNavigatorKey: _rootKey,
        builder: (_, _) => const AdminUsersScreen(),
      ),
      GoRoute(
        path: AppRoutes.adminPatterns,
        parentNavigatorKey: _rootKey,
        builder: (_, _) => const AdminPatternsScreen(),
      ),
      GoRoute(
        path: AppRoutes.adminActivity,
        parentNavigatorKey: _rootKey,
        builder: (_, _) => const AdminActivityScreen(),
      ),
      GoRoute(
        path: AppRoutes.adminPapers,
        parentNavigatorKey: _rootKey,
        builder: (_, _) => const AdminPaperBankScreen(),
      ),
      GoRoute(
        path: AppRoutes.adminPaperPreview,
        parentNavigatorKey: _rootKey,
        builder: (_, s) =>
            AdminPaperPreviewScreen(paperId: s.pathParameters['paperId']!),
      ),
      GoRoute(
        path: AppRoutes.adminPaperJobs,
        parentNavigatorKey: _rootKey,
        builder: (_, _) => const AdminPaperJobsScreen(),
      ),
      GoRoute(
        path: AppRoutes.adminPaperAutomation,
        parentNavigatorKey: _rootKey,
        builder: (_, _) => const AdminPaperAutomationScreen(),
      ),
      GoRoute(
        path: AppRoutes.currentAffairs,
        parentNavigatorKey: _rootKey,
        builder: (_, _) => const CurrentAffairsScreen(),
      ),
      GoRoute(
        path: AppRoutes.mockTests,
        parentNavigatorKey: _rootKey,
        builder: (_, _) => const MockTestDashboardScreen(),
      ),
      GoRoute(
        path: AppRoutes.mockSetup,
        parentNavigatorKey: _rootKey,
        builder: (_, s) => MockSetupScreen(
          kind: s.extra is MockKind ? s.extra as MockKind : null,
        ),
      ),
      GoRoute(
        path: AppRoutes.mockInstructions,
        parentNavigatorKey: _rootKey,
        builder: (_, s) => MockInstructionsScreen(
          args: s.extra is MockInstructionsArgs
              ? s.extra as MockInstructionsArgs
              : null,
        ),
      ),
      GoRoute(
        path: AppRoutes.mockExam,
        parentNavigatorKey: _rootKey,
        builder: (_, s) => MockExamScreen(
          session: s.extra is PracticeSession
              ? s.extra as PracticeSession
              : null,
        ),
      ),
      GoRoute(
        path: AppRoutes.mockResult,
        parentNavigatorKey: _rootKey,
        builder: (_, s) => MockResultScreen(
          args: s.extra is MockResultArgs ? s.extra as MockResultArgs : null,
        ),
      ),
      GoRoute(
        path: AppRoutes.mockReview,
        parentNavigatorKey: _rootKey,
        builder: (_, s) => MockReviewScreen(
          result: s.extra is PracticeResult ? s.extra as PracticeResult : null,
        ),
      ),
      GoRoute(
        path: AppRoutes.learnSession,
        parentNavigatorKey: _rootKey,
        builder: (_, s) =>
            LearnSessionScreen(sessionId: s.pathParameters['sessionId'] ?? ''),
      ),
      GoRoute(
        path: AppRoutes.mockTest,
        parentNavigatorKey: _rootKey,
        builder: (_, s) => PracticeTestScreen(
          source: s.extra is PreparedSource ? s.extra as PreparedSource : null,
        ),
      ),
      GoRoute(
        path: AppRoutes.practiceResult,
        parentNavigatorKey: _rootKey,
        builder: (_, s) => PracticeResultScreen(
          result: s.extra is PracticeResult ? s.extra as PracticeResult : null,
        ),
      ),
      GoRoute(
        path: AppRoutes.plans,
        parentNavigatorKey: _rootKey,
        builder: (_, _) => const PlansScreen(),
      ),
      GoRoute(
        path: AppRoutes.practiceReview,
        parentNavigatorKey: _rootKey,
        builder: (_, s) => AnswerReviewScreen(
          result: s.extra is PracticeResult ? s.extra as PracticeResult : null,
        ),
      ),
      // AI Study Notes: one progressive screen (category → exam → subject →
      // syllabus → overview → generate). Older paths open it preselected.
      GoRoute(
        path: AppRoutes.notes,
        parentNavigatorKey: _rootKey,
        builder: (_, _) => const NotesStudioScreen(),
      ),
      GoRoute(
        path: AppRoutes.notesExams,
        parentNavigatorKey: _rootKey,
        builder: (_, s) => NotesStudioScreen(
          args: _studio(category: s.pathParameters['categoryId']),
        ),
      ),
      GoRoute(
        path: AppRoutes.notesTopics,
        parentNavigatorKey: _rootKey,
        builder: (_, s) =>
            NotesStudioScreen(args: _studio(exam: s.pathParameters['examId'])),
      ),
      GoRoute(
        path: AppRoutes.notesConcepts,
        parentNavigatorKey: _rootKey,
        builder: (_, s) => NotesStudioScreen(
          args: _studio(
            exam: s.pathParameters['examId'],
            subject: s.pathParameters['subjectId'],
          ),
        ),
      ),
      GoRoute(
        path: AppRoutes.notesCreate,
        parentNavigatorKey: _rootKey,
        builder: (_, s) {
          final topic = s.pathParameters['topicId'] ?? '';
          return NotesStudioScreen(
            args: _studio(
              exam: s.pathParameters['examId'],
              // "Study next" links carry a topic or node id: its subject.
              subject: conceptSubjectOf(topic) ?? topic.split('.').first,
              target: topic,
              language: s.extra is NotesPrefill
                  ? (s.extra as NotesPrefill).language
                  : null,
            ),
          );
        },
      ),
      GoRoute(
        path: AppRoutes.noteView,
        parentNavigatorKey: _rootKey,
        builder: (_, s) => NoteViewScreen(
          noteId: s.pathParameters['noteId'] ?? '',
          initial: s.extra is StudyNote ? s.extra as StudyNote : null,
        ),
      ),
      GoRoute(
        path: AppRoutes.notesOutline,
        parentNavigatorKey: _rootKey,
        builder: (_, s) => OutlineScreen(
          examId: s.pathParameters['examId'] ?? '',
          unitId: s.pathParameters['unitId'] ?? '',
        ),
      ),
      GoRoute(
        path: AppRoutes.notesSection,
        parentNavigatorKey: _rootKey,
        builder: (_, s) {
          final q = s.uri.queryParameters;
          return SectionReaderScreen(
            outlineKey: (
              examId: s.pathParameters['examId'] ?? '',
              unitId: s.pathParameters['unitId'] ?? '',
              language: q['language'] == 'hi' ? 'hi' : 'en',
              mode: LearningMode.values.firstWhere(
                (m) => m.wire == q['mode'],
                orElse: () => LearningMode.complete,
              ),
            ),
            section: (
              chapterId: s.pathParameters['chapterId'] ?? '',
              sectionId: s.pathParameters['sectionId'] ?? '',
            ),
          );
        },
      ),
      GoRoute(
        path: AppRoutes.notesPath,
        parentNavigatorKey: _rootKey,
        builder: (_, s) => LearningPathScreen(
          examId: s.pathParameters['examId'] ?? '',
          subjectId: s.pathParameters['subjectId'] ?? '',
        ),
      ),
      GoRoute(
        path: AppRoutes.noteRevision,
        parentNavigatorKey: _rootKey,
        builder: (_, s) => QuickRevisionScreen(
          noteId: s.pathParameters['noteId'] ?? '',
          initial: s.extra is StudyNote ? s.extra as StudyNote : null,
        ),
      ),
      GoRoute(
        path: AppRoutes.noteFlashcards,
        parentNavigatorKey: _rootKey,
        builder: (_, s) => FlashcardsScreen(
          noteId: s.pathParameters['noteId'] ?? '',
          initial: s.extra is StudyNote ? s.extra as StudyNote : null,
        ),
      ),
      StatefulShellRoute.indexedStack(
        builder: (_, _, shell) => MainShell(shell: shell),
        branches: [
          _branch(AppRoutes.home, const DashboardScreen()),
          _branch(AppRoutes.practice, const LearnPracticeScreen()),
          StatefulShellBranch(
            routes: [
              GoRoute(
                path: AppRoutes.savedPractice,
                builder: (_, _) => const LibraryScreen(),
                routes: [
                  GoRoute(
                    path: AppRoutes.libraryRevision,
                    builder: (_, s) => RevisionLibraryScreen(
                      category: s.pathParameters['category'] ?? '',
                    ),
                  ),
                  GoRoute(
                    path: AppRoutes.libraryNotes,
                    builder: (_, s) => CategoryNotesScreen(
                      category: s.pathParameters['category'] ?? '',
                    ),
                  ),
                  GoRoute(
                    path: AppRoutes.libraryCategory,
                    builder: (_, s) => CategoryLibraryScreen(
                      category: s.pathParameters['category'] ?? '',
                    ),
                  ),
                ],
              ),
            ],
          ),
          _branch(AppRoutes.revision, const QuickRevisionHomeScreen()),
        ],
      ),
    ],
  );
  ref.onDispose(router.dispose);
  return router;
});

StatefulShellBranch _branch(String path, Widget screen) => StatefulShellBranch(
  routes: [GoRoute(path: path, builder: (_, _) => screen)],
);

CustomTransitionPage<void> _fade(GoRouterState state, Widget child) =>
    CustomTransitionPage(
      key: state.pageKey,
      child: child,
      transitionDuration: const Duration(milliseconds: 400),
      transitionsBuilder: (_, animation, _, child) =>
          FadeTransition(opacity: animation, child: child),
    );

/// Helper so screens open placeholder modules consistently.
extension ComingSoonNav on BuildContext {
  void openComingSoon(String title) => push(
    Uri(
      path: AppRoutes.comingSoon,
      queryParameters: {'title': title},
    ).toString(),
  );
}

/// Preselection for the AI Study Notes screen from an older notes path.
NotesStudioArgs _studio({
  String? category,
  String? exam,
  String? subject,
  String? target,
  String? language,
}) => (
  categoryId: category,
  examId: exam,
  subjectId: subject,
  targetId: target,
  language: language,
);
