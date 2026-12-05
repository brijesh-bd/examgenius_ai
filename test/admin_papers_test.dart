import 'package:examgenius_ai/core/theme/app_theme.dart';
import 'package:examgenius_ai/features/admin/data/admin_repositories.dart';
import 'package:examgenius_ai/features/admin/data/paper_repositories.dart';
import 'package:examgenius_ai/features/admin/domain/admin_models.dart';
import 'package:examgenius_ai/features/admin/domain/paper_models.dart';
import 'package:examgenius_ai/features/admin/presentation/providers/admin_providers.dart';
import 'package:examgenius_ai/features/admin/presentation/screens/admin_paper_screens.dart';
import 'package:examgenius_ai/l10n/app_localizations.dart';
import 'package:flutter/material.dart';
import 'package:flutter_riverpod/flutter_riverpod.dart';
import 'package:flutter_test/flutter_test.dart';
import 'package:go_router/go_router.dart';

Future<MockPaperAdminRepository> _pump(
  WidgetTester tester,
  String initial, {
  String role = 'super_admin',
  List<String> permissions = const [],
}) async {
  tester.view.physicalSize = const Size(400, 900) * 3;
  tester.view.devicePixelRatio = 3;
  addTearDown(tester.view.reset);
  final repo = MockPaperAdminRepository();
  final router = GoRouter(
    initialLocation: initial,
    routes: [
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
        paperAdminRepositoryProvider.overrideWithValue(repo),
        adminRepositoryProvider.overrideWithValue(
          MockAdminRepository(role: role),
        ),
        adminAccessProvider.overrideWith(
          (ref) async => AdminAccess(role: role, permissions: permissions),
        ),
      ],
      child: MaterialApp.router(
        theme: AppTheme.light,
        routerConfig: router,
        localizationsDelegates: AppLocalizations.localizationsDelegates,
        supportedLocales: AppLocalizations.supportedLocales,
      ),
    ),
  );
  await tester.pumpAndSettle();
  return repo;
}

