import 'dart:math';

import '../../../core/network/api_client.dart';
import '../../practice_test/domain/practice_models.dart';
import '../domain/mock_test_models.dart';

/// `/api/v1/mock/*`. Questions come only from the shared bank's approved pool.
class ApiMockTestRepository implements MockTestRepository {
  ApiMockTestRepository(this._api);

  final ApiClient _api;

  /// One idempotency key per request object (a retry reuses it → same test).
  static final _keys = Expando<String>('mockRequestKey');
  static final _rng = Random.secure();

  @override
  Future<MockDashboard> dashboard(String examId, String language) async =>
      MockDashboard.fromJson(
        await _api.get(
          '/mock/dashboard?examId=${Uri.encodeQueryComponent(examId)}'
          '&language=$language',
        ),
      );

  @override
  Future<MockAnalysis> analysis(String resultId) async => MockAnalysis.fromJson(
    await _api.get('/mock/results/${Uri.encodeComponent(resultId)}/analysis'),
  );

  @override
  Future<PracticeSession> start(MockStartRequest request) async {
    final key = _keys[request] ??=
        'mock-${DateTime.now().microsecondsSinceEpoch.toRadixString(36)}-'
        '${_rng.nextInt(1 << 32).toRadixString(36)}';
    return PracticeSession.fromJson(
      await _api.post('/mock/start', {...request.toJson(), 'requestKey': key}),
    );
  }

  @override
  Future<PracticeSession> resume(String sessionId) async =>
      PracticeSession.fromJson(
        await _api.get('/mock/sessions/${Uri.encodeComponent(sessionId)}'),
      );

  @override
  Future<void> saveProgress(String sessionId, TestProgress progress) =>
      _api.put(
        '/mock/sessions/${Uri.encodeComponent(sessionId)}/progress',
        progress.toJson(),
      );

  @override
  Future<void> report({
    required String sessionId,
    required String questionId,
    required ReportReason reason,
  }) => _api.post('/mock/questions/report', {
    'sessionId': sessionId,
    'questionId': questionId,
    'reason': reason.json,
  });
}
