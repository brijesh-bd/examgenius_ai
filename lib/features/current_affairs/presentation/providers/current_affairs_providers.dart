import 'dart:math';

import 'package:flutter/foundation.dart';
import 'package:flutter_riverpod/flutter_riverpod.dart';

import '../../../../core/network/api_client.dart';
import '../../../../core/network/api_config.dart';
import '../../../../localization/settings_providers.dart';
import '../../../authentication/presentation/providers/auth_providers.dart';
import '../../../library/presentation/providers/library_providers.dart';
import '../../../study_notes/presentation/providers/study_notes_providers.dart';
import '../../data/current_affairs_repositories.dart';
import '../../domain/current_affairs_models.dart';

final currentAffairsRepositoryProvider = Provider<CurrentAffairsRepository>((
  ref,
) {
  if (ref.watch(useMockBackendProvider)) return MockCurrentAffairsRepository();
  return ApiCurrentAffairsRepository(ref.watch(apiClientProvider));
});

/// Filters on the Current Affairs screen (target exam + app language by default).
class CaQueryNotifier extends Notifier<CaQuery> {
  @override
  CaQuery build() => CaQuery(
    examId: ref.read(sessionProvider)?.targetExamId,
    language: ref.read(localeProvider).languageCode == 'hi' ? 'hi' : 'en',
  );

  /// One month only (replaces months and range).
  void setMonth(CaMonth? m) =>
      state = state.copyWith(months: m == null ? const [] : [m]);

  /// Adds/removes a month (several months = multi-month period, max 12).
  void toggleMonth(CaMonth m) {
    final next = [...state.months];
    if (!next.remove(m)) {
      if (next.length >= CaQuery.maxMonths) return;
      next.add(m);
    }
    state = state.copyWith(months: next);
  }

  void setRange(DateTime from, DateTime to) =>
      state = state.copyWith(range: () => (from, to));
  void setWeek(int? w) => state = state.copyWith(week: () => w);
  void setCategory(String? c) => state = state.copyWith(category: () => c);
  void setTopic(String? t) => state = state.copyWith(topic: () => t);
  void setSearch(String q) => state = state.copyWith(q: q);
  void setLanguage(String l) => state = state.copyWith(language: l);

  /// Another exam: different relevance, so the period stays but topic is cleared.
  void setExam(String id) => state = state.copyWith(examId: () => id);

  /// Back to the six-month window, all categories, no topic or search.
  void clear() =>
      state = CaQuery(examId: state.examId, language: state.language);
}

final caQueryProvider = NotifierProvider<CaQueryNotifier, CaQuery>(
  CaQueryNotifier.new,
);

final caCategoriesProvider = FutureProvider<List<CaCategory>>(
  (ref) => ref.watch(currentAffairsRepositoryProvider).categories(),
);

final caMonthsProvider = FutureProvider<CaMonths>((ref) {
  final examId = ref.watch(caQueryProvider.select((q) => q.examId));
  return ref.watch(currentAffairsRepositoryProvider).months(examId: examId);
});

final caItemsProvider = FutureProvider<CaPage>(
  (ref) => ref
      .watch(currentAffairsRepositoryProvider)
      .list(ref.watch(caQueryProvider)),
);

/// Verified-record count, topics and categories for the current selection.
final caSelectionProvider = FutureProvider<CaSelectionInfo>(
  (ref) => ref
      .watch(currentAffairsRepositoryProvider)
      .selection(ref.watch(caQueryProvider)),
);

@immutable
class CaLearnState {
  const CaLearnState({this.running, this.error, this.result});
  final CaLearnType? running;
  final Object? error;
  final CaLearnResult? result;
  bool get busy => running != null;
}

/// Runs one learning action on the current selection (one at a time).
class CaLearnController extends Notifier<CaLearnState> {
  @override
  CaLearnState build() => const CaLearnState();

  String? _key;
  CaLearnType? _keyType;
  CaQuery? _keyQuery;

  /// Same type + same selection = same requestKey (retry / double tap → same set).
  String _requestKey(CaLearnType type, CaQuery q) {
    if (_key == null || _keyType != type || _keyQuery != q) {
      _key =
          'ca-${type.name}-${DateTime.now().microsecondsSinceEpoch}-${Random().nextInt(1 << 30)}';
      _keyType = type;
      _keyQuery = q;
    }
    return _key!;
  }

  Future<CaLearnResult?> run(CaLearnType type, {int? count}) async {
    if (state.busy) return null;
    final q = ref.read(caQueryProvider);
    final examId = q.examId;
    if (examId == null || !q.hasPeriod) return null;
    state = CaLearnState(running: type);
    try {
      final r = await ref
          .read(currentAffairsRepositoryProvider)
          .learn(
            type,
            q,
            examId: examId,
            count: count,
            requestKey: _requestKey(type, q),
          );
      if (!ref.mounted) return null;
      // A finished action starts a fresh key next time (a new set, not the same one).
      _key = null;
      if (type == CaLearnType.notes) {
        ref.read(notesRevisionProvider.notifier).bump();
      }
      if (type == CaLearnType.practice || type == CaLearnType.mock) {
        ref.read(libraryRevisionProvider.notifier).bump();
      }
      state = CaLearnState(result: r);
      return r;
    } on Object catch (e) {
      if (ref.mounted) state = CaLearnState(error: e);
      return null;
    }
  }

  void dismiss() => state = const CaLearnState();
}

final caLearnProvider =
    NotifierProvider.autoDispose<CaLearnController, CaLearnState>(
      CaLearnController.new,
    );
