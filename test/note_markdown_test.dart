import 'package:examgenius_ai/features/study_notes/domain/study_note.dart';
import 'package:examgenius_ai/features/study_notes/presentation/widgets/note_blocks.dart';
import 'package:examgenius_ai/features/study_notes/presentation/widgets/note_markdown.dart';
import 'package:flutter/material.dart';
import 'package:flutter_test/flutter_test.dart';

/// The structured notes renderer (notes prompt v4 text format).

const _osi = '''
The OSI Model consists of seven layers. Each layer performs a specific function.

### 1. Application Layer

**Definition:** Provides network services to end-user applications.

**Main functions:**
- Provides application-level network services.
- Supports communication between applications.
  - e.g. e-mail and file transfer

**Protocols:**
- HTTP
- FTP

> The Application Layer is the topmost layer of the OSI Model.

| Layer | PDU |
|---|---|
| Transport | Segment |
| Network | Packet |

1. Data is created.
2. It is passed down the layers.

```
GET /index.html HTTP/1.1
```
''';

void main() {
  group('parse', () {
    test('OSI-style text becomes headings, lists, note, table and code', () {
      final b = parseNoteMarkdown(_osi);
      expect(b.map((x) => x.runtimeType.toString()), [
        'MdParagraph',
        'MdHeading',
        'MdParagraph', // **Definition:** …
        'MdParagraph', // **Main functions:**
        'MdList',
        'MdParagraph', // **Protocols:**
        'MdList',
        'MdQuote',
        'MdTable',
        'MdList',
        'MdCode',
      ]);
      final fns = b[4] as MdList;
      expect(fns.items.map((i) => i.depth), [0, 0, 1], reason: 'nested');
      final steps = b[9] as MdList;
      expect(steps.items.map((i) => i.number), [1, 2]);
      final table = b[8] as MdTable;
      expect(table.headers, ['Layer', 'PDU']);
      expect(table.rows, [
        ['Transport', 'Segment'],
        ['Network', 'Packet'],
      ]);
    });

    test('old plain-text notes stay paragraphs (nothing lost)', () {
      final b = parseNoteMarkdown(
        'First paragraph.\nSecond line.\n\nNext one.',
      );
      expect(b, hasLength(2));
      expect((b.first as MdParagraph).text, 'First paragraph.\nSecond line.');
    });

    test('run-together points are split; decimals and years are not', () {
      expect(
        tidyNoteText('Layers: 1. Application 2. Presentation 3. Session'),
        'Layers:\n1. Application\n2. Presentation\n3. Session',
      );
      expect(tidyNoteText('Uses • HTTP • FTP'), 'Uses\n- HTTP\n- FTP');
      expect(
        tidyNoteText('g = 9.8 and v2.0 in 1984'),
        'g = 9.8 and v2.0 in 1984',
      );
    });

    test('inline bold / italic / code; unclosed markers stay text', () {
      String plain(List<InlineSpan> s) =>
          s.map((x) => (x as TextSpan).text).join();
      final s = noteInlineSpans(
        '**Definition:** a *small* `x = 1` 2 * 3',
        null,
      );
      expect(plain(s), 'Definition: a small x = 1 2 * 3');
      expect((s.first as TextSpan).style?.fontWeight, FontWeight.w700);
    });
  });

  group('render', () {
    Future<void> pumpAt(WidgetTester tester, double width, Widget child) async {
      tester.view.physicalSize = Size(width * 3, 2400);
      tester.view.devicePixelRatio = 3;
      addTearDown(tester.view.reset);
      await tester.pumpWidget(
        MaterialApp(
          home: Scaffold(body: SingleChildScrollView(child: child)),
        ),
      );
    }

    for (final width in [320.0, 412.0]) {
      testWidgets('structured notes render without overflow at ${width}dp', (
        tester,
      ) async {
        await pumpAt(
          tester,
          width,
          Padding(
            padding: const EdgeInsets.all(16),
            child: Column(
              children: [
                const NoteText(_osi),
                // A long formula meaning and a wide table must wrap, not clip.
                NoteFormulaCard(
                  NoteFormula(
                    'Speed',
                    'v = d ÷ t',
                    '**Where:**\n- v = speed (m/s)\n- d = distance (m)\n- t = time (s)',
                  ),
                ),
                const NoteTableView(
                  NoteTable(
                    'Compare',
                    ['Concept', 'Explanation'],
                    [
                      [
                        'Distance',
                        'The total length of the path travelled by a body, a scalar quantity measured in metres.',
                      ],
                    ],
                  ),
                ),
              ],
            ),
          ),
        );
        expect(tester.takeException(), isNull);
        expect(find.text('Definition:', findRichText: true), findsNothing);
        expect(
          find.textContaining('Provides network services', findRichText: true),
          findsOneWidget,
        );
        expect(find.text('•'), findsWidgets);
        expect(find.text('◦'), findsOneWidget, reason: 'nested bullet');
        expect(find.text('1.'), findsWidgets);
        expect(find.text('Segment', findRichText: true), findsOneWidget);
        expect(find.text('GET /index.html HTTP/1.1'), findsOneWidget);
        expect(find.text('v = d ÷ t'), findsOneWidget);
      });
    }
  });
}
