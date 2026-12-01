import 'dart:convert';

import 'package:examgenius_ai/app.dart';
import 'package:examgenius_ai/core/routes/app_routes.dart';
import 'package:examgenius_ai/core/services/preferences_service.dart';
import 'package:examgenius_ai/features/quick_revision/data/mock_revision_repository.dart';
import 'package:examgenius_ai/features/quick_revision/domain/revision_models.dart';
import 'package:examgenius_ai/features/quick_revision/presentation/providers/revision_providers.dart';
import 'package:flutter/material.dart';
import 'package:flutter_riverpod/flutter_riverpod.dart';
import 'package:flutter_test/flutter_test.dart';
import 'package:go_router/go_router.dart';
import 'package:shared_preferences/shared_preferences.dart';

Future<void> _pump(
  WidgetTester tester,
  MockRevisionRepository repo, {
  double width = 400,
  String locale = 'en',
}) async {
  tester.view.physicalSize = Size(width, 900) * 3;
  tester.view.devicePixelRatio = 3;
  addTearDown(tester.view.reset);
  SharedPreferences.setMockInitialValues({
    'onboarding_done': true,
    'session_user': jsonEncode({
      'id': 'u1',
      'name': 'Asha',
      'mobile': '9876543210',
      'email': null,
      'targetExamId': 'ssc_cgl',
    }),
    'locale_code': locale,
  });
  final prefs = await SharedPreferences.getInstance();
  await tester.pumpWidget(
    ProviderScope(
      overrides: [
        sharedPreferencesProvider.overrideWithValue(prefs),
        revisionRepositoryProvider.overrideWithValue(repo),
      ],
      child: const ExamGeniusApp(),
    ),
  );
  await tester.pump(const Duration(seconds: 2));
  await tester.pumpAndSettle();
}

Future<void> _settle(WidgetTester tester) async {
  await tester.pump(const Duration(milliseconds: 500));
  await tester.pumpAndSettle();
}

