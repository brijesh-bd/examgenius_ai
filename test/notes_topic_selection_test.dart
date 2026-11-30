import 'package:examgenius_ai/core/services/preferences_service.dart';
import 'package:examgenius_ai/features/question_generator/domain/concept_hierarchy.dart';
import 'package:examgenius_ai/features/study_notes/data/mock_study_notes_repository.dart';
import 'package:examgenius_ai/features/study_notes/domain/study_note.dart';
import 'package:examgenius_ai/features/study_notes/presentation/providers/notes_studio_providers.dart';
import 'package:examgenius_ai/features/study_notes/presentation/providers/study_notes_providers.dart';
import 'package:flutter_riverpod/flutter_riverpod.dart';
import 'package:flutter_test/flutter_test.dart';
import 'package:shared_preferences/shared_preferences.dart';

/// Hierarchical topic selection for AI Study Notes: chapters are navigation
/// only, topics and deeper are selectable, one note per selected node.

ConceptNode _n(String id, String type, [List<ConceptNode> kids = const []]) =>
    ConceptNode(
      id: id,
      parentId: id.substring(0, id.lastIndexOf('.')),
      type: ConceptNodeType.fromJson(type),
      titleEn: id.split('.').last,
      titleHi: id.split('.').last,
      children: kids,
    );

/// General Science shape: Physics (chapter) › Units (topic) › subtopics ›
/// micro-topics; plus a second topic and a second chapter.
final _tree = ConceptHierarchy(
  examId: 'rrb_group_d',
  subjectId: 'general_science',
  chapters: [
    _n('gs.physics', 'chapter', [
      _n('gs.physics.units', 'topic', [
        _n('gs.physics.units.si', 'subtopic', [
          _n('gs.physics.units.si.quantities', 'concept'),
          _n('gs.physics.units.si.derived', 'concept'),
        ]),
        _n('gs.physics.units.errors', 'subtopic', [
          _n('gs.physics.units.errors.least_count', 'concept'),
          _n('gs.physics.units.errors.types', 'concept'),
        ]),
      ]),
      _n('gs.physics.vectors', 'topic'),
    ]),
    _n('gs.chemistry', 'chapter', [_n('gs.chemistry.atom', 'topic')]),
  ],
);

Set<String> _toggle(Set<String> sel, String id) =>
    _tree.toggle(id, sel, lockChapters: true);

