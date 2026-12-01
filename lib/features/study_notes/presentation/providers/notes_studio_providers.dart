import 'package:flutter_riverpod/flutter_riverpod.dart';

import '../../../../localization/settings_providers.dart';
import '../../../../core/network/api_client.dart';
import '../../../question_generator/domain/concept_hierarchy.dart';
import '../../domain/study_note.dart';
import 'study_notes_providers.dart';

/// Where the AI Study Notes screen starts (old links keep working):
/// any of category / exam / subject / topic may be given.
typedef NotesStudioArgs = ({
  String? categoryId,
  String? examId,
  String? subjectId,
  String? targetId,
  String? language,
});

/// Most notes one batch generates (each one is a separate AI request).
const kMaxNotesBatch = 5;

enum NoteGenStatus { pending, generating, generated, failed }

/// One selected syllabus node of a multi-topic generation.
class NoteBatchItem {
  const NoteBatchItem(
    this.id, {
    this.status = NoteGenStatus.pending,
    this.noteId,
    this.error,
  });
  final String id;
  final NoteGenStatus status;

  /// The saved note (only once the server confirmed saving it).
  final String? noteId;
  final Object? error;
}

/// One progressive selection: category → exam → subject → topic (a syllabus
/// node of any level, or a flat topic id), then complete notes generation.
class NotesStudio {
  const NotesStudio({
    this.categoryId,
    this.examId,
    this.subjectId,
    this.targetId,
    required this.language,
    this.variant = 'standard',
    this.generating = false,
    this.startedAt,
    this.error,
    this.stage,
    this.joined = false,
    this.partial,
    this.result,
    this.resultSource,
    this.selection = const {},
    this.batch = const [],
    this.batchRunning = false,
  });

  final String? categoryId;
  final String? examId;
  final String? subjectId;

  /// Selected topic: node id (tree subjects) or topic id (flat subjects).
  final String? targetId;
  final String language;

  /// Notes style for a single topic ('standard' = shared Standard Notes).
  final String variant;

  final bool generating;

  /// When the current generation started (real elapsed time is shown).
  final DateTime? startedAt;
  final Object? error;

  /// Real stage reported by the server while generating.
  final NotesStage? stage;

  /// The same topic was already being generated: this request shares it.
  final bool joined;

  /// Readable part of the notes so far; kept if the connection drops.
  final NoteContent? partial;

  /// The saved note once done (source: saved / cache / ai / joined).
  final StudyNote? result;
  final String? resultSource;

  /// Tree subjects: the student's explicit selection, normalised (a fully
  /// selected topic stands for its sub-tree; chapters are never in it).
  /// Exactly one node → [targetId] is that node (single-topic flow).
  final Set<String> selection;

  /// Multi-topic generation: one item per selected node, in syllabus order.
  final List<NoteBatchItem> batch;
  final bool batchRunning;

  bool get busy => generating || batchRunning;

  bool get canGenerate => examId != null && targetId != null && !busy;

  /// Two or more nodes selected (one note each), within the batch limit.
  bool get canGenerateBatch =>
      examId != null &&
      selection.length > 1 &&
      selection.length <= kMaxNotesBatch &&
      !busy;

  NotesStudio copyWith({
    String? Function()? categoryId,
    String? Function()? examId,
    String? Function()? subjectId,
    String? Function()? targetId,
    String? language,
    String? variant,
    bool? generating,
    DateTime? Function()? startedAt,
    Object? Function()? error,
    NotesStage? Function()? stage,
    bool? joined,
    NoteContent? Function()? partial,
    StudyNote? Function()? result,
    String? Function()? resultSource,
    Set<String>? selection,
    List<NoteBatchItem>? batch,
    bool? batchRunning,
  }) => NotesStudio(
    categoryId: categoryId == null ? this.categoryId : categoryId(),
    examId: examId == null ? this.examId : examId(),
    subjectId: subjectId == null ? this.subjectId : subjectId(),
    targetId: targetId == null ? this.targetId : targetId(),
    language: language ?? this.language,
    variant: variant ?? this.variant,
    generating: generating ?? this.generating,
    startedAt: startedAt == null ? this.startedAt : startedAt(),
    error: error == null ? this.error : error(),
    stage: stage == null ? this.stage : stage(),
    joined: joined ?? this.joined,
    partial: partial == null ? this.partial : partial(),
    result: result == null ? this.result : result(),
    resultSource: resultSource == null ? this.resultSource : resultSource(),
    selection: selection ?? this.selection,
    batch: batch ?? this.batch,
    batchRunning: batchRunning ?? this.batchRunning,
  );
}

class NotesStudioController extends Notifier<NotesStudio> {
  NotesStudioController(this.args);

