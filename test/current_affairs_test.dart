import 'dart:convert';

import 'package:examgenius_ai/core/network/api_client.dart';
import 'package:examgenius_ai/core/services/preferences_service.dart';
import 'package:examgenius_ai/features/current_affairs/data/current_affairs_repositories.dart';
import 'package:examgenius_ai/features/current_affairs/domain/current_affairs_models.dart';
import 'package:examgenius_ai/features/current_affairs/presentation/providers/current_affairs_providers.dart';
import 'package:examgenius_ai/features/current_affairs/presentation/screens/current_affairs_screen.dart';
import 'package:examgenius_ai/features/quick_revision/domain/revision_models.dart';
import 'package:examgenius_ai/features/quick_revision/presentation/screens/revision_reader_screen.dart';
import 'package:examgenius_ai/l10n/app_localizations.dart';
import 'package:flutter/material.dart';
import 'package:flutter_riverpod/flutter_riverpod.dart';
import 'package:flutter_test/flutter_test.dart';
import 'package:shared_preferences/shared_preferences.dart';

Future<void> _pump(
  WidgetTester tester, {
  double width = 360,
  String locale = 'en',
  MockCurrentAffairsRepository? repo,
}) async {
  tester.view.physicalSize = Size(width, 800) * 3;
  tester.view.devicePixelRatio = 3;
  addTearDown(tester.view.reset);
  SharedPreferences.setMockInitialValues({
    'locale_code': locale,
    'session_user': jsonEncode({
      'id': 'u1',
      'name': 'Asha',
      'mobile': '9876543210',
      'email': null,
      'targetExamId': 'ssc_cgl',
    }),
  });
  final prefs = await SharedPreferences.getInstance();
  await tester.pumpWidget(
    ProviderScope(
      overrides: [
        sharedPreferencesProvider.overrideWithValue(prefs),
        currentAffairsRepositoryProvider.overrideWithValue(
          repo ?? MockCurrentAffairsRepository(),
        ),
      ],
      child: MaterialApp(
        locale: Locale(locale),
        localizationsDelegates: AppLocalizations.localizationsDelegates,
        supportedLocales: AppLocalizations.supportedLocales,
        home: const CurrentAffairsScreen(),
      ),
    ),
  );
  await tester.pump(const Duration(milliseconds: 300));
  await tester.pumpAndSettle();
}

