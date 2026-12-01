import '../../../core/network/api_client.dart';
import '../../mock_test/domain/mock_test_models.dart'
    show ReportReason, ReportReasonJson;
import '../domain/learn_models.dart';

/// `/api/v1/learn/*` (no AI, no AI quota: approved shared-bank questions only).
class ApiLearnRepository implements LearnRepository {
  ApiLearnRepository(this._api);
  final ApiClient _api;

  String _e(String s) => Uri.encodeComponent(s);

  @override
  Future<LearnOptions> options(
    String examId,
    String language, {
    String? stage,
  }) async => LearnOptions.fromJson(
    await _api.get(
      '/learn/options?examId=${_e(examId)}&language=$language'
      '${stage == null ? '' : '&stage=${_e(stage)}'}',
    ),
  );

  @override
  Future<LearnPerformance> performance(String examId) async =>
      LearnPerformance.fromJson(
        await _api.get('/learn/performance?examId=${_e(examId)}'),
      );

  @override
  Future<LearnSession> start(LearnStartRequest request) async =>
      LearnSession.fromJson(await _api.post('/learn/start', request.toJson()));

  @override
  Future<LearnSession> resume(String sessionId) async =>
      LearnSession.fromJson(await _api.get('/learn/${_e(sessionId)}'));

  @override
  Future<LearnFeedback> answer(
    String sessionId,
    String questionId,
    int index,
  ) async => LearnFeedback.fromJson(
    await _api.post('/learn/${_e(sessionId)}/answer', {
      'questionId': questionId,
      'selectedIndex': index,
    }),
  );

  @override
  Future<void> setBookmark(String sessionId, String questionId, bool value) =>
      _api.post('/learn/${_e(sessionId)}/bookmark', {
        'questionId': questionId,
        'bookmarked': value,
      });

  @override
  Future<void> finish(String sessionId) =>
      _api.post('/learn/${_e(sessionId)}/finish', const {});

  @override
  Future<void> report(
    String sessionId,
    String questionId,
    ReportReason reason,
  ) => _api.post('/mock/questions/report', {
    'sessionId': sessionId,
    'questionId': questionId,
    'reason': reason.json,
  });
}
