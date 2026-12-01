import 'package:examgenius_ai/core/network/connectivity.dart';
import 'package:examgenius_ai/core/theme/app_theme.dart';
import 'package:examgenius_ai/core/widgets/offline_banner.dart';
import 'package:examgenius_ai/l10n/app_localizations.dart';
import 'package:flutter/material.dart';
import 'package:flutter_riverpod/flutter_riverpod.dart';
import 'package:flutter_test/flutter_test.dart';

class _FakeConnectivity extends ConnectivityNotifier {
  @override
  bool build() => true;
  void setOnline(bool v) => state = v;
}

void main() {
  testWidgets('offline → red message; reconnect → "Back online", then hidden', (
    tester,
  ) async {
    final container = ProviderContainer(
      overrides: [connectivityProvider.overrideWith(_FakeConnectivity.new)],
    );
    addTearDown(container.dispose);
    await tester.pumpWidget(
      UncontrolledProviderScope(
        container: container,
        child: MaterialApp(
          theme: AppTheme.light,
          localizationsDelegates: AppLocalizations.localizationsDelegates,
          supportedLocales: AppLocalizations.supportedLocales,
          home: const Scaffold(body: Stack(children: [OfflineBanner()])),
        ),
      ),
    );
    final fake =
        container.read(connectivityProvider.notifier) as _FakeConnectivity;
    double opacity() =>
        tester.widget<AnimatedOpacity>(find.byType(AnimatedOpacity)).opacity;

    expect(opacity(), 0, reason: 'hidden while online');

    fake.setOnline(false);
    await tester.pumpAndSettle();
    expect(find.text('No internet connection'), findsOneWidget);
    expect(opacity(), 1);

    fake.setOnline(true);
    await tester.pump();
    expect(find.text('Back online'), findsOneWidget);
    expect(opacity(), 1);

    await tester.pump(const Duration(seconds: 3));
    await tester.pumpAndSettle();
    expect(opacity(), 0, reason: 'message removed after reconnecting');
  });
}