void main() {
  test('query: month + week, several months, range; week/topic dropped when the period changes', () {
    const nov = CaMonth(year: 2026, month: 11, count: 1);
    const dec = CaMonth(year: 2026, month: 12, count: 1);
    final q = const CaQuery(examId: 'ssc_cgl')
        .copyWith(months: [nov])
        .copyWith(week: () => 3)
        .copyWith(topic: () => 'Chess');
    expect(q.toParams()['week'], '3');
    expect(q.toParams()['year'], '2026');
    expect(q.toParams()['topic'], 'Chess');
    expect(q.hasPeriod, isTrue);
    final two = q.copyWith(months: [nov, dec]);
    expect(two.week, isNull);
    expect(two.topic, isNull);
    expect(two.selectionParams()['months'], '2026-11,2026-12');
    expect(two.selectionParams().containsKey('year'), isFalse);
    expect(q.copyWith(category: () => 'sports').week, 3);
    final r = q.copyWith(
      range: () => (DateTime(2026, 11, 1), DateTime(2026, 11, 15)),
    );
    expect(r.months, isEmpty);
    expect(r.selectionParams()['from'], '2026-11-01');
    expect(r.selectionParams()['to'], '2026-11-15');
    expect(const CaQuery().hasPeriod, isFalse);
    expect(const CaQuery().toParams().containsKey('year'), isFalse);
  });

  test('months JSON parses window and archive', () {
    final m = CaMonths.fromJson({
      'window': [
        {
          'year': 2026,
          'month': 12,
          'count': 2,
          'weeks': {'1': 2},
        },
      ],
      'archive': [
        {'year': 2026, 'month': 3, 'count': 1, 'weeks': {}},
      ],
    });
    expect(m.window.single.weeks[1], 2);
    expect(m.archive.single.month, 3);
  });

  testWidgets('six-month view lists items with sources; filters narrow it', (
    tester,
  ) async {
    await _pump(tester);
    expect(find.text('Last 6 months'), findsWidgets);
    final page = find
        .descendant(
          of: find.byType(CustomScrollView),
          matching: find.byType(Scrollable),
        )
        .first;
    await tester.scrollUntilVisible(
      find.text('Sample item: policy review'),
      200,
      scrollable: page,
    );
    expect(find.textContaining('Source: Sample Ministry'), findsOneWidget);
    await tester.scrollUntilVisible(
      find.text('Sample item: tournament result'),
      200,
      scrollable: page,
    );
    expect(find.text('Sample item: tournament result'), findsOneWidget);
    expect(tester.takeException(), isNull, reason: 'no overflow at 360 px');

    await tester.drag(page, const Offset(0, 3000));
    await tester.pumpAndSettle();
    final sports = find.widgetWithText(FilterChip, 'Sports');
    await tester.ensureVisible(sports);
    await tester.pumpAndSettle();
    await tester.tap(sports);
    await tester.pumpAndSettle();
    expect(find.text('Sample item: policy review'), findsNothing);
    // The list sits below the selection card: scroll the page (not a chip row).
    await tester.scrollUntilVisible(
      find.text('Sample item: tournament result'),
      200,
      scrollable: find
          .descendant(
            of: find.byType(CustomScrollView),
            matching: find.byType(Scrollable),
          )
          .first,
    );
    expect(find.text('Sample item: tournament result'), findsOneWidget);

    // Picking a month shows week chips.
    await tester.drag(page, const Offset(0, 3000));
    await tester.pumpAndSettle();
    final all = find.widgetWithText(FilterChip, 'All categories');
    await tester.ensureVisible(all);
    await tester.pumpAndSettle();
    await tester.tap(all);
    await tester.pumpAndSettle();
    await tester.ensureVisible(find.textContaining('Nov 2026'));
    await tester.pumpAndSettle();
    await tester.tap(find.textContaining('Nov 2026'));
    await tester.pumpAndSettle();
    expect(find.text('Whole month'), findsOneWidget);
    expect(find.text('Sample item: tournament result'), findsNothing);
  });

  testWidgets('Hindi UI renders without overflow', (tester) async {
    await _pump(tester, locale: 'hi', width: 320);
    expect(find.text('पिछले 6 महीने'), findsWidgets);
    expect(tester.takeException(), isNull);
  });

  Future<void> tapVisible(WidgetTester tester, Finder f) async {
    await tester.ensureVisible(f);
    await tester.pumpAndSettle();
    await tester.tap(f);
    await tester.pumpAndSettle();
  }

  bool actionEnabled(WidgetTester tester, String type) =>
      tester
          .widget<InkWell>(
            find.descendant(
              of: find.byKey(Key('caAction_$type')),
              matching: find.byType(InkWell),
            ),
          )
          .onTap !=
      null;

  testWidgets('learning actions: disabled without a period; count shown; '
      'preparing state; cache-reuse message', (tester) async {
    final repo = MockCurrentAffairsRepository()..learnSource = 'cache';
    await _pump(tester, repo: repo);
    for (final t in ['notes', 'revision', 'practice', 'mock']) {
      expect(actionEnabled(tester, t), isFalse, reason: '$t needs a period');
    }
    expect(
      find.text(
        'Choose a month, a week, several months or a date range to study.',
      ),
      findsOneWidget,
    );

    await tapVisible(tester, find.textContaining('Nov 2026'));
    expect(find.text('1 verified records'), findsOneWidget);
    expect(
      find.text('Monetary Policy · 1'),
      findsOneWidget,
      reason: 'topics from verified records',
    );
    for (final t in ['notes', 'revision', 'practice', 'mock']) {
      expect(actionEnabled(tester, t), isTrue, reason: t);
    }

    await tester.ensureVisible(find.byKey(const Key('caAction_notes')));
    await tester.pumpAndSettle();
    await tester.tap(find.byKey(const Key('caAction_notes')));
    await tester.pump(const Duration(milliseconds: 30));
    expect(find.byKey(const Key('caPreparing')), findsOneWidget);
    expect(
      actionEnabled(tester, 'revision'),
      isFalse,
      reason: 'one action at a time',
    );
    await tester.pumpAndSettle();
    expect(
      find.text('Already available — loading saved notes'),
      findsOneWidget,
    );
    expect(repo.learnCalls, [CaLearnType.notes]);

    // Clear → back to the window, actions disabled again.
    await tapVisible(tester, find.byKey(const Key('caClear')));
    expect(actionEnabled(tester, 'notes'), isFalse);
  });

  testWidgets('empty selection: no records, actions stay disabled', (
    tester,
  ) async {
    await _pump(tester);
    await tapVisible(tester, find.textContaining('Oct 2026'));
    expect(find.text('0 verified records'), findsOneWidget);
    expect(find.text('No current affairs here yet'), findsOneWidget);
    expect(actionEnabled(tester, 'practice'), isFalse);
  });

  testWidgets('server refusal shows a clear message (insufficient records)', (
    tester,
  ) async {
    final repo = MockCurrentAffairsRepository()
      ..failWith = const ApiException(
        'x',
        statusCode: 422,
        code: 'CA_INSUFFICIENT_RECORDS',
      );
    await _pump(tester, repo: repo);
    await tapVisible(tester, find.textContaining('Nov 2026'));
    await tapVisible(tester, find.byKey(const Key('caAction_mock')));
    expect(
      find.text(
        'Not enough verified current affairs for this. Choose a wider period or another category.',
      ),
      findsOneWidget,
    );
    expect(actionEnabled(tester, 'mock'), isTrue, reason: 'can retry');
  });

  testWidgets('Hindi: selection card and actions at 320 px', (tester) async {
    await _pump(tester, locale: 'hi', width: 320);
    await tapVisible(
      tester,
      find.textContaining('नव॰ 2026').first.evaluate().isEmpty
          ? find.textContaining('2026').at(1)
          : find.textContaining('नव॰ 2026'),
    );
    expect(find.text('स्टडी नोट्स'), findsOneWidget);
    expect(find.text('मॉक टेस्ट'), findsOneWidget);
    expect(tester.takeException(), isNull);
  });

  testWidgets(
    'Current Affairs revision opens in the existing reader (no mark-as-revised)',
    (tester) async {
      final copy = RevisionCopy.fromJson({
        'id': 'ca_x',
        'examId': 'ssc_cgl',
        'itemId': 'ca:ca_x',
        'chapter': 'Current Affairs 2026-11',
        'kind': 'general_awareness',
        'language': 'en',
        'content': {
          'overview':
              'A short summary of the main developments this month (R1).',
          'facts': [
            'Repo rate unchanged (R1)',
            'UPI record (R2)',
            'New scheme (R3)',
          ],
          'examPoints': [
            'Remember the repo rate (R1)',
            'Know UPI volumes (R2)',
          ],
          'lastMinute': ['a (R1)', 'b (R2)', 'c (R3)'],
        },
      });
      await tester.pumpWidget(
        ProviderScope(
          child: MaterialApp(
            localizationsDelegates: AppLocalizations.localizationsDelegates,
            supportedLocales: AppLocalizations.supportedLocales,
            home: RevisionReaderScreen(revisionKey: null, preloaded: copy),
          ),
        ),
      );
      await tester.pumpAndSettle();
      expect(find.text('Current Affairs 2026-11'), findsWidgets); // app bar + document title
      expect(find.textContaining('Repo rate unchanged (R1)'), findsOneWidget);
      expect(find.text('Mark chapter as revised'), findsNothing);
      expect(tester.takeException(), isNull);
    },
  );
}
