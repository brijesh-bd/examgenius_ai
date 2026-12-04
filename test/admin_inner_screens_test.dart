import 'package:examgenius_ai/core/theme/app_theme.dart';
import 'package:examgenius_ai/features/admin/data/admin_repositories.dart';
import 'package:examgenius_ai/features/admin/data/paper_repositories.dart';
import 'package:examgenius_ai/features/admin/domain/admin_models.dart';
import 'package:examgenius_ai/features/admin/presentation/providers/admin_providers.dart';
import 'package:examgenius_ai/features/admin/presentation/screens/admin_paper_screens.dart';
import 'package:examgenius_ai/features/admin/presentation/screens/admin_screens.dart';
import 'package:examgenius_ai/features/admin_audit/data/audit_repositories.dart';
import 'package:examgenius_ai/features/admin_audit/presentation/providers/audit_providers.dart';
import 'package:examgenius_ai/features/admin_audit/presentation/screens/syllabus_audit_screen.dart';
import 'package:examgenius_ai/l10n/app_localizations.dart';
import 'package:flutter/material.dart';
import 'package:flutter_riverpod/flutter_riverpod.dart';
import 'package:flutter_test/flutter_test.dart';
import 'package:go_router/go_router.dart';

/// Every admin destination (and its detail screens) in the redesigned style.
typedef _Repos = ({MockAdminRepository admin, MockPaperAdminRepository papers});

Future<_Repos> _pump(
  WidgetTester tester,
  String initial, {
  String role = 'super_admin',
  List<String> permissions = const [],
  double width = 360,
  double height = 800,
  double scale = 1,
  bool dark = false,
  String locale = 'en',
}) async {
  tester.view.physicalSize = Size(width, height) * 3;
  tester.view.devicePixelRatio = 3;
  addTearDown(tester.view.reset);
  final admin = MockAdminRepository(role: role, permissions: permissions);
  final papers = MockPaperAdminRepository();
  final router = GoRouter(
    initialLocation: initial,
    routes: [
      GoRoute(path: '/users', builder: (_, _) => const AdminUsersScreen()),
      GoRoute(
        path: '/patterns',
        builder: (_, _) => const AdminPatternsScreen(),
      ),
      GoRoute(
        path: '/activity',
        builder: (_, _) => const AdminActivityScreen(),
      ),
      GoRoute(path: '/audit', builder: (_, _) => const SyllabusAuditScreen()),
      GoRoute(
        path: '/admin/papers',
        builder: (_, _) => const AdminPaperBankScreen(),
      ),
      GoRoute(
        path: '/admin/papers/view/:paperId',
        builder: (_, s) =>
            AdminPaperPreviewScreen(paperId: s.pathParameters['paperId']!),
      ),
      GoRoute(
        path: '/admin/paper-jobs',
        builder: (_, _) => const AdminPaperJobsScreen(),
      ),
      GoRoute(
        path: '/admin/paper-automation',
        builder: (_, _) => const AdminPaperAutomationScreen(),
      ),
    ],
  );
  await tester.pumpWidget(
    ProviderScope(
      overrides: [
        adminRepositoryProvider.overrideWithValue(admin),
        paperAdminRepositoryProvider.overrideWithValue(papers),
        auditRepositoryProvider.overrideWithValue(MockAuditRepository()),
        adminAccessProvider.overrideWith(
          (ref) async => AdminAccess(role: role, permissions: permissions),
        ),
      ],
      child: MaterialApp.router(
        theme: dark ? AppTheme.dark : AppTheme.light,
        locale: Locale(locale),
        routerConfig: router,
        localizationsDelegates: AppLocalizations.localizationsDelegates,
        supportedLocales: AppLocalizations.supportedLocales,
        builder: (context, child) => MediaQuery(
          data: MediaQuery.of(context)
              .copyWith(textScaler: TextScaler.linear(scale)),
          child: child!,
        ),
      ),
    ),
  );
  await tester.pumpAndSettle();
  return (admin: admin, papers: papers);
}

Finder get _list => find.byType(Scrollable).first;

Future<void> _scrollTo(WidgetTester tester, Finder f) async {
  await tester.scrollUntilVisible(f, 200, scrollable: _list);
  await tester.pumpAndSettle();
}