  final NotesStudioArgs args;

  /// Same request object until the selection changes, so a retry after a
  /// failure or timeout reuses the idempotency key (never a duplicate note).
  NotesRequest? _pending;

  /// Batch requests by node id, kept until the selection or language
  /// changes: retrying a failed item reuses its key (never a duplicate note).
  final Map<String, NotesRequest> _batchRequests = {};

  @override
  NotesStudio build() => NotesStudio(
    categoryId: args.categoryId,
    examId: args.examId,
    subjectId: args.subjectId,
    targetId: args.targetId,
    // Old links preselect one node: show it ticked. A chapter link (old
    // single-pick allowed chapters) still opens its overview, but is never
    // put into the selection (chapter ids are "<prefix>.<slug>").
    selection: {
      if (args.targetId != null &&
          isConceptNode(args.targetId!) &&
          '.'.allMatches(args.targetId!).length >= 2)
        args.targetId!,
    },
    language:
        args.language ??
        (ref.read(localeProvider).languageCode == 'hi' ? 'hi' : 'en'),
  );

  void _set(NotesStudio next) {
    if (state.busy) return; // selection is locked while generating
    _pending = null;
    _batchRequests.clear();
    state = next.copyWith(error: () => null, batch: const []);
  }

  /// A new category clears everything below it.
  void selectCategory(String id) {
    if (id == state.categoryId) return;
    _set(
      state.copyWith(
        categoryId: () => id,
        examId: () => null,
        subjectId: () => null,
        targetId: () => null,
        selection: const {},
      ),
    );
  }

  void selectExam(String id, {String? categoryId}) {
    if (id == state.examId) return;
    _set(
      state.copyWith(
        categoryId: categoryId == null ? null : () => categoryId,
        examId: () => id,
        subjectId: () => null,
        targetId: () => null,
        selection: const {},
      ),
    );
  }

  void selectSubject(String id) {
    if (id == state.subjectId) return;
    _set(
      state.copyWith(
        subjectId: () => id,
        targetId: () => null,
        selection: const {},
      ),
    );
  }

  /// Tapping the selected topic again clears it.
  void pick(String id) =>
      _set(state.copyWith(targetId: () => id == state.targetId ? null : id));

  /// Tree subjects: checks / unchecks a topic, subtopic or micro-topic (and
  /// everything under it). Chapters are navigation only and never selected.
  void toggleNode(ConceptHierarchy tree, String id) {
    if (state.busy) return;
    final next = tree.toggle(id, state.selection, lockChapters: true);
    final ordered = tree.ordered(next);
    _set(
      state.copyWith(
        selection: next,
        targetId: () => ordered.length == 1 ? ordered.single : null,
      ),
    );
  }

  /// Clears the whole selection.
  void clearSelection() =>
      _set(state.copyWith(selection: const {}, targetId: () => null));

  void setVariant(String v) {
    if (v == state.variant || !kNoteVariants.contains(v)) return;
    _set(state.copyWith(variant: v));
  }

  void setLanguage(String code) {
    if (code == state.language) return;
    _set(state.copyWith(language: code));
  }

  /// Generates and saves complete notes. Returns the note, or null on
  /// failure (the error is in [state]; nothing was saved or counted).
  Future<StudyNote?> generate({bool regenerate = false}) async {
    if (!state.canGenerate) return null;
    final request = _pending ??= NotesRequest.complete(
      examId: state.examId!,
      topicId: state.targetId!,
      language: state.language,
      variant: state.variant,
    );
    state = state.copyWith(
      generating: true,
      startedAt: DateTime.now,
      error: () => null,
      stage: () => NotesStage.checking,
      joined: false,
      partial: () => null,
      result: () => null,
      resultSource: () => null,
    );
    final repo = ref.read(studyNotesRepositoryProvider);
    // One automatic resume after a dropped connection: same request key, so
    // the server returns the saved note or rejoins (never a second AI call).
    for (var attempt = 0; ; attempt++) {
      try {
        await for (final e in repo.generateStream(
          request,
          regenerate: regenerate && attempt == 0,
        )) {
          if (!ref.mounted) break;
          switch (e) {
            case NotesStatus(:final stage, :final joined):
              state = state.copyWith(
                stage: () => stage,
                joined: joined || state.joined,
              );
            case NotesPartial(:final content):
              state = state.copyWith(partial: () => content);
            case NotesDone(:final note, :final source):
              ref.read(notesRevisionProvider.notifier).bump();
              if (!ref.mounted) return note;
              _pending = null;
              state = state.copyWith(
                generating: false,
                startedAt: () => null,
                stage: () => null,
                result: () => note,
                resultSource: () => source,
              );
              return note;
          }
        }
        if (!ref.mounted) return null;
        throw const ApiException('Connection lost', isNetwork: true);
      } catch (e) {
        final dropped = e is ApiException && e.isNetwork;
        if (dropped && attempt == 0 && ref.mounted) continue;
        if (ref.mounted) {
          // The partial notes stay visible; Retry resumes with the same key.
          state = state.copyWith(
            generating: false,
            startedAt: () => null,
            stage: () => null,
            error: () => e,
          );
        }
        return null;
      }
    }
  }