void main() {
  test('content JSON: every section type parses; unknown kinds fall back', () {
    final c = RevisionCopy.fromJson({
      'id': 'r1',
      'examId': 'ssc_cgl',
      'itemId': 'quant.percentage',
      'chapter': 'Percentage',
      'kind': 'mathematics',
      'language': 'hi',
      'version': 2,
      'status': 'approved',
      'content': {
        'overview': 'o',
        'formulas': [
          {
            'group': 'G',
            'name': 'N',
            'formula': 'P = V/T × 100',
            'meaning': 'm',
            'symbols': [
              {'symbol': 'V', 'meaning': 'value'},
            ],
            'conditions': 'T ≠ 0',
            'example': {
              'problem': 'p',
              'steps': ['a', 'b'],
              'answer': '80%',
            },
            'shortcut': 's',
          },
        ],
        'tables': [
          {
            'title': 't',
            'headers': ['A', 'B'],
            'rows': [
              ['1', '2'],
            ],
          },
        ],
        'timeline': [
          {'when': '1857', 'event': 'Revolt'},
        ],
        'quiz': [
          {
            'question': 'q',
            'options': ['a', 'b', 'c', 'd'],
            'correctIndex': 2,
            'explanation': 'e',
          },
        ],
        'diagram': {
          'title': 'OSI',
          'parts': [
            {'label': 'L1', 'description': 'd'},
          ],
        },
        'lastMinute': ['x'],
      },
    });
    expect(c.kind, RevisionKind.mathematics);
    expect(c.kind.formulaFirst, isTrue);
    expect(c.content.formulas.single.symbols.single.symbol, 'V');
    expect(c.content.formulas.single.exampleSteps, ['a', 'b']);
    expect(c.content.timeline.single.when, '1857');
    expect(c.content.quiz.single.correctIndex, 2);
    expect(c.status, 'approved');
    expect(
      RevisionKind.fromJson('general_awareness'),
      RevisionKind.generalAwareness,
    );
    expect(RevisionKind.fromJson('something_new'), RevisionKind.general);
  });

  testWidgets(
    'Revision tab replaces Analytics; tree → reader with formulas; mark revised; quiz',
    (tester) async {
      final repo = MockRevisionRepository(latency: Duration.zero);
      await _pump(tester, repo);

      expect(find.text('Analytics'), findsNothing);
      await tester.tap(find.text('Revision'));
      await _settle(tester);
      expect(find.text('Quick revision'), findsWidgets);
      expect(find.text('Quantitative Aptitude'), findsOneWidget);
      expect(find.text('Computer Knowledge'), findsOneWidget);

      await tester.tap(find.text('Quantitative Aptitude'));
      await _settle(tester);
      expect(
        find.text('Ready to read'),
        findsOneWidget,
        reason: 'Percentage has a shared copy',
      );
      await tester.tap(find.text('Percentage'));
      await _settle(tester);

      // Textbook page: numbered sections, formula box with meaning / symbols / example / shortcut.
      expect(find.text('Important formulas'), findsWidgets);
      expect(find.text('Percentage = (Value ÷ Total) × 100'), findsOneWidget);
      expect(find.text('Meaning'), findsOneWidget);
      expect(find.text('Symbols'), findsOneWidget);
      expect(find.text('Conditions'), findsOneWidget);
      expect(find.textContaining('Shortcut'), findsOneWidget);
      expect(repo.generateCalls, 0, reason: 'cached copy, no generation');

      // Quick access → quiz; answer reveals the result.
      await tester.tap(find.widgetWithText(ActionChip, 'Rapid revision quiz'));
      await tester.pumpAndSettle();
      await tester.tap(find.text('B. 10'));
      await tester.pumpAndSettle();
      expect(find.text('1 of 1 correct'), findsOneWidget);

      await tester.scrollUntilVisible(
        find.text('Mark chapter as revised'),
        300,
        scrollable: find.byType(Scrollable).first,
      );
      await tester.tap(find.text('Mark chapter as revised'));
      await _settle(tester);
      expect(find.text('Revised — tap to undo'), findsOneWidget);
      await tester.tap(find.byTooltip('Bookmark chapter'));
      await _settle(tester);
      expect(find.byTooltip('Remove bookmark'), findsOneWidget);
    },
  );

  testWidgets(
    'missing chapter: prepare once (shared), then it is in My Library',
    (tester) async {
      final repo = MockRevisionRepository(latency: Duration.zero);
      await _pump(tester, repo);
      await tester.tap(find.text('Revision'));
      await _settle(tester);
      await tester.tap(find.text('Computer Knowledge'));
      await _settle(tester);
      await tester.tap(find.text('Computer Networks'));
      await _settle(tester);
      expect(
        find.text('Revision for this chapter is not ready yet'),
        findsOneWidget,
      );
      await tester.tap(find.text('Prepare revision'));
      await _settle(tester);
      expect(repo.generateCalls, 1);
      expect(find.text('Important definitions'), findsWidgets);
      expect(
        find.text('Important formulas'),
        findsNothing,
        reason: 'no empty sections for theory subjects',
      );

      GoRouter.of(tester.element(find.byType(Scaffold).first))
          .go(AppRoutes.libraryRevisionFor('ssc'));
      await _settle(tester);
      expect(find.text('Computer Networks'), findsOneWidget);
      await tester.pump(const Duration(seconds: 2));
    },
  );

  testWidgets(
    'reader fits a small 320 px phone (no overflow) and works in Hindi UI',
    (tester) async {
      final repo = MockRevisionRepository(latency: Duration.zero);
      await _pump(tester, repo, width: 320, locale: 'hi');
      GoRouter.of(tester.element(find.byType(Scaffold).first)).push(
        AppRoutes.revisionRead,
        extra: const RevisionKey(
          examId: 'ssc_cgl',
          itemId: 'quant.percentage',
          language: 'en',
          title: 'Percentage',
        ),
      );
      // Copy exists only after the tree seeded it in the mock: generate path.
      await _settle(tester);
      if (find.text('रिवीजन तैयार करें').evaluate().isNotEmpty) {
        await tester.tap(find.text('रिवीजन तैयार करें'));
        await _settle(tester);
      }
      expect(find.text('महत्वपूर्ण सूत्र'), findsWidgets);
      await tester.scrollUntilVisible(
        find.text('अंतिम समय रिवीजन').last,
        300,
        scrollable: find.byType(Scrollable).first,
      );
      expect(tester.takeException(), isNull);
    },
  );
}