void main() {
  test('paper JSON: summary counts, detail lists, statuses', () {
    final d = PaperDetail.fromJson({
      'id': 'p1',
      'title': 'T',
      'status': 'pending_review',
      'totalQuestions': 1,
      'durationMinutes': 60,
      'validation': {
        'passed': false,
        'errors': [
          {'code': 'COUNT_MISMATCH', 'message': 'x', 'index': 0},
        ],
        'warnings': [],
      },
      'questions': [
        {
          'bankId': 'b',
          'question': 'Q?',
          'options': ['a', 'b'],
          'correctIndex': 1,
          'explanation': 'e',
          'marks': 2,
          'negative': 0.5,
        },
      ],
    });
    expect(d.summary.status, PaperStatus.pendingReview);
    expect(d.summary.errorCount, 1);
    expect(d.errors.single.index, 0);
    expect(d.questions.single.correctIndex, 1);
    expect(
      PaperSummary.fromJson({
        'id': 'x',
        'validation': {'errors': 3, 'warnings': 1},
      }).errorCount,
      3,
    );
    expect(PaperStatus.published.editable, isFalse);
    expect(PaperStatus.failed.editable, isTrue);
  });

  testWidgets('students cannot open the paper bank', (tester) async {
    await _pump(tester, '/admin/papers', role: 'user');
    expect(find.byKey(const Key('adminDenied')), findsOneWidget);
  });

  testWidgets('review flow: pending → approve → publish', (tester) async {
    final repo = await _pump(tester, '/admin/papers');
    expect(find.byKey(const Key('paper_p_pending_review')), findsOneWidget);
    expect(
      find.byKey(const Key('paper_p_published')),
      findsNothing,
      reason: 'filter: pending',
    );
    await tester.tap(find.byKey(const Key('paper_p_pending_review')));
    await tester.pumpAndSettle();

    // Preview shows answer keys, the validation report and review actions.
    expect(find.text('Sample question 1?'), findsOneWidget);
    // DI questions show their chart in the preview (same renderer as students).
    expect(find.byKey(const ValueKey('visual-bar')), findsOneWidget);
    expect(find.text('60% medium (target 50%).'), findsOneWidget);
    expect(
      find.byKey(const Key('paperPublish')),
      findsNothing,
      reason: 'approval first',
    );
    // Approve shows the warnings first; Cancel changes nothing.
    await tester.tap(find.byKey(const Key('paperApprove')));
    await tester.pumpAndSettle();
    expect(find.text('Review 1 warnings'), findsOneWidget);
    expect(find.text('• 60% medium (target 50%).'), findsOneWidget);
    await tester.tap(find.text('Cancel'));
    await tester.pumpAndSettle();
    expect(find.byKey(const Key('paperPublish')), findsNothing);
    expect(
      (await repo.paper('p_pending_review')).summary.status,
      PaperStatus.pendingReview,
    );
    // Acknowledge: approved, and the acknowledged codes reach the server.
    await tester.tap(find.byKey(const Key('paperApprove')));
    await tester.pumpAndSettle();
    await tester.tap(find.byKey(const Key('paperAckConfirm')));
    await tester.pumpAndSettle();
    expect(repo.lastAcknowledged, ['DIFFICULTY_MIX']);
    expect(find.byKey(const Key('paperPublish')), findsOneWidget);
    // Already-acknowledged warnings do not ask again at publication.
    await tester.tap(find.byKey(const Key('paperPublish')));
    await tester.pumpAndSettle();
    expect(find.byKey(const Key('paperAckConfirm')), findsNothing);
    expect(find.byKey(const Key('paperUnpublish')), findsOneWidget);
    expect(
      find.byKey(const Key('paperReplace_0')),
      findsNothing,
      reason: 'published = immutable',
    );
    expect(tester.takeException(), isNull);
  });

  testWidgets('failed paper shows its errors and can replace questions', (
    tester,
  ) async {
    await _pump(tester, '/admin/papers/view/p_failed');
    expect(find.text('Q1 is pending in the question bank.'), findsOneWidget);
    await tester.scrollUntilVisible(
      find.byKey(const Key('paperReplace_0')),
      200,
    );
    expect(find.byKey(const Key('paperReplace_0')), findsOneWidget);
    expect(find.byKey(const Key('paperApprove')), findsNothing);
  });

  testWidgets('reject needs a reason', (tester) async {
    final repo = await _pump(tester, '/admin/papers/view/p_pending_review');
    await tester.tap(find.byKey(const Key('paperReject')));
    await tester.pumpAndSettle();
    await tester.tap(find.byKey(const Key('paperRejectConfirm')));
    await tester.pumpAndSettle();
    expect(
      (await repo.paper('p_pending_review')).summary.status,
      PaperStatus.pendingReview,
    );
    await tester.tap(find.byKey(const Key('paperReject')));
    await tester.pumpAndSettle();
    await tester.enterText(
      find.byKey(const Key('paperRejectReason')),
      'Too easy',
    );
    await tester.tap(find.byKey(const Key('paperRejectConfirm')));
    await tester.pumpAndSettle();
    expect(
      (await repo.paper('p_pending_review')).summary.status,
      PaperStatus.rejected,
    );
  });

  testWidgets('generate sheet queues a job for a verified stage only', (
    tester,
  ) async {
    final repo = await _pump(tester, '/admin/papers');
    await tester.tap(find.byKey(const Key('paperGenerate')));
    await tester.pumpAndSettle();
    await tester.tap(find.byKey(const Key('paperScope')));
    await tester.pumpAndSettle();
    expect(
      find.textContaining('IBPS PO'),
      findsNothing,
      reason: 'unverified pattern hidden',
    );
    await tester.tap(find.textContaining('SSC CGL · Tier 1').last);
    await tester.pumpAndSettle();
    await tester.tap(find.byKey(const Key('paperGenerateConfirm')));
    await tester.pumpAndSettle();
    expect((await repo.jobs(status: 'queued')).length, 1);
  });

  testWidgets('failed jobs show the reason and can be retried', (tester) async {
    final repo = await _pump(tester, '/admin/paper-jobs');
    expect(find.textContaining('INSUFFICIENT_QUESTIONS'), findsOneWidget);
    await tester.tap(find.byKey(const Key('jobRetry_job_failed')));
    await tester.pumpAndSettle();
    expect((await repo.jobs(status: 'queued')).length, 1);
  });

  testWidgets(
    'auto-publish: off by default and only a Super Admin can change it',
    (tester) async {
      await _pump(
        tester,
        '/admin/paper-automation',
        role: 'admin',
        permissions: ['papers'],
      );
      final sw = tester.widget<SwitchListTile>(
        find.byKey(const Key('autopublish_ssc_cgl:tier_1:en')),
      );
      expect(sw.value, isFalse);
      expect(sw.onChanged, isNull);
      final stop = tester.widget<SwitchListTile>(
        find.byKey(const Key('globalAutoPublishDisabled')),
      );
      expect(stop.onChanged, isNull);
      await tester.scrollUntilVisible(
        find.text('Pattern under verification'),
        200,
        scrollable: find.byType(Scrollable).first,
      );
      expect(
        find.text('Pattern under verification'),
        findsOneWidget,
        reason: 'IBPS PO',
      );
    },
  );

  testWidgets('super admin edits replenishment and enables auto-publish', (
    tester,
  ) async {
    final repo = await _pump(tester, '/admin/paper-automation');
    await tester.scrollUntilVisible(
      find.byKey(const Key('autopublish_ssc_cgl:tier_1:en')),
      200,
      scrollable: find.byType(Scrollable).first,
    );
    await tester.tap(find.byKey(const Key('replenish_ssc_cgl:tier_1:en')));
    await tester.pumpAndSettle();
    await tester.tap(find.byKey(const Key('autopublish_ssc_cgl:tier_1:en')));
    await tester.pumpAndSettle();
    // Enabling auto-publish asks for confirmation first.
    expect(find.byKey(const Key('autopublishConfirm')), findsOneWidget);
    await tester.tap(find.byKey(const Key('autopublishConfirm')));
    await tester.pumpAndSettle();
    final save = find.byKey(const Key('saveScope_ssc_cgl:tier_1:en'));
    await tester.scrollUntilVisible(save, 200);
    await tester.tap(save);
    await tester.pumpAndSettle();
    final cfg = (await repo.config()).scopes.first.config;
    expect(cfg.replenishEnabled, isTrue);
    expect(cfg.autoPublish, isTrue);
    expect(tester.takeException(), isNull);
  });
}
