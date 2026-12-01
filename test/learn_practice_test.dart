import 'package:examgenius_ai/core/network/api_client.dart';
import 'package:examgenius_ai/core/theme/app_theme.dart';
import 'package:examgenius_ai/features/learn_practice/data/mock_learn_repository.dart';
import 'package:examgenius_ai/features/learn_practice/domain/learn_models.dart';
import 'package:examgenius_ai/features/learn_practice/presentation/providers/learn_providers.dart';
import 'package:examgenius_ai/features/learn_practice/presentation/screens/learn_session_screen.dart';
import 'package:examgenius_ai/l10n/app_localizations.dart';
import 'package:flutter/material.dart';
import 'package:flutter_riverpod/flutter_riverpod.dart';
import 'package:flutter_test/flutter_test.dart';

const _req = LearnStartRequest(
  examId: 'ssc_cgl',
  mode: LearnMode.chapter,
  language: 'en',
  topicIds: ['percentage'],
  count: 3,
);

void main() {
  group('learning practice models', () {
    test(
      'session JSON: no answers before answering; feedback only for answered',
      () {
        final s = LearnSession.fromJson({
          'sessionId': 's1',
          'examName': 'SSC CGL',
          'shortBy': 1,
          'questions': [
            {
              'id': 'q1',
              'question': 'Q1?',
              'options': ['a', 'b', 'c', 'd'],
              'topicName': 'Percentage',
            },
            {
              'id': 'q2',
              'question': 'Q2?',
              'options': ['a', 'b', 'c', 'd'],
            },
          ],
          'learn': {
            'mode': 'wrong',
            'repeats': 2,
            'bookmarks': ['q2'],
            'feedback': {
              'q1': {
                'questionId': 'q1',
                'selectedIndex': 1,
                'correct': false,
                'correctIndex': 0,
                'explanation': 'E',
              },
            },
          },
        });
        expect(s.mode, LearnMode.wrong);
        expect(s.shortBy, 1);
        expect(s.bookmarks, {'q2'});
        expect(s.feedback.keys, ['q1']);
        expect(s.summary.attempted, 1);
        expect(s.summary.incorrect, 1);
        expect(s.summary.accuracy, 0);
      },
    );

    test(
      'start request: stage only when chosen; Mixed is the default level',
      () {
        expect(_req.toJson().containsKey('stage'), isFalse);
        expect(_req.toJson()['difficulty'], 'mixed');
        expect(_req.withRepeat().toJson()['allowRepeat'], isTrue);
      },
    );

    test(
      'performance: accuracy = correct ÷ attempts; weak rule from server',
      () {
        final p = LearnPerformance.fromJson({
          'total': {'attempts': 20, 'correct': 15},
          'weakRule': {'minAttempts': 12},
          'weakTopics': [
            {'topicId': 't', 'name': 'Average'},
          ],
        });
        expect(p.accuracy, 0.75);
        expect(p.incorrect, 5);
        expect(p.minAttempts, 12);
        expect(p.weakTopics.single.name, 'Average');
      },
    );
  });

  group('mock repository (same rules as the server)', () {
    test(
      'unseen first; exhausted is reported, revision only on request',
      () async {
        final repo = MockLearnRepository(latency: Duration.zero);
        final s1 = await repo.start(_req);
        expect(s1.questions, hasLength(3));
        for (final q in s1.questions) {
          await repo.answer(s1.sessionId, q.id, 1);
        }
        await expectLater(
          repo.start(_req),
          throwsA(
            isA<ApiException>().having(
              (e) => e.code,
              'code',
              'UNSEEN_EXHAUSTED',
            ),
          ),
        );
        final again = await repo.start(_req.withRepeat());
        expect(again.questions, hasLength(3));
        final wrong = await repo.start(
          const LearnStartRequest(
            examId: 'x',
            mode: LearnMode.wrong,
            language: 'en',
          ),
        );
        expect(
          wrong.questions,
          hasLength(3),
          reason: 'all three answered wrong',
        );
      },
    );
  });

  testWidgets(
    'session: pick → check → feedback → next; answer hidden before checking',
    (tester) async {
      final repo = MockLearnRepository(latency: Duration.zero);
      // Real async outside the fake clock (the repo awaits Future.delayed).
      final s = (await tester.runAsync(() => repo.start(_req)))!;
      await tester.pumpWidget(
        ProviderScope(
          overrides: [learnRepositoryProvider.overrideWithValue(repo)],
          child: MaterialApp(
            theme: AppTheme.light,
            localizationsDelegates: AppLocalizations.localizationsDelegates,
            supportedLocales: AppLocalizations.supportedLocales,
            home: LearnSessionScreen(sessionId: s.sessionId),
          ),
        ),
      );
      await tester.pumpAndSettle();
      expect(find.text('Question 1 of 3'), findsOneWidget);
      expect(find.text('Explanation'), findsNothing);
      final check = find.widgetWithText(FilledButton, 'Check answer');
      expect(
        tester.widget<FilledButton>(check).onPressed,
        isNull,
        reason: 'nothing picked yet',
      );

      await tester.tap(find.textContaining('B. '));
      await tester.pump();
      await tester.tap(check);
      await tester.pumpAndSettle();
      expect(find.text('Incorrect'), findsOneWidget);
      expect(find.text('Explanation'), findsOneWidget);
      expect(find.textContaining('Correct answer: A.'), findsOneWidget);

      await tester.tap(find.text('Next question'));
      await tester.pumpAndSettle();
      expect(find.text('Question 2 of 3'), findsOneWidget);
      expect(find.text('Explanation'), findsNothing);

      // Bookmark toggles.
      await tester.tap(find.byTooltip('Bookmark'));
      await tester.pumpAndSettle();
      expect(find.byTooltip('Remove bookmark'), findsOneWidget);
    },
  );
}