  /// One note per selected node ([orderedIds] in syllabus order), one after
  /// another, through the same stream API as a single note. An item counts
  /// as generated only once the server confirmed saving it. Running it again
  /// skips generated items and retries failed ones with their own key.
  Future<void> generateBatch(List<String> orderedIds) async {
    if (!state.canGenerateBatch ||
        orderedIds.length != state.selection.length) {
      return;
    }
    final before = {for (final b in state.batch) b.id: b};
    final items = [
      for (final id in orderedIds)
        before[id]?.status == NoteGenStatus.generated
            ? before[id]!
            : NoteBatchItem(id),
    ];
    state = state.copyWith(batchRunning: true, batch: items, error: () => null);
    final repo = ref.read(studyNotesRepositoryProvider);
    void update(int i, NoteBatchItem item) {
      if (!ref.mounted) return;
      final next = [...state.batch]..[i] = item;
      state = state.copyWith(batch: next);
    }

    for (var i = 0; i < items.length; i++) {
      if (!ref.mounted) return;
      final id = items[i].id;
      if (items[i].status == NoteGenStatus.generated) continue;
      update(i, NoteBatchItem(id, status: NoteGenStatus.generating));
      final request = _batchRequests[id] ??= NotesRequest.complete(
        examId: state.examId!,
        topicId: id,
        language: state.language,
      );
      try {
        StudyNote? note;
        // One resume after a dropped connection (same key: no second note).
        for (var attempt = 0; note == null; attempt++) {
          try {
            await for (final e in repo.generateStream(request)) {
              if (e is NotesDone) note = e.note;
            }
            if (note == null) {
              throw const ApiException('Connection lost', isNetwork: true);
            }
          } on ApiException catch (e) {
            if (!e.isNetwork || attempt > 0 || !ref.mounted) rethrow;
          }
        }
        if (!ref.mounted) return;
        ref.read(notesRevisionProvider.notifier).bump();
        update(
          i,
          NoteBatchItem(id, status: NoteGenStatus.generated, noteId: note.id),
        );
      } catch (e) {
        update(i, NoteBatchItem(id, status: NoteGenStatus.failed, error: e));
        // Quota used up / AI not configured: the next items would fail too.
        final code = e is ApiException ? e.code : null;
        if (code == 'AI_QUOTA_EXHAUSTED' || code == 'AI_NOT_CONFIGURED') break;
      }
    }
    if (ref.mounted) state = state.copyWith(batchRunning: false);
  }

  /// Leaves the kept partial notes and goes back to the selection.
  void dismissPartial() {
    if (state.generating) return;
    state = state.copyWith(partial: () => null, error: () => null);
  }

  /// The result was opened; the screen is ready for the next topic.
  void clearResult() {
    if (state.result == null) return;
    state = state.copyWith(result: () => null, resultSource: () => null);
  }
}

final notesStudioProvider = NotifierProvider.autoDispose
    .family<NotesStudioController, NotesStudio, NotesStudioArgs>(
      NotesStudioController.new,
    );

typedef TopicSummaryKey = ({String examId, String targetId, String language});

/// Topic overview before notes (cached on the server, shared by students).
final topicSummaryProvider = FutureProvider.autoDispose
    .family<TopicSummary, TopicSummaryKey>(
      (ref, k) => ref
          .watch(studyNotesRepositoryProvider)
          .topicSummary(
            examId: k.examId,
            targetId: k.targetId,
            language: k.language,
          ),
      // No silent background retries of an AI call: the overview shows the
      // failure and a Retry button (and never blocks generating the notes).
      retry: (_, _) => null,
    );

typedef NotesProgressKey = ({String examId, String subjectId});

/// Syllabus nodes of one exam × subject with SAVED notes (refreshes whenever
/// a note is created or deleted). Progress is derived from the tree.
final notesProgressProvider = FutureProvider.autoDispose
    .family<Set<String>, NotesProgressKey>((ref, k) {
      ref.watch(notesRevisionProvider);
      return ref
          .watch(studyNotesRepositoryProvider)
          .notedNodes(k.examId, k.subjectId);
    });
