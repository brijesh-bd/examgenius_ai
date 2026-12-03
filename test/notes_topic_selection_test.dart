import 'package:examgenius_ai/core/services/preferences_service.dart';
import 'package:examgenius_ai/features/question_generator/domain/concept_hierarchy.dart';
import 'package:examgenius_ai/features/study_notes/data/mock_study_notes_repository.dart';
import 'package:examgenius_ai/features/study_notes/domain/study_note.dart';
import 'package:examgenius_ai/features/study_notes/presentation/providers/notes_studio_providers.dart';
import 'package:examgenius_ai/features/study_notes/presentation/providers/study_notes_providers.dart';
import 'package:flutter_riverpod/flutter_riverpod.dart';
import 'package:flutter_test/flutter_test.dart';
import 'package:shared_preferences/shared_preferences.dart';

/// Hierarchical topic selection for AI Study Notes: parents (chapters, topics
/// with children) only expand; exactly ONE final-level subtopic is selected.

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

    test('nothing selected → Generate off; parents (chapter, topic, '
        'intermediate subtopic) can never be selected', () {
      expect(state().leaf, isNull);
      expect(state().canGenerate, isFalse);
      for (final parent in [
        'gs.physics', // chapter
        'gs.physics.units', // topic with children
        'gs.physics.units.si', // intermediate subtopic with children
      ]) {
        ctl().selectLeaf(_tree, parent);
        expect(state().leaf, isNull, reason: parent);
        expect(state().selection, isEmpty, reason: 'no children selected');
        expect(state().canGenerate, isFalse);
      }
    });

    test('strict single selection: a second leaf replaces the first; '
        'tapping the selected leaf or Clear deselects', () {
      ctl().selectLeaf(_tree, 'gs.physics.units.si.quantities');
      expect(state().selection, {'gs.physics.units.si.quantities'});
      expect(state().targetId, 'gs.physics.units.si.quantities');
      expect(state().canGenerate, isTrue);

      ctl().selectLeaf(_tree, 'gs.chemistry.atom'); // a topic that is a leaf
      expect(state().selection, {'gs.chemistry.atom'}, reason: 'exactly one');
      expect(state().leaf!.subtopicId, 'gs.chemistry.atom');

      ctl().selectLeaf(_tree, 'gs.chemistry.atom'); // same leaf → off
      expect(state().selection, isEmpty);
      expect(state().canGenerate, isFalse);

      ctl().selectLeaf(_tree, 'gs.physics.units.errors.types');
      ctl().clearSelection();
      expect(state().leaf, isNull);
      expect(state().targetId, isNull);
    });

    test(
      'the leaf carries its hierarchy (subject, chapter, topic, subtopic)',
      () {
        ctl().selectLeaf(_tree, 'gs.physics.units.errors.least_count');
        final leaf = state().leaf!;
        expect(leaf.toJson(), {
          'subjectId': 'general_science',
          'chapterId': 'gs.physics',
          'topicId': 'gs.physics.units',
          'subtopicId': 'gs.physics.units.errors.least_count',
        });
        ctl().selectLeaf(_tree, 'gs.physics.vectors'); // leaf at topic level
        expect(state().leaf!.toJson(), {
          'subjectId': 'general_science',
          'chapterId': 'gs.physics',
          'topicId': 'gs.physics.vectors',
          'subtopicId': 'gs.physics.vectors',
        });
      },
    );

    test(
      'generate: notes only for the ONE selected leaf, with its hierarchy',
      () async {
        ctl().selectLeaf(_tree, 'gs.physics.units.errors.least_count');
        final note = await ctl().generate();
        expect(note, isNotNull);
        expect(repo.saved.map((n) => n.topicId), [
          'gs.physics.units.errors.least_count',
        ], reason: 'no sibling, parent or chapter notes');
        expect(
          repo.lastRequest?.leaf?.subtopicId,
          'gs.physics.units.errors.least_count',
        );
        expect(repo.lastRequest?.toJson()['selection'], {
          'subjectId': 'general_science',
          'chapterId': 'gs.physics',
          'topicId': 'gs.physics.units',
          'subtopicId': 'gs.physics.units.errors.least_count',
        });
      },
    );

    test(
      'changing the syllabus context (subject / exam) clears the selection',
      () {
        ctl().selectLeaf(_tree, 'gs.physics.vectors');
        ctl().selectSubject('reasoning');
        expect(state().leaf, isNull);
        expect(state().selection, isEmpty);
        ctl().selectSubject('general_science');
        ctl().selectLeaf(_tree, 'gs.physics.vectors');
        ctl().selectExam('rrb_alp');
        expect(state().leaf, isNull);
      },
    );

    test('old links: a leaf is restored as the selection; a parent only '
        'opens its overview and is never selected', () {
      ProviderContainer fresh() {
        final c = ProviderContainer(
          overrides: [
            sharedPreferencesProvider.overrideWithValue(
              container.read(sharedPreferencesProvider),
            ),
            studyNotesRepositoryProvider.overrideWithValue(repo),
          ],
        );
        addTearDown(c.dispose);
        return c;
      }

      ({
        String? categoryId,
        String? examId,
        String? subjectId,
        String? targetId,
        String? language,
      })
      link(String id) => (
        categoryId: null,
        examId: 'rrb_group_d',
        subjectId: 'general_science',
        targetId: id,
        language: 'en',
      );
      final c1 = fresh();
      final parent = link('gs.physics.units');
      c1.listen(notesStudioProvider(parent), (_, _) {});
      c1.read(notesStudioProvider(parent).notifier).restoreLeaf(_tree);
      expect(c1.read(notesStudioProvider(parent)).targetId, 'gs.physics.units');
      expect(c1.read(notesStudioProvider(parent)).leaf, isNull);
      expect(c1.read(notesStudioProvider(parent)).canGenerate, isFalse);

      final c2 = fresh();
      final leafLink = link('gs.physics.units.si.derived');
      c2.listen(notesStudioProvider(leafLink), (_, _) {});
      c2.read(notesStudioProvider(leafLink).notifier).restoreLeaf(_tree);
      expect(
        c2.read(notesStudioProvider(leafLink)).leaf?.subtopicId,
        'gs.physics.units.si.derived',
      );
      expect(c2.read(notesStudioProvider(leafLink)).canGenerate, isTrue);
    });
  });

  test(
    'NotesRequest without a leaf is unchanged (flat topics, old callers)',
    () {
      const r = NotesRequest.complete(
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
    },
  );
}
