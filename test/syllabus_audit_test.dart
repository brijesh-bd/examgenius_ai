import 'package:examgenius_ai/features/admin_audit/data/audit_repositories.dart';
import 'package:examgenius_ai/features/admin_audit/domain/audit_models.dart';
import 'package:examgenius_ai/features/admin_audit/presentation/providers/audit_providers.dart';
import 'package:examgenius_ai/features/admin_audit/presentation/screens/syllabus_audit_screen.dart';
import 'package:examgenius_ai/l10n/app_localizations.dart';
import 'package:flutter/material.dart';
import 'package:flutter_riverpod/flutter_riverpod.dart';
import 'package:flutter_test/flutter_test.dart';

Future<void> _pump(WidgetTester tester, {String locale = 'en'}) async {
  tester.view.physicalSize = const Size(360, 800) * 3;
  tester.view.devicePixelRatio = 3;
  addTearDown(tester.view.reset);
  await tester.pumpWidget(
    ProviderScope(
      overrides: [
        auditRepositoryProvider.overrideWithValue(MockAuditRepository()),
      ],
      child: MaterialApp(
        locale: Locale(locale),
        localizationsDelegates: AppLocalizations.localizationsDelegates,
        supportedLocales: AppLocalizations.supportedLocales,
        home: const SyllabusAuditScreen(),
      ),
    ),
  );
  await tester.pumpAndSettle();
}

void main() {
  test('detail JSON: issue sections, duplicates and unknown sources parse', () {
    final d = AuditDetail.fromJson({
      'counts': {'chapters': 1},
      'status': {'official': 1},
      'chapters': [],
      'duplicates': [
        {
          'title': 'Same',
          'nodeIds': ['a', 'b'],
        },
      ],
      'retired': [
        {
          'nodeId': 'x',
          'titleEn': 'Old',
          'titleHi': 'पुराना',
          'replacedBy': 'y',
        },
      ],
      'unknownSources': ['zz'],
    });
    expect(d.sections['duplicates']!.single.nodeId, 'a  ·  b');
    expect(d.sections['retired']!.single.extra, '→ y');
    expect(d.problems, ['unknown source: zz']);
    for (final k in AuditDetail.sectionKeys) {
      expect(d.sections.containsKey(k), isTrue, reason: k);
    }
  });

  testWidgets('overview → filter → detail with issue sections and sources', (
    tester,
  ) async {
    await _pump(tester);
    expect(find.text('SSC CGL · General Awareness'), findsOneWidget);
    expect(find.text('IBPS PO · General Awareness'), findsOneWidget);
    expect(tester.takeException(), isNull);

    await tester.tap(find.text('BANKING'));
    await tester.pumpAndSettle();
    expect(find.text('SSC CGL · General Awareness'), findsNothing);

    await tester.tap(find.text('IBPS PO · General Awareness'));
    await tester.pumpAndSettle();
    expect(find.text('Mapped chapters'), findsOneWidget);
    await tester.scrollUntilVisible(
      find.byKey(const ValueKey('section_titleProblems')),
      200,
    );
    await tester.tap(find.byKey(const ValueKey('section_titleProblems')));
    await tester.pumpAndSettle();
    expect(find.textContaining('hi_not_devanagari'), findsOneWidget);
    await tester.scrollUntilVisible(find.text('SSC CGL 2026 notice'), 200);
    expect(find.textContaining('Official notification'), findsOneWidget);
  });

  testWidgets('Hindi labels render without overflow', (tester) async {
    await _pump(tester, locale: 'hi');
    expect(find.text('पाठ्यक्रम ऑडिट'), findsOneWidget);
    expect(tester.takeException(), isNull);
  });

  test('mock backend never shows admin tools', () async {
    final c = ProviderContainer();
    addTearDown(c.dispose);
    expect(await c.read(isAdminProvider.future), isFalse);
  });
}
