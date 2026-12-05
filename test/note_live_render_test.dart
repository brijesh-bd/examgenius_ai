// Live notes rendering cost: sections already on screen keep their widget
// (no rebuild) and their Markdown is parsed once, while new blocks stream in.
import 'package:examgenius_ai/features/study_notes/domain/study_note.dart';
import 'package:examgenius_ai/features/study_notes/presentation/screens/note_view_screen.dart';
import 'package:examgenius_ai/features/study_notes/presentation/widgets/note_markdown.dart';
import 'package:examgenius_ai/l10n/app_localizations.dart';
import 'package:flutter/widgets.dart';
import 'package:flutter_test/flutter_test.dart';

String _body(int i) => [
  '### Part $i',
  for (var p = 0; p < 6; p++)
    'Paragraph $p of section $i explains **how it works** with `code` and '
        'a short example. A process is a program in execution.',
  '- point one\n- point two\n  - nested point',
  '| A | B |\n|---|---|\n| 1 | 2 |',
].join('\n\n');

NoteContent _content(int sections) => NoteContent(
  overview: 'Overview of the topic.',
  explanation: [
    for (var i = 0; i < sections; i++) NoteParagraph('Section $i', _body(i)),
  ],
);

void main() {
  final l10n = lookupAppLocalizations(const Locale('en'));

  test(
    'unchanged sections keep the same widget instance while new ones arrive',
    () {
      final reuse = <String, Widget>{};
      Widget explanation(List<NoteSec> s, int i) =>
          s.firstWhere((x) => x.id == 'detailed').body[i];
      final first = noteSections(l10n, _content(3), reuse: reuse);
      final next = noteSections(l10n, _content(4), reuse: reuse);
      for (var i = 0; i < 3; i++) {
        expect(identical(explanation(first, i), explanation(next, i)), isTrue);
      }
      // A section whose text grew (a draft) is rebuilt.
      final grown = _content(4);
      final changed = NoteContent(
        overview: grown.overview,
        explanation: [
          ...grown.explanation.take(3),
          NoteParagraph('Section 3', '${_body(3)}\n\nOne more paragraph.'),
        ],
      );
      final after = noteSections(l10n, changed, reuse: reuse);
      expect(identical(explanation(next, 3), explanation(after, 3)), isFalse);
      // Saved notes (no reuse map) are built as before.
      final a = noteSections(l10n, _content(2));
      final b = noteSections(l10n, _content(2));
      expect(identical(explanation(a, 0), explanation(b, 0)), isFalse);
    },
  );

  test('Markdown of a text is parsed once and gives the same blocks', () {
    final text = _body(1);
    final a = parseNoteMarkdownCached(text);
    final b = parseNoteMarkdownCached(text);
    expect(identical(a, b), isTrue);
    expect(a.length, parseNoteMarkdown(text).length);
    expect(() => a.add(a.first), throwsUnsupportedError, reason: 'read-only');
  });

  test('render cost while 40 sections stream in (parsing, before vs after)', () {
    // Before: every event re-parsed every section on the page.
    // After: each section text is parsed once (cache).
    const sections = 40;
    final texts = [for (var i = 0; i < sections; i++) _body(i)];
    final before = Stopwatch()..start();
    for (var n = 1; n <= sections; n++) {
      for (var i = 0; i < n; i++) {
        parseNoteMarkdown(texts[i]);
      }
    }
    before.stop();
    final after = Stopwatch()..start();
    for (var n = 1; n <= sections; n++) {
      for (var i = 0; i < n; i++) {
        parseNoteMarkdownCached(texts[i]);
      }
    }
    after.stop();
    // ignore: avoid_print
    print(
      'parse work for $sections streamed sections: '
      'before ${before.elapsedMilliseconds} ms (${sections * (sections + 1) ~/ 2} parses), '
      'after ${after.elapsedMilliseconds} ms ($sections parses)',
    );
    expect(after.elapsedMicroseconds, lessThan(before.elapsedMicroseconds));
  });
}
