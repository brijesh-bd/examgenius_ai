import 'package:flutter/foundation.dart';
import 'package:flutter_riverpod/flutter_riverpod.dart';

import '../../../../core/network/api_client.dart';
import '../../../../core/network/api_config.dart';
import '../../../../localization/settings_providers.dart';
import '../../../authentication/presentation/providers/auth_providers.dart';
import '../../data/api_revision_repository.dart';
import '../../data/mock_revision_repository.dart';
import '../../domain/revision_models.dart';

final revisionRepositoryProvider = Provider<RevisionRepository>((ref) {
  if (ref.watch(useMockBackendProvider)) return MockRevisionRepository();
  return ApiRevisionRepository(ref.watch(apiClientProvider));
});

/// Bumped when a copy is generated or a bookmark / revised flag changes, so
/// the tree, recent list and Library refresh.
class RevisionRevision extends Notifier<int> {
  @override
  int build() => 0;
  void bump() => state++;
}

final revisionRevisionProvider = NotifierProvider<RevisionRevision, int>(
  RevisionRevision.new,
);

/// Exam + language on the Quick Revision tab (target exam, app language by default).
@immutable
class RevisionScope {
  const RevisionScope({required this.examId, required this.language});
  final String examId;
  final String language;

  @override
  bool operator ==(Object other) =>
      other is RevisionScope &&
      other.examId == examId &&
      other.language == language;
  @override
  int get hashCode => Object.hash(examId, language);
}

class RevisionScopeNotifier extends Notifier<RevisionScope> {
  @override
  RevisionScope build() => RevisionScope(
    examId: ref.read(sessionProvider)?.targetExamId ?? 'rrb_ntpc',
    language: ref.read(localeProvider).languageCode == 'hi' ? 'hi' : 'en',
  );

  void setExam(String id) =>
      state = RevisionScope(examId: id, language: state.language);
  void setLanguage(String l) =>
      state = RevisionScope(examId: state.examId, language: l);
}

final revisionScopeProvider =
    NotifierProvider<RevisionScopeNotifier, RevisionScope>(
      RevisionScopeNotifier.new,
    );

final revisionTreeProvider = FutureProvider.autoDispose
    .family<RevisionTree, RevisionScope>((ref, scope) {
      ref.watch(revisionRevisionProvider);
      return ref
          .watch(revisionRepositoryProvider)
          .tree(scope.examId, scope.language);
    });

/// Search text on the Quick Revision tab (empty = no search).
class RevisionQuery extends Notifier<String> {
  @override
  String build() => '';
  void set(String q) => state = q;
}

final revisionQueryProvider =
    NotifierProvider.autoDispose<RevisionQuery, String>(RevisionQuery.new);

final revisionSearchProvider = FutureProvider.autoDispose
    .family<List<RevisionSearchHit>, (RevisionScope, String)>((
      ref,
      args,
    ) async {
      final (scope, q) = args;
      if (q.trim().length < 2) return const [];
      // Debounce typing.
      await Future<void>.delayed(const Duration(milliseconds: 300));
      if (!ref.mounted) return const [];
      return ref
          .read(revisionRepositoryProvider)
          .search(scope.examId, scope.language, q.trim());
    });

/// Reader state: the copy (null = not generated yet), plus generation status.
@immutable
class RevisionReaderState {
  const RevisionReaderState({this.copy, this.generating = false, this.error});
  final RevisionCopy? copy;
  final bool generating;
  final Object? error;
}

/// Loads a chapter's shared copy; generates one on request (never automatically
/// regenerates content that exists).
class RevisionReader extends AsyncNotifier<RevisionReaderState> {
  RevisionReader(this.key);
  final RevisionKey key;

  @override
  Future<RevisionReaderState> build() async {
    final copy = await ref.read(revisionRepositoryProvider).content(key);
    if (copy != null) ref.read(revisionRevisionProvider.notifier).bump();
    return RevisionReaderState(copy: copy);
  }

  Future<void> generate() async {
    final cur = state.value;
    if (cur == null || cur.generating || cur.copy != null) return;
    state = const AsyncData(RevisionReaderState(generating: true));
    try {
      final copy = await ref.read(revisionRepositoryProvider).generate(key);
      if (!ref.mounted) return;
      state = AsyncData(RevisionReaderState(copy: copy));
      // New chapter in My Library → Quick Revision; tree shows it as available.
      ref.read(revisionRevisionProvider.notifier).bump();
    } on Object catch (e) {
      if (!ref.mounted) return;
      state = AsyncData(RevisionReaderState(error: e));
    }
  }

  /// An [RevisionCopy.outdated] copy (older revision format) stays on screen
  /// while the current format is prepared; on failure it is kept and the
  /// error is rethrown for a snackbar. Only ever called by the student.
  Future<void> upgrade() async {
    final cur = state.value;
    final old = cur?.copy;
    if (cur == null || old == null || !old.outdated || cur.generating) return;
    state = AsyncData(RevisionReaderState(copy: old, generating: true));
    try {
      final copy = await ref.read(revisionRepositoryProvider).generate(key);
      if (!ref.mounted) return;
      state = AsyncData(RevisionReaderState(copy: copy));
      ref.read(revisionRevisionProvider.notifier).bump();
    } on Object {
      if (ref.mounted) state = AsyncData(RevisionReaderState(copy: old));
      rethrow;
    }
  }

  Future<void> toggleBookmark() =>
      _flags(bookmarked: !(state.value?.copy?.bookmarked ?? false));
  Future<void> toggleRevised() =>
      _flags(revised: !(state.value?.copy?.revised ?? false));

  Future<void> _flags({bool? bookmarked, bool? revised}) async {
    final copy = state.value?.copy;
    if (copy == null) return;
    // Optimistic; reverted if the server refuses.
    state = AsyncData(
      RevisionReaderState(
        copy: copy.withFlags(bookmarked: bookmarked, revised: revised),
      ),
    );
    try {
      await ref
          .read(revisionRepositoryProvider)
          .setFlags(key, bookmarked: bookmarked, revised: revised);
      if (ref.mounted) ref.read(revisionRevisionProvider.notifier).bump();
    } on Object {
      if (ref.mounted) state = AsyncData(RevisionReaderState(copy: copy));
      rethrow;
    }
  }
}

final revisionReaderProvider = AsyncNotifierProvider.autoDispose
    .family<RevisionReader, RevisionReaderState, RevisionKey>(
      RevisionReader.new,
    );

/// Is [e] a "no copy yet, nothing generated" situation (vs a real error)?
bool isNotGenerated(Object e) =>
    e is ApiException && e.code == 'REVISION_NOT_GENERATED';

final revisionLibrarySummaryProvider =
    FutureProvider.autoDispose<Map<String, int>>((ref) {
      ref.watch(revisionRevisionProvider);
      return ref.watch(revisionRepositoryProvider).librarySummary();
    });

final revisionLibraryProvider = FutureProvider.autoDispose
    .family<List<RevisionEntry>, (String, bool)>((ref, args) {
      ref.watch(revisionRevisionProvider);
      return ref
          .watch(revisionRepositoryProvider)
          .library(args.$1, bookmarked: args.$2);
    });