void main() {
  group('Users & roles', () {
    testWidgets('stats come from the overview API; masked mobile in the list', (
      tester,
    ) async {
      final handle = tester.ensureSemantics();
      await _pump(tester, '/users');
      // MockAdminRepository: 3 users, 2 active (30 d), 1 admin, 1 suspended.
      for (final label in [
        'Registered users: 3',
        'Active (30 days): 2',
        'Admins: 1',
        'Suspended: 1',
      ]) {
        expect(find.bySemanticsLabel(label), findsOneWidget, reason: label);
      }
      expect(
        find.textContaining('9123456780'),
        findsNothing,
        reason: 'list masks numbers',
      );
      expect(find.textContaining('91•••••780'), findsOneWidget);
      handle.dispose();
    });

    testWidgets('role and status filters narrow the list', (tester) async {
      await _pump(tester, '/users');
      await tester.tap(find.byKey(const Key('userStatus_suspended')));
      await tester.pumpAndSettle();
      expect(find.text('Neha Singh'), findsOneWidget);
      expect(find.text('Ravi Kumar'), findsNothing);
      await tester.tap(find.byKey(const Key('userStatus_all')));
      await tester.pumpAndSettle();
      await tester.ensureVisible(find.byKey(const Key('userRole_super_admin')));
      await tester.tap(find.byKey(const Key('userRole_super_admin')));
      await tester.pumpAndSettle();
      expect(find.text('Asha Verma'), findsOneWidget);
      expect(find.text('Neha Singh'), findsNothing);
    });

    testWidgets(
      'detail: full account info, suspend with confirmation, history updates',
      (tester) async {
        final repos = await _pump(tester, '/users');
        await tester.tap(find.text('Ravi Kumar'));
        await tester.pumpAndSettle();
        expect(find.text('User details'), findsOneWidget);
        expect(find.text('+91 9123456780'), findsOneWidget);
        expect(find.text('No role or status changes yet'), findsOneWidget);

        await _scrollTo(tester, find.byKey(const Key('detail_status')));
        await tester.tap(find.byKey(const Key('detail_status')));
        await tester.pumpAndSettle();
        expect(
          find.textContaining('will not be able to sign in'),
          findsOneWidget,
        );
        await tester.tap(find.text('Cancel'));
        await tester.pumpAndSettle();
        expect(
          (await repos.admin.users(const AdminUserQuery(text: 'Ravi')))
              .items
              .single
              .suspended,
          isFalse,
        );

        await tester.tap(find.byKey(const Key('detail_status')));
        await tester.pumpAndSettle();
        await tester.tap(find.byKey(const Key('adminConfirm')));
        await tester.pumpAndSettle();
        expect(
          (await repos.admin.users(const AdminUserQuery(text: 'Ravi')))
              .items
              .single
              .suspended,
          isTrue,
        );
        expect(find.text('Saved'), findsOneWidget);
        expect(
          find.text('Account status changed'),
          findsOneWidget,
          reason: 'history reloads',
        );
        expect(find.byKey(const Key('detail_status')), findsOneWidget);
        expect(find.text('Reactivate account'), findsOneWidget);
        expect(tester.takeException(), isNull);
      },
    );

    testWidgets('admin with "View users": read-only, no manage actions', (
      tester,
    ) async {
      await _pump(tester, '/users', role: 'admin', permissions: ['users']);
      expect(find.byTooltip('Manage user'), findsNothing);
      await tester.tap(find.text('Ravi Kumar'));
      await tester.pumpAndSettle();
      expect(
        find.text('Only a Super Admin can change roles or account status.'),
        findsOneWidget,
      );
      expect(find.byKey(const Key('detail_status')), findsNothing);
      expect(
        find.text('Activity history'),
        findsNothing,
        reason: 'audit log is Super Admin only',
      );
    });
  });

  group('Exam patterns', () {
    testWidgets('search, status filter and read-only detail with sections', (
      tester,
    ) async {
      await _pump(tester, '/patterns');
      expect(find.text('SSC CGL'), findsOneWidget);
      expect(find.text('IBPS PO'), findsOneWidget);
      await tester.tap(find.byKey(const Key('patternStatus_pending')));
      await tester.pumpAndSettle();
      expect(find.text('SSC CGL'), findsNothing);
      await tester.tap(find.byKey(const Key('patternStatus_all')));
      await tester.enterText(find.byKey(const Key('patternSearch')), 'cgl');
      await tester.pumpAndSettle();
      expect(find.text('IBPS PO'), findsNothing);

      await tester.tap(find.text('SSC CGL'));
      await tester.pumpAndSettle();
      expect(find.text('SSC CGL — Tier 1'), findsOneWidget);
      expect(
        find.text('−0.5'),
        findsNWidgets(5),
        reason: 'summary + each of 4 sections',
      );
      await _scrollTo(tester, find.text('Quantitative Aptitude'));
      expect(find.text('25 questions'), findsNWidgets(4));
      await _scrollTo(tester, find.text('https://ssc.gov.in'));
      expect(find.byType(Switch), findsNothing, reason: 'no fake controls');
    });
  });

  group('Admin activity', () {
    testWidgets(
      'timeline with from → to, filter by action; Admins are denied',
      (tester) async {
        final repos = await _pump(tester, '/activity');
        expect(find.text('No admin activity yet'), findsOneWidget);
        await repos.admin.setStatus('u2', 'suspended');
        await repos.admin.setRole('u3', 'admin', permissions: ['papers']);
        await tester.drag(_list, const Offset(0, 300));
        await tester.pumpAndSettle();
        expect(
          find.text('Account status changed · Ravi Kumar'),
          findsOneWidget,
        );
        expect(find.text('Role changed · Neha Singh'), findsOneWidget);
        await tester.tap(find.byKey(const Key('activity_change_status')));
        await tester.pumpAndSettle();
        expect(find.text('Role changed · Neha Singh'), findsNothing);
        await tester.enterText(
          find.byKey(const Key('activitySearch')),
          'nobody',
        );
        await tester.pumpAndSettle();
        expect(find.text('Nothing matches these filters'), findsOneWidget);
      },
    );

    testWidgets('limited admin cannot open the activity log', (tester) async {
      await _pump(tester, '/activity', role: 'admin', permissions: ['users']);
      expect(find.byKey(const Key('adminDenied')), findsOneWidget);
    });
  });

  group('Mock Paper Bank', () {
    testWidgets(
      'stats incl. AI budget from the API; search and language filters',
      (tester) async {
        final repos = await _pump(tester, '/admin/papers');
        final budget =
            (await repos.papers.config()).global.monthlyAiQuestionBudget;
        expect(find.text('Used 12'), findsOneWidget);
        expect(find.text('Budget $budget'), findsOneWidget);
        expect(find.text('Remaining ${budget - 12}'), findsOneWidget);
        await _scrollTo(
          tester,
          find.byKey(const Key('paper_p_pending_review')),
        );
        await tester.tap(find.byKey(const Key('paperLang_hi')));
        await tester.pumpAndSettle();
        expect(find.byKey(const Key('paper_p_pending_review')), findsNothing);
        await tester.tap(find.byKey(const Key('paperLang_all')));
        await tester.enterText(
          find.byKey(const Key('paperSearch')),
          'no such paper',
        );
        await tester.pumpAndSettle();
        expect(find.text('No papers here yet'), findsOneWidget);
      },
    );

    testWidgets('preview: errors and warnings in separate, labelled groups', (
      tester,
    ) async {
      await _pump(tester, '/admin/papers/view/p_failed');
      await _scrollTo(tester, find.textContaining('Errors block approval'));
      expect(find.textContaining('Errors block approval'), findsOneWidget);
      await _pump(tester, '/admin/papers/view/p_pending_review');
      await _scrollTo(tester, find.textContaining('Warnings must be reviewed'));
      expect(find.text('1 warnings'), findsOneWidget);
      expect(find.textContaining('Errors block approval'), findsNothing);
    });

    testWidgets('unpublish asks for confirmation', (tester) async {
      final repos = await _pump(tester, '/admin/papers/view/p_published');
      await tester.tap(find.byKey(const Key('paperUnpublish')));
      await tester.pumpAndSettle();
      expect(find.byKey(const Key('paperUnpublishConfirm')), findsOneWidget);
      await tester.tap(find.text('Cancel'));
      await tester.pumpAndSettle();
      expect(
        (await repos.papers.paper('p_published')).summary.status.json,
        'published',
      );
    });
  });

  group('Generation jobs', () {
    testWidgets(
      'totals, exam name instead of scope id, detail sheet with log',
      (tester) async {
        final handle = tester.ensureSemantics();
        await _pump(tester, '/admin/paper-jobs');
        expect(find.bySemanticsLabel('Succeeded: 3'), findsOneWidget);
        expect(find.bySemanticsLabel('Failed jobs: 1'), findsOneWidget);
        expect(
          find.descendant(
            of: find.byKey(const Key('job_job_failed')),
            matching: find.text('Failed'),
          ),
          findsOneWidget,
          reason: 'red status badge',
        );
        await tester.tap(find.byKey(const Key('job_job_failed')));
        await tester.pumpAndSettle();
        expect(find.text('Job details'), findsOneWidget);
        expect(
          find.text('Attempt 3 of 3 stopped: not enough approved questions.'),
          findsOneWidget,
        );
        handle.dispose();
      },
    );
  });

  group('Paper automation', () {
    testWidgets(
      'emergency stop asks before changing; budget shows used and remaining',
      (tester) async {
        final repos = await _pump(tester, '/admin/paper-automation');
        final cfg = await repos.papers.config();
        expect(find.text('Used ${cfg.aiQuestionsThisMonth}'), findsOneWidget);
        expect(
          find.text(
            'Remaining ${cfg.global.monthlyAiQuestionBudget - cfg.aiQuestionsThisMonth}',
          ),
          findsOneWidget,
        );
        await _scrollTo(
          tester,
          find.byKey(const Key('globalAutoPublishDisabled')),
        );
        await tester.tap(find.byKey(const Key('globalAutoPublishDisabled')));
        await tester.pumpAndSettle();
        expect(
          find.textContaining('No paper will be published without an admin'),
          findsOneWidget,
        );
        await tester.tap(find.text('Cancel'));
        await tester.pumpAndSettle();
        expect(
          (await repos.papers.config()).global.autoPublishDisabled,
          isFalse,
        );
        await tester.tap(find.byKey(const Key('globalAutoPublishDisabled')));
        await tester.pumpAndSettle();
        await tester.tap(find.byKey(const Key('adminConfirm')));
        await tester.pumpAndSettle();
        expect(
          (await repos.papers.config()).global.autoPublishDisabled,
          isTrue,
        );
      },
    );

    testWidgets('declining the auto-publish warning leaves it off', (
      tester,
    ) async {
      await _pump(tester, '/admin/paper-automation');
      final sw = find.byKey(const Key('autopublish_ssc_cgl:tier_1:en'));
      await _scrollTo(tester, sw);
      await tester.tap(sw);
      await tester.pumpAndSettle();
      await tester.tap(find.text('Cancel'));
      await tester.pumpAndSettle();
      expect(tester.widget<SwitchListTile>(sw).value, isFalse);
      expect(
        tester
            .widget<FilledButton>(
              find.byKey(const Key('saveScope_ssc_cgl:tier_1:en')),
            )
            .onPressed,
        isNull,
        reason: 'nothing changed',
      );
    });
  });

  group('Syllabus audit', () {
    testWidgets('search narrows exam × subject cards', (tester) async {
      await _pump(tester, '/audit');
      await tester.enterText(find.byKey(const Key('auditSearch')), 'ibps');
      await tester.pumpAndSettle();
      expect(find.text('IBPS PO · General Awareness'), findsOneWidget);
      expect(find.text('SSC CGL · General Awareness'), findsNothing);
    });
  });

  // Small screens, large text, dark mode, Hindi: no overflow on any screen.
  for (final (name, width, scale, dark, locale) in [
    ('320 dp', 320.0, 1.0, false, 'en'),
    ('320 dp, text ×1.3', 320.0, 1.3, false, 'en'),
    ('360 dp dark Hindi', 360.0, 1.0, true, 'hi'),
  ]) {
    for (final route in [
      '/users',
      '/patterns',
      '/activity',
      '/audit',
      '/admin/papers',
      '/admin/papers/view/p_failed',
      '/admin/paper-jobs',
      '/admin/paper-automation',
    ]) {
      testWidgets('no overflow: $route at $name', (tester) async {
        await _pump(
          tester,
          route,
          width: width,
          height: 3000,
          scale: scale,
          dark: dark,
          locale: locale,
        );
        expect(tester.takeException(), isNull);
      });
    }
  }
}
