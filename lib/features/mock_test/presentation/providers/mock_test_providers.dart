import 'package:flutter/foundation.dart';
import 'package:flutter_riverpod/flutter_riverpod.dart';

import '../../../../core/network/api_client.dart';
import '../../../../core/network/api_config.dart';
import '../../../authentication/presentation/providers/auth_providers.dart';
import '../../../library/presentation/providers/library_providers.dart';
import '../../../../localization/settings_providers.dart';
import '../../data/api_mock_test_repository.dart';
import '../../data/mock_mock_test_repository.dart';
import '../../domain/mock_test_models.dart';

/// Real backend by default; in-app mock under `flutter test` or USE_MOCK_BACKEND.
final mockTestRepositoryProvider = Provider<MockTestRepository>((ref) {
  if (ref.watch(useMockBackendProvider)) return MockMockTestRepository();
  return ApiMockTestRepository(ref.watch(apiClientProvider));
});

/// Exam + language the Mock Test dashboard shows. Defaults to the student's
/// target exam and the app language; any catalog exam can be chosen.
@immutable
class MockScope {
  const MockScope({required this.examId, required this.language});
  final String examId;
  final String language;

  @override
  bool operator ==(Object other) =>
      other is MockScope &&
      other.examId == examId &&
      other.language == language;
  @override
  int get hashCode => Object.hash(examId, language);
}

class MockScopeNotifier extends Notifier<MockScope> {
  @override
  MockScope build() => MockScope(
    examId: ref.read(sessionProvider)?.targetExamId ?? 'rrb_ntpc',
    language: ref.read(localeProvider).languageCode == 'hi' ? 'hi' : 'en',
  );

  void setExam(String examId) =>
      state = MockScope(examId: examId, language: state.language);
  void setLanguage(String language) =>
      state = MockScope(examId: state.examId, language: language);
}

final mockScopeProvider = NotifierProvider<MockScopeNotifier, MockScope>(
  MockScopeNotifier.new,
);

/// Dashboard data; refetched when a mock attempt changes the Library.
final mockDashboardProvider = FutureProvider.autoDispose
    .family<MockDashboard, MockScope>((ref, scope) {
      ref.watch(libraryRevisionProvider);
      return ref
          .watch(mockTestRepositoryProvider)
          .dashboard(scope.examId, scope.language);
    });

/// Post-submit analysis of one mock result (rule-based, plus an AI summary
/// when the server has one). Failing here never affects the score shown.
final mockAnalysisProvider = FutureProvider.autoDispose
    .family<MockAnalysis, String>(
      (ref, resultId) =>
          ref.watch(mockTestRepositoryProvider).analysis(resultId),
    );
