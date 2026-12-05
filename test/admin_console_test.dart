import 'package:examgenius_ai/core/theme/app_theme.dart';
import 'package:examgenius_ai/features/admin/data/admin_repositories.dart';
import 'package:examgenius_ai/features/admin/domain/admin_models.dart';
import 'package:examgenius_ai/features/admin/presentation/providers/admin_providers.dart';
import 'package:examgenius_ai/features/admin/presentation/screens/admin_screens.dart';
import 'package:examgenius_ai/features/authentication/domain/student_user.dart';
import 'package:examgenius_ai/l10n/app_localizations.dart';
import 'package:flutter/material.dart';
import 'package:flutter_riverpod/flutter_riverpod.dart';
import 'package:flutter_test/flutter_test.dart';

Future<MockAdminRepository> _pump(
  WidgetTester tester,
  Widget home, {
  String role = 'super_admin',
  List<String> permissions = const [],
}) async {
  tester.view.physicalSize = const Size(360, 800) * 3;
  tester.view.devicePixelRatio = 3;
  addTearDown(tester.view.reset);
  final repo = MockAdminRepository(role: role, permissions: permissions);
  await tester.pumpWidget(
    ProviderScope(
      overrides: [
        adminRepositoryProvider.overrideWithValue(repo),
        adminAccessProvider.overrideWith(
          (ref) async => AdminAccess(role: role, permissions: permissions),
        ),
      ],
      child: MaterialApp(
        theme: AppTheme.light,
        localizationsDelegates: AppLocalizations.localizationsDelegates,
        supportedLocales: AppLocalizations.supportedLocales,
        home: home,
      ),
    ),
  );
  await tester.pumpAndSettle();
  return repo;
}

void main() {
  test('StudentUser parses role fields and stays compatible', () {
    final old = StudentUser.fromJson({
      'id': 'a',
      'name': 'A',
      'mobile': '9876543210',
    });
    expect(old.role, 'user');
    expect(old.isAdmin, isFalse);
    final legacy = StudentUser.fromJson({
      'id': 'a',
      'name': 'A',
      'mobile': '9876543210',
      'isAdmin': true,
    });
    expect(legacy.isAdmin, isTrue);
    expect(legacy.isSuperAdmin, isFalse);
    final s = StudentUser.fromJson({
      'id': 'a',
      'name': 'A',
      'mobile': '9876543210',
      'role': 'super_admin',
      'permissions': ['users'],
    });
    expect(s.isSuperAdmin, isTrue);
    final round = StudentUser.fromJson(s.toJson());
    expect(round.role, 'super_admin');
    expect(round.permissions, ['users']);
  });

  test('AdminAccess.can respects role and permissions', () {
    const a = AdminAccess(role: 'admin', permissions: ['papers']);
    expect(a.can('papers'), isTrue);
    expect(a.can('users'), isFalse);
    expect(const AdminAccess(role: 'super_admin').can('users'), isTrue);
    expect(AdminAccess.none.isAdmin, isFalse);
  });

  testWidgets('students see the access-denied state', (tester) async {
    await _pump(tester, const AdminDashboardScreen(), role: 'user');
    expect(find.byKey(const Key('adminDenied')), findsOneWidget);
    expect(find.text('Registered users'), findsNothing);
  });

  testWidgets('super admin dashboard shows live stats and every module', (
    tester,
  ) async {
    await _pump(tester, const AdminDashboardScreen());
    expect(find.text('Registered users'), findsOneWidget);
    for (final k in ['adminUsersEntry', 'adminPatternsEntry']) {
      await tester.scrollUntilVisible(find.byKey(Key(k)), 200);
      expect(find.byKey(Key(k)), findsOneWidget);
    }
    await tester.scrollUntilVisible(
      find.byKey(const Key('adminAuditEntry')),
      200,
    );
    expect(find.byKey(const Key('adminAuditEntry')), findsOneWidget);
    expect(tester.takeException(), isNull);
  });

  testWidgets('limited admin sees only assigned modules', (tester) async {
    await _pump(
      tester,
      const AdminDashboardScreen(),
      role: 'admin',
      permissions: ['papers'],
    );
    await tester.scrollUntilVisible(find.text('Open student app'), 200);
    expect(find.text('Syllabus audit'), findsOneWidget);
    expect(find.byKey(const Key('adminUsersEntry')), findsNothing);
    expect(find.byKey(const Key('adminPatternsEntry')), findsNothing);
    expect(find.byKey(const Key('adminAuditEntry')), findsNothing);
  });

  testWidgets('limited admin is denied the users page', (tester) async {
    await _pump(
      tester,
      const AdminUsersScreen(),
      role: 'admin',
      permissions: ['papers'],
    );
    expect(find.byKey(const Key('adminDenied')), findsOneWidget);
  });

  testWidgets('super admin promotes a student to Admin with permissions', (
    tester,
  ) async {
    final repo = await _pump(tester, const AdminUsersScreen());
    expect(find.text('Ravi Kumar'), findsOneWidget);
    await tester.tap(
      find.descendant(
        of: find.byKey(const Key('adminUser_u2')),
        matching: find.byTooltip('Manage user'),
      ),
    );
    await tester.pumpAndSettle();
    await tester.tap(find.byKey(const Key('adminMakeAdmin')));
    await tester.pumpAndSettle();
    await tester.tap(find.byKey(const Key('perm_papers')));
    await tester.tap(find.byKey(const Key('adminSavePerms')));
    await tester.pumpAndSettle();
    final u = (await repo.users(
      const AdminUserQuery(text: 'Ravi'),
    )).items.single;
    expect(u.role, 'admin');
    expect(u.permissions, ['papers']);
    expect(find.text('Saved'), findsOneWidget);
    expect(tester.takeException(), isNull);
  });

  testWidgets('search filters users', (tester) async {
    await _pump(tester, const AdminUsersScreen());
    await tester.enterText(find.byKey(const Key('adminUserSearch')), 'Neha');
    await tester.testTextInput.receiveAction(TextInputAction.search);
    await tester.pumpAndSettle();
    expect(find.text('Neha Singh'), findsOneWidget);
    expect(find.text('Ravi Kumar'), findsNothing);
  });

  testWidgets('patterns page shows ready and pending stages', (tester) async {
    await _pump(tester, const AdminPatternsScreen());
    expect(find.textContaining('Ready for full-length mocks'), findsOneWidget);
    expect(find.textContaining('Marking scheme not verified'), findsOneWidget);
  });
}
