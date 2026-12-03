import 'package:examgenius_ai/core/services/preferences_service.dart';
import 'package:examgenius_ai/features/current_affairs/data/current_affairs_repositories.dart';
import 'package:examgenius_ai/features/current_affairs/domain/current_affairs_models.dart';
import 'package:examgenius_ai/features/current_affairs/presentation/providers/current_affairs_providers.dart';
import 'package:examgenius_ai/features/current_affairs/presentation/screens/current_affairs_screen.dart';
import 'package:examgenius_ai/l10n/app_localizations.dart';
import 'package:flutter/material.dart';
import 'package:flutter_riverpod/flutter_riverpod.dart';
import 'package:flutter_test/flutter_test.dart';
import 'package:shared_preferences/shared_preferences.dart';

Future<void> _pump(
  WidgetTester tester, {
  double width = 360,
  String locale = 'en',
}) async {
  tester.view.physicalSize = Size(width, 800) * 3;
  tester.view.devicePixelRatio = 3;
  addTearDown(tester.view.reset);
  SharedPreferences.setMockInitialValues({'locale_code': locale});
  final prefs = await SharedPreferences.getInstance();
  await tester.pumpWidget(
    ProviderScope(
      overrides: [
        sharedPreferencesProvider.overrideWithValue(prefs),
        currentAffairsRepositoryProvider.overrideWithValue(
          MockCurrentAffairsRepository(),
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
  test('query: week is dropped when the month changes; params', () {
    const nov = CaMonth(year: 2026, month: 11, count: 1);
    const dec = CaMonth(year: 2026, month: 12, count: 1);
    final q = const CaQuery()
        .copyWith(month: () => nov)
        .copyWith(week: () => 3);
    expect(q.toParams()['week'], '3');
    expect(q.copyWith(month: () => dec).week, isNull);
    expect(q.copyWith(category: () => 'sports').week, 3);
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
    expect(find.text('Last 6 months'), findsOneWidget);
    expect(find.text('Sample item: policy review'), findsOneWidget);
    expect(find.text('Sample item: tournament result'), findsOneWidget);
    expect(find.textContaining('Source: Sample Ministry'), findsOneWidget);
    expect(tester.takeException(), isNull, reason: 'no overflow at 360 px');

    await tester.ensureVisible(find.text('Sports'));
    await tester.pumpAndSettle();
    await tester.tap(find.text('Sports'));
    await tester.pumpAndSettle();
    expect(find.text('Sample item: policy review'), findsNothing);
    expect(find.text('Sample item: tournament result'), findsOneWidget);

    // Picking a month shows week chips.
    await tester.ensureVisible(find.text('All categories'));
    await tester.pumpAndSettle();
    await tester.tap(find.text('All categories'));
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
    expect(find.text('पिछले 6 महीने'), findsOneWidget);
    expect(tester.takeException(), isNull);
  });
}
