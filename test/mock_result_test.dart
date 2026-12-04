// Full-length mock scorecard, analysis (with fallback), Quick Revision
// recommendations and question-wise review.
import 'package:examgenius_ai/core/theme/app_theme.dart';
import 'package:examgenius_ai/features/mock_test/data/mock_mock_test_repository.dart';
import 'package:examgenius_ai/features/mock_test/presentation/providers/mock_test_providers.dart';
import 'package:examgenius_ai/features/mock_test/presentation/screens/mock_result_screen.dart';
import 'package:examgenius_ai/features/mock_test/presentation/screens/mock_review_screen.dart';
import 'package:examgenius_ai/features/practice_test/domain/practice_result.dart';
import 'package:examgenius_ai/features/question_generator/domain/generated_question.dart';
import 'package:examgenius_ai/l10n/app_localizations.dart';
import 'package:flutter/material.dart';
import 'package:flutter_riverpod/flutter_riverpod.dart';
import 'package:flutter_test/flutter_test.dart';

QuestionReview _q(int i, {int? picked, String subject = 'Quantitative Aptitude'}) => QuestionReview(
  questionId: 'q$i',
  topicId: 'quant.percentage',
  topicName: 'Percentage',
  question: 'Question $i?',
  options: const ['A1', 'B1', 'C1', 'D1'],
  correctIndex: 0,
  selectedIndex: picked,
  explanation: 'Because $i.',
  subjectName: subject,
  marks: 2,
  negative: 0.5,
);

/// 2 correct (+4), 1 wrong (−0.5), 1 skipped → 3.5 / 8 (server-computed).
final _result = PracticeResult(
  resultId: 'res_1',
  sessionId: 's1',
  examName: 'SSC CGL',
  subjects: const ['Quantitative Aptitude'],
  topics: const ['Percentage'],
  difficulty: Difficulty.medium,
  total: 4,
  correct: 2,
  incorrect: 1,
  unattempted: 1,
  score: 3.5,
  maxScore: 8,
  accuracy: 2 / 3,
  timeTaken: const Duration(minutes: 12, seconds: 5),
  completedAt: DateTime(2026, 12, 4),
  reviews: [_q(1, picked: 0), _q(2, picked: 0), _q(3, picked: 2), _q(4)],
  topicStats: const [],
  mockKind: 'full',
  subjectStats: const [
    SubjectStat(subjectId: 'quant', subjectName: 'Quantitative Aptitude', total: 4, correct: 2, incorrect: 1, score: 3.5, maxScore: 8),
  ],
);

Future<void> _pump(WidgetTester tester, Widget home, {bool failAnalysis = false}) async {
  tester.view.physicalSize = const Size(1080, 2400);
  tester.view.devicePixelRatio = 2.625;
  addTearDown(tester.view.reset);
  await tester.pumpWidget(
    ProviderScope(
      overrides: [
        mockTestRepositoryProvider.overrideWithValue(
          MockMockTestRepository(latency: Duration.zero, failAnalysis: failAnalysis),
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
}

void main() {
  testWidgets('scorecard: server score, marking split, section analysis, analysis + revision', (tester) async {
    await _pump(tester, MockResultScreen(args: MockResultArgs(result: _result)));
    expect(find.text('3.5 / 8'), findsOneWidget);
    expect(find.text('3 / 4'), findsOneWidget); // attempted
    expect(find.text('+4'), findsOneWidget); // marks for correct answers
    expect(find.text('−0.5'), findsOneWidget); // negative marks
    expect(find.text('00:12:05'), findsOneWidget);
    expect(find.textContaining('Submitted'), findsOneWidget);

    await tester.scrollUntilVisible(find.text('Section-wise analysis'), 300, scrollable: find.byType(Scrollable).first);
    expect(find.text('3/4 attempted · 2 correct · 1 wrong · 1 skipped'), findsOneWidget);

    await tester.scrollUntilVisible(find.text('Quick Revision for you'), 300, scrollable: find.byType(Scrollable).first);
    expect(find.textContaining('Accuracy is 50%'), findsOneWidget);
    expect(find.text('Percentage'), findsWidgets);
    expect(find.text('2 wrong of 4 attempted (50% accuracy)'), findsOneWidget);
    expect(find.text('Quick Revision'), findsOneWidget);
    expect(find.text('Study notes'), findsOneWidget);
  });

  testWidgets('analysis unavailable: message + retry; the score is still shown', (tester) async {
    await _pump(tester, MockResultScreen(args: MockResultArgs(result: _result)), failAnalysis: true);
    expect(find.text('3.5 / 8'), findsOneWidget);
    await tester.scrollUntilVisible(
      find.text('The analysis could not be loaded. Your score is not affected.'),
      300,
      scrollable: find.byType(Scrollable).first,
    );
    expect(find.text('Retry'), findsOneWidget);
  });

  testWidgets('answer review: filters, previous / next, marks awarded per answer', (tester) async {
    await _pump(tester, MockReviewScreen(result: _result));
    expect(find.text('1 / 4'), findsOneWidget);
    expect(find.text('Question 1?'), findsOneWidget);
    expect(find.byKey(const ValueKey('review-marks')), findsOneWidget);
    expect(find.text('+2'), findsOneWidget);
    expect(find.textContaining('Quantitative Aptitude · Percentage'), findsOneWidget);

    await tester.tap(find.byKey(const ValueKey('review-next')));
    await tester.pumpAndSettle();
    expect(find.text('2 / 4'), findsOneWidget);
    await tester.tap(find.byKey(const ValueKey('review-previous')));
    await tester.pumpAndSettle();
    expect(find.text('1 / 4'), findsOneWidget);

    await tester.tap(find.byKey(const ValueKey('review-filter-incorrect')));
    await tester.pumpAndSettle();
    expect(find.text('1 / 1'), findsOneWidget);
    expect(find.text('Question 3?'), findsOneWidget);
    expect(find.text('−0.5'), findsOneWidget);

    await tester.tap(find.byKey(const ValueKey('review-filter-unattempted')));
    await tester.pumpAndSettle();
    expect(find.text('Question 4?'), findsOneWidget);
    expect(find.text('0'), findsWidgets);
  });

  test('marks awarded follow the per-question marking (not a fixed +1 / −0.25)', () {
    expect(_q(1, picked: 0).marksAwarded, 2);
    expect(_q(1, picked: 1).marksAwarded, -0.5);
    expect(_q(1).marksAwarded, 0);
    final practice = QuestionReview(
      questionId: 'p', topicId: 't', topicName: 'T', question: 'Q', options: const ['a', 'b'],
      correctIndex: 0, selectedIndex: 1, explanation: 'e',
    );
    expect(practice.marksAwarded, isNull, reason: 'practice reviews are unchanged');
  });
}