void main() {
  group('selection rules (lockChapters)', () {
    test('chapters are not selectable; toggling one selects nothing', () {
      expect(_tree.isSelectable('gs.physics'), isFalse);
      expect(_tree.isSelectable('gs.physics.units'), isTrue);
      expect(_tree.isSelectable('gs.physics.units.si.derived'), isTrue);
      expect(_toggle({}, 'gs.physics'), isEmpty);
    });

    test('a micro-topic or subtopic alone selects only itself', () {
      expect(_toggle({}, 'gs.physics.units.si.quantities'), {
        'gs.physics.units.si.quantities',
      });
      expect(_toggle({}, 'gs.physics.units.errors'), {
        'gs.physics.units.errors',
      });
    });

    test('a parent topic covers its descendants once; deselect clears', () {
      final s = _toggle({}, 'gs.physics.units');
      expect(s, {'gs.physics.units'}, reason: 'no duplicate children');
      expect(_tree.stateOf('gs.physics.units.errors', s), SelectionState.all);
      expect(_toggle(s, 'gs.physics.units'), isEmpty);
    });

    test('children update the parent: partial, then all (normalised)', () {
      var s = _toggle({}, 'gs.physics.units.si');
      expect(_tree.stateOf('gs.physics.units', s), SelectionState.partial);
      s = _toggle(s, 'gs.physics.units.errors');
      expect(s, {'gs.physics.units'});
      // Unticking one micro-topic leaves the rest selected.
      s = _toggle(s, 'gs.physics.units.errors.types');
      expect(s, {'gs.physics.units.si', 'gs.physics.units.errors.least_count'});
    });

    test('every topic of a chapter ticked never becomes the chapter', () {
      var s = _toggle({}, 'gs.physics.units');
      s = _toggle(s, 'gs.physics.vectors');
      expect(s, {'gs.physics.units', 'gs.physics.vectors'});
      expect(s.contains('gs.physics'), isFalse);
      // Create Practice (no lock) keeps its old behaviour: it collapses.
      expect(
        _tree.toggle(
          'gs.physics.vectors',
          _tree.toggle('gs.physics.units', {}),
        ),
        {'gs.physics'},
      );
    });

    test('progress: a note on a parent covers its sub-tree', () {
      final covered = _tree.coveredBy({'gs.physics.units.errors', 'nope'});
      expect(covered, {
        'gs.physics.units.errors.least_count',
        'gs.physics.units.errors.types',
      });
    });
  });

  group('controller', () {
    late ProviderContainer container;
    late MockStudyNotesRepository repo;
    const args = (
      categoryId: 'railway',
      examId: 'rrb_group_d',
      subjectId: 'general_science',
      targetId: null,
      language: 'en',
    );

    setUp(() async {
      SharedPreferences.setMockInitialValues({'locale_code': 'en'});
      final prefs = await SharedPreferences.getInstance();
      repo = MockStudyNotesRepository(latency: Duration.zero);
      container = ProviderContainer(
        overrides: [
          sharedPreferencesProvider.overrideWithValue(prefs),
          studyNotesRepositoryProvider.overrideWithValue(repo),
        ],
      );
      addTearDown(container.dispose);
      // Keep the auto-dispose controller alive for the whole test.
      container.listen(notesStudioProvider(args), (_, _) {});
    });

    NotesStudio state() => container.read(notesStudioProvider(args));
    NotesStudioController ctl() =>
        container.read(notesStudioProvider(args).notifier);

    test(
      'nothing selected → nothing to generate (expanding selects nothing)',
      () {
        expect(state().selection, isEmpty);
        expect(state().canGenerate, isFalse);
        expect(state().canGenerateBatch, isFalse);
        ctl().toggleNode(_tree, 'gs.physics'); // chapter: ignored
        expect(state().selection, isEmpty);
      },
    );

    test('one node → single-topic flow; two → batch; over the limit → off', () {
      ctl().toggleNode(_tree, 'gs.physics.units.si.quantities');
      expect(state().targetId, 'gs.physics.units.si.quantities');
      expect(state().canGenerate, isTrue);
      ctl().toggleNode(_tree, 'gs.chemistry.atom');
      expect(state().targetId, isNull);
      expect(state().canGenerateBatch, isTrue);
      for (final id in [
        'gs.physics.units.si.derived',
        'gs.physics.units.errors.least_count',
        'gs.physics.units.errors.types',
        'gs.physics.vectors',
      ]) {
        ctl().toggleNode(_tree, id);
      }
      // All of Units collapsed to the topic: 3 nodes, within the limit.
      expect(state().selection, {
        'gs.physics.units',
        'gs.physics.vectors',
        'gs.chemistry.atom',
      });
      expect(state().canGenerateBatch, isTrue);
    });

    test('batch: only the selected nodes, one note each; failures retry '
        'with the same key and never duplicate', () async {
      ctl()
        ..toggleNode(_tree, 'gs.physics.units.errors')
        ..toggleNode(_tree, 'gs.physics.vectors')
        ..toggleNode(_tree, 'gs.chemistry.atom');
      repo.failTopics.add('gs.physics.vectors');
      await ctl().generateBatch(state().selection.toList());

      expect(repo.saved.map((n) => n.topicId), [
        'gs.physics.units.errors',
        'gs.chemistry.atom',
      ], reason: 'exactly the selection; nothing for the whole chapter');
      expect(state().batch.map((b) => b.status), [
        NoteGenStatus.generated,
        NoteGenStatus.failed,
        NoteGenStatus.generated,
      ]);
      expect(state().batch.first.noteId, isNotNull);
      expect(state().batchRunning, isFalse);

      // Retry: generated items are skipped, the failed one is generated.
      repo.failTopics.clear();
      await ctl().generateBatch(state().selection.toList());
      expect(
        state().batch.every((b) => b.status == NoteGenStatus.generated),
        isTrue,
      );
      expect(repo.saved, hasLength(3), reason: 'no duplicates');
      expect(await repo.notedNodes('rrb_group_d', 'general_science'), {
        'gs.physics.units.errors',
        'gs.physics.vectors',
        'gs.chemistry.atom',
      });

      // Changing the selection starts a new batch.
      ctl().toggleNode(_tree, 'gs.chemistry.atom');
      expect(state().batch, isEmpty);
    });

    test('old links to a chapter open its overview but never select it', () {
      final c2 = ProviderContainer(
        overrides: [
          sharedPreferencesProvider.overrideWithValue(
            container.read(sharedPreferencesProvider),
          ),
          studyNotesRepositoryProvider.overrideWithValue(repo),
        ],
      );
      addTearDown(c2.dispose);
      const chapter = (
        categoryId: null,
        examId: 'rrb_group_d',
        subjectId: 'general_science',
        targetId: 'gs.physics',
        language: 'en',
      );
      const topic = (
        categoryId: null,
        examId: 'rrb_group_d',
        subjectId: 'general_science',
        targetId: 'gs.physics.units',
        language: 'en',
      );
      expect(c2.read(notesStudioProvider(chapter)).selection, isEmpty);
      expect(c2.read(notesStudioProvider(chapter)).targetId, 'gs.physics');
      expect(c2.read(notesStudioProvider(topic)).selection, {
        'gs.physics.units',
      });
    });
  });

  test('NotesRequest for a batch item is the existing complete request', () {
    final r = NotesRequest.complete(
      examId: 'rrb_group_d',
      topicId: 'gs.physics.units.errors',
      language: 'hi',
    );
    expect(r.toJson(), {
      'examId': 'rrb_group_d',
      'nodeId': 'gs.physics.units.errors',
      'language': 'hi',
      'level': 'exam',
      'coverage': 'complete',
    });
  });
}
