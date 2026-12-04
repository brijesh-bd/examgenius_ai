import 'package:flutter/material.dart';

import '../../../practice_test/domain/practice_models.dart';
import '../../../practice_test/domain/practice_result.dart';
import '../../../practice_test/presentation/screens/practice_result_screen.dart';

/// Route `extra` of the mock scorecard: the scored result and its session.
class MockResultArgs {
  const MockResultArgs({required this.result, this.session});
  final PracticeResult result;

  /// The attempt's session (exam, pattern, time limit); null from history.
  final PracticeSession? session;
}

/// Scorecard of a full-length mock (the shared practice scorecard for now).
class MockResultScreen extends StatelessWidget {
  const MockResultScreen({super.key, required this.args});
  final MockResultArgs? args;

  @override
  Widget build(BuildContext context) =>
      PracticeResultScreen(result: args?.result);
}
