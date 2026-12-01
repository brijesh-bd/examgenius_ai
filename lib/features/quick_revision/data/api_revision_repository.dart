import '../../../core/network/api_client.dart';
import '../../../core/network/api_config.dart';
import '../domain/revision_models.dart';

/// `/api/v1/revision/*`.
class ApiRevisionRepository implements RevisionRepository {
  ApiRevisionRepository(this._api);
  final ApiClient _api;

  String _q(RevisionKey k) =>
      'examId=${Uri.encodeQueryComponent(k.examId)}'
      '&itemId=${Uri.encodeQueryComponent(k.itemId)}&language=${k.language}';

  @override
  Future<RevisionTree> tree(
    String examId,
    String language,
  ) async => RevisionTree.fromJson(
    await _api.get(
      '/revision/tree?examId=${Uri.encodeQueryComponent(examId)}&language=$language',
    ),
  );

  @override
  Future<RevisionCopy?> content(RevisionKey key) async {
    try {
      return RevisionCopy.fromJson(
        await _api.get('/revision/content?${_q(key)}'),
      );
    } on ApiException catch (e) {
      if (e.code == 'REVISION_NOT_GENERATED') return null;
      rethrow;
    }
  }

  @override
  Future<RevisionCopy> generate(RevisionKey key) async => RevisionCopy.fromJson(
    await _api.post('/revision/generate', {
      'examId': key.examId,
      'itemId': key.itemId,
      'language': key.language,
    }, kNotesTimeout),
  );

  @override
  Future<RevisionEntry> setFlags(
    RevisionKey key, {
    bool? bookmarked,
    bool? revised,
  }) async => RevisionEntry.fromJson(
    await _api.put('/revision/progress', {
      'examId': key.examId,
      'itemId': key.itemId,
      'language': key.language,
      'bookmarked': ?bookmarked,
      'revised': ?revised,
    }),
  );

  @override
  Future<List<RevisionSearchHit>> search(
    String examId,
    String language,
    String query,
  ) async {
    final body = await _api.get(
      '/revision/search?examId=${Uri.encodeQueryComponent(examId)}'
      '&language=$language&q=${Uri.encodeQueryComponent(query)}',
    );
    return [
      for (final r in body['results'] as List<dynamic>)
        RevisionSearchHit.fromJson(r as Map<String, dynamic>),
    ];
  }

  @override
  Future<Map<String, int>> librarySummary() async {
    final body = await _api.get('/revision/library/summary');
    return {
      for (final c in body['categories'] as List<dynamic>)
        (c as Map<String, dynamic>)['category'] as String: (c['count'] as num)
            .toInt(),
    };
  }

  @override
  Future<List<RevisionEntry>> library(
    String category, {
    bool bookmarked = false,
  }) async {
    final body = await _api.get(
      '/revision/library?category=${Uri.encodeQueryComponent(category)}'
      '&pageSize=50${bookmarked ? '&bookmarked=true' : ''}',
    );
    return [
      for (final r in body['items'] as List<dynamic>)
        RevisionEntry.fromJson(r as Map<String, dynamic>),
    ];
  }
}
