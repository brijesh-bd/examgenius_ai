import 'package:examgenius_ai/core/routes/app_routes.dart';
import 'package:examgenius_ai/core/theme/app_theme.dart';
import 'package:examgenius_ai/features/admin/data/admin_repositories.dart';
import 'package:examgenius_ai/features/admin/domain/admin_models.dart';
import 'package:examgenius_ai/features/admin/presentation/providers/admin_providers.dart';
import 'package:examgenius_ai/features/admin/presentation/screens/admin_screens.dart';
import 'package:examgenius_ai/l10n/app_localizations.dart';
import 'package:flutter/material.dart';
import 'package:flutter_riverpod/flutter_riverpod.dart';
import 'package:flutter_test/flutter_test.dart';
import 'package:go_router/go_router.dart';

/// Overview with distinct numbers so every figure can be traced to its source.
class _Repo extends MockAdminRepository {
  _Repo({super.role, super.permissions});

  @override
  Future<AdminOverview> overview() async => const AdminOverview(
    usersTotal: 94,
    usersActive30d: 7,
    admins: 2,
    suspended: 5,
    exams: 25,
    patternsTotal: 26,
    patternsVerified: 20,
    patternsAvailable: 18,
    bankApproved: 263,
    bankPending: 109,
    bankRejected: 4,
    mockAttempts: 12,
    mockCompleted: 9,
    aiCalls24h: 31,
    papersPublished: 6,
    papersPending: 8,
    paperJobsFailed: 3,
  );
}

/// Every destination route, so a tap can be checked by where it lands.
const _routes = [
  AppRoutes.adminUsers,
  AppRoutes.adminPapers,
  AppRoutes.adminPaperJobs,
  AppRoutes.adminPaperAutomation,
  AppRoutes.adminPatterns,
  AppRoutes.syllabusAudit,
  AppRoutes.adminActivity,
  AppRoutes.home,
];

Future<GoRouter> _pump(
  WidgetTester tester, {
  String role = 'super_admin',
  List<String> permissions = const [],
  double width = 360,
  double scale = 1,
  bool dark = false,
}) async {
  tester.view.physicalSize = Size(width, 2400) * 3;
  tester.view.devicePixelRatio = 3;
  addTearDown(tester.view.reset);
  final router = GoRouter(
    initialLocation: AppRoutes.adminDashboard,
    routes: [
      GoRoute(
        path: AppRoutes.adminDashboard,
        builder: (_, _) => const AdminDashboardScreen(),
      ),
      for (final r in _routes.where((r) => r != AppRoutes.adminDashboard))
        GoRoute(
          path: r,
          builder: (_, _) => Scaffold(body: Text('at $r')),
        ),
    ],
  );
  await tester.pumpWidget(
    ProviderScope(
      overrides: [
        adminRepositoryProvider.overrideWithValue(
          _Repo(role: role, permissions: permissions),
        ),
        adminAccessProvider.overrideWith(
          (ref) async => AdminAccess(role: role, permissions: permissions),
        ),
      ],
      child: MaterialApp.router(
        theme: dark ? AppTheme.dark : AppTheme.light,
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
  return router;
}

void main() {
  testWidgets('every figure comes from the overview API (no fixed numbers)', (
    tester,
  ) async {
    final handle = tester.ensureSemantics();
    await _pump(tester);
    for (final label in [
      'Registered users: 94',
      'Active (30 days): 7',
      'Admins: 2',
      'Suspended: 5',
      'Exams: 25',
      'Patterns ready / total: 18 / 26',
      'AI calls (24 h): 31',
      'Published: 6',
      'Pending review: 8',
      'Failed jobs: 3',
    ]) {
      expect(find.bySemanticsLabel(label), findsOneWidget, reason: label);
    }
    expect(find.text('263'), findsOneWidget, reason: 'approved questions');
    expect(find.text('109'), findsOneWidget, reason: 'questions to review');
    expect(find.text('71%'), findsOneWidget, reason: '263 of 372 approved');
    expect(find.text('9'), findsOneWidget, reason: 'mocks completed');
    expect(find.text('12'), findsOneWidget, reason: 'mocks started');
    expect(find.text('75% of started mocks completed'), findsOneWidget);
    handle.dispose();
  });

  testWidgets(
    'super admin: role card from the server and all eight destinations, each opening its route',
    (tester) async {
      final router = await _pump(tester);
      expect(find.text('Super Admin'), findsOneWidget);
      expect(find.text('Full Access & Control'), findsOneWidget);
      final cards = {
        'adminUsersEntry': AppRoutes.adminUsers,
        'adminPapersEntry': AppRoutes.adminPapers,
        'adminJobsEntry': AppRoutes.adminPaperJobs,
        'adminAutomationEntry': AppRoutes.adminPaperAutomation,
        'adminPatternsEntry': AppRoutes.adminPatterns,
        'adminSyllabusAuditEntry': AppRoutes.syllabusAudit,
        'adminAuditEntry': AppRoutes.adminActivity,
        'adminStudentAppEntry': AppRoutes.home,
      };
      for (final MapEntry(key: key, value: route) in cards.entries) {
        router.go(AppRoutes.adminDashboard);
        await tester.pumpAndSettle();
        final card = find.byKey(Key(key));
        await tester.scrollUntilVisible(
          card,
          200,
          scrollable: find.byType(Scrollable).first,
        );
        await tester.tap(card);
        await tester.pumpAndSettle();
        expect(find.text('at $route'), findsOneWidget, reason: key);
      }
    },
  );

  testWidgets(
    'admin with assigned permissions: own role card, only the allowed destinations',
    (tester) async {
      await _pump(tester, role: 'admin', permissions: ['papers']);
      expect(find.text('Admin'), findsOneWidget);
      expect(
        find.text('Mock papers'),
        findsOneWidget,
        reason: 'its permission, not "Full Access"',
      );
      expect(find.text('Full Access & Control'), findsNothing);
      await tester.scrollUntilVisible(
        find.byKey(const Key('adminStudentAppEntry')),
        200,
        scrollable: find.byType(Scrollable).first,
      );
      for (final k in [
        'adminPapersEntry',
        'adminJobsEntry',
        'adminAutomationEntry',
        'adminSyllabusAuditEntry',
        'adminStudentAppEntry',
      ]) {
        expect(find.byKey(Key(k)), findsOneWidget, reason: k);
      }
      for (final k in [
        'adminUsersEntry',
        'adminPatternsEntry',
        'adminAuditEntry',
      ]) {
        expect(find.byKey(Key(k)), findsNothing, reason: k);
      }
    },
  );

  testWidgets(
    'students get the access-denied page with a back bar, no dashboard',
    (tester) async {
      await _pump(tester, role: 'user');
      expect(find.byKey(const Key('adminDenied')), findsOneWidget);
      expect(find.byKey(const Key('adminRoleCard')), findsNothing);
      expect(find.byType(AppBar), findsOneWidget);
    },
  );

  for (final (name, width, scale, dark) in [
    ('small phone 320 dp', 320.0, 1.0, false),
    ('small phone, large text', 320.0, 1.3, false),
    ('360 dp dark', 360.0, 1.0, true),
  ]) {
    testWidgets('no overflow or clipping: $name', (tester) async {
      await _pump(tester, width: width, scale: scale, dark: dark);
      expect(tester.takeException(), isNull);
      await tester.scrollUntilVisible(
        find.byKey(const Key('adminStudentAppEntry')),
        300,
        scrollable: find.byType(Scrollable).first,
      );
      expect(tester.takeException(), isNull);
    });
  }
}
