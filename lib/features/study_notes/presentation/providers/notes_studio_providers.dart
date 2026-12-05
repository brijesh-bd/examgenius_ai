import 'dart:async';

import 'package:flutter_riverpod/flutter_riverpod.dart';

import '../../../../localization/settings_providers.dart';
import '../../../../core/network/api_client.dart';
import '../../../question_generator/domain/concept_hierarchy.dart';
import '../../domain/live_note.dart';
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
    this.leaf,
  });

  /// Tree subjects: the ONE selected final-level subtopic (strict single
  /// selection; parents only expand / collapse). Null = nothing selected.
  final NotesLeaf? leaf;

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

  /// Exactly one valid target: a selected leaf (tree subjects) or a topic
  /// chip (subjects without a tree, where the topic is the leaf).
  bool get canGenerate =>
      examId != null &&
      targetId != null &&
      !busy &&
      (!isConceptNode(targetId!) || leaf?.subtopicId == targetId);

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
    NotesLeaf? Function()? leaf,
  }) {
    final nextTarget = targetId == null ? this.targetId : targetId();
    return NotesStudio(
      categoryId: categoryId == null ? this.categoryId : categoryId(),
      examId: examId == null ? this.examId : examId(),
      subjectId: subjectId == null ? this.subjectId : subjectId(),
      targetId: nextTarget,
      // The leaf always matches the target: any other target change drops it.
      leaf: leaf != null
          ? leaf()
          : (this.leaf?.subtopicId == nextTarget ? this.leaf : null),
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
}

class NotesStudioController extends Notifier<NotesStudio> {
  NotesStudioController(this.args);

  final NotesStudioArgs args;

  /// Same request object until the selection changes, so a retry after a
  /// failure or timeout reuses the idempotency key (never a duplicate note).
  NotesRequest? _pending;

  /// The running notes stream. Cancelled as soon as the screen goes away, so
  /// the HTTP connection closes at once (the server still finishes and saves
  /// the note; reopening with the same request returns it).
  StreamIterator<NotesStreamEvent>? _events;

  @override
  NotesStudio build() {
    ref.onDispose(() {
      _events?.cancel();
      _events = null;
    });
    return _initial();
  }

  NotesStudio _initial() => NotesStudio(
    categoryId: args.categoryId,
    examId: args.examId,
    subjectId: args.subjectId,
    // Old links preselect one node: its overview opens; it becomes the
    // selected leaf once the tree has loaded and confirms it is a leaf
    // (restoreLeaf). A parent node is never selected.
    targetId: args.targetId,
    language:
        args.language ??
        (ref.read(localeProvider).languageCode == 'hi' ? 'hi' : 'en'),
  );

  void _set(NotesStudio next) {
    if (state.busy) return; // selection is locked while generating
    _pending = null;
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

  /// Tree subjects — strict single selection of a final-level subtopic:
  /// selecting a leaf replaces the previous one; tapping the selected leaf
  /// again clears it; parents (chapters, topics with children) are ignored.
  void selectLeaf(ConceptHierarchy tree, String id) {
    if (state.busy) return;
    final node = tree.node(id);
    if (node == null || !node.isLeaf) return;
    if (state.leaf?.subtopicId == id) return clearSelection();
    final path = [for (final n in tree.pathOf(id)) n.id];
    _set(
      state.copyWith(
        targetId: () => id,
        selection: {id},
        leaf: () => NotesLeaf.fromPath(
          state.subjectId ?? conceptSubjectOf(id) ?? '',
          path,
        ),
      ),
    );
  }

  /// Old links: once the tree is loaded, a preselected LEAF becomes the
  /// selection (a preselected parent is left as an overview only).
  void restoreLeaf(ConceptHierarchy tree) {
    final id = state.targetId;
    if (id == null || state.leaf != null || state.busy) return;
    if (tree.node(id)?.isLeaf != true) return;
    selectLeaf(tree, id);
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
      leaf: state.leaf,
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
    // Blocks by position: the replay after a reconnect never duplicates, and
    // what is already on screen is never cleared (only a server `reset` does).
    final live = LiveNoteAssembler();
    // One automatic resume after a dropped connection: same request key, so
    // the server returns the saved note or rejoins (never a second AI call).
    for (var attempt = 0; ; attempt++) {
      final events = _events = StreamIterator(
        repo.generateStream(request, regenerate: regenerate && attempt == 0),
      );
      try {
        while (await events.moveNext()) {
          if (!ref.mounted) break;
          final e = events.current;
          switch (e) {
            case NotesStatus(:final stage, :final joined):
              state = state.copyWith(
                stage: () => stage,
                joined: joined || state.joined,
              );
            case NotesPartial(:final content):
              state = state.copyWith(partial: () => content);
            case NotesBlock() || NotesDraft() || NotesReset():
              // Only rebuild when the visible note actually changed.
              if (live.apply(e)) {
                state = state.copyWith(partial: () => live.content());
              }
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
        if (!ref.mounted) return null; // screen closed: nothing to show
        final dropped = e is ApiException && e.isNetwork;
        if (dropped && attempt == 0) continue;
        // The partial notes stay visible; Retry resumes with the same key.
        state = state.copyWith(
          generating: false,
          startedAt: () => null,
          stage: () => null,
          error: () => e,
        );
        return null;
      } finally {
        // Every exit closes this attempt's stream (and its HTTP connection).
        // Not awaited: after a stream error the cancel future may never
        // complete, and nothing here depends on it.
        unawaited(events.cancel());
        if (identical(_events, events)) _events = null;
      }
    }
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
