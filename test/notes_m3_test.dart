import 'package:examgenius_ai/features/study_notes/domain/study_note.dart';
import 'package:examgenius_ai/features/study_notes/presentation/widgets/note_markdown.dart'
    as md;
import 'package:flutter/material.dart';
import 'package:flutter_test/flutter_test.dart';

void main() {
  group('heading hierarchy (संधि example)', () {
    const text =
        '### 1. स्वर संधि\n'
        '#### स्वर संधि के प्रकार\n'
        '##### दीर्घ स्वर संधि\n'
        'जब दो सवर्ण स्वर मिलते हैं।\n'
        '\n'
        '**गुण स्वर संधि**\n'
        'अ/आ + इ/ई = ए\n'
        '\n'
        '**Definition:**\n'
        'text';

    test(
      'five levels parse; a bold-only line becomes a heading; labels stay text',
      () {
        final heads = md
            .parseNoteMarkdown(text)
            .whereType<md.MdHeading>()
            .toList();
        expect(heads.map((h) => (h.level, h.text)).toList(), [
          (3, '1. स्वर संधि'),
          (4, 'स्वर संधि के प्रकार'),
          (5, 'दीर्घ स्वर संधि'),
          (4, 'गुण स्वर संधि'),
        ]);
      },
    );

    test(
      'bold-only rule: needs following text; inline bold and labels untouched',
      () {
        expect(
          md.boldHeadingLine('**दीर्घ स्वर संधि**', 'text'),
          '#### दीर्घ स्वर संधि',
        );
        expect(md.boldHeadingLine('**Definition:**', 'text'), isNull);
        expect(md.boldHeadingLine('**last line**', null), isNull);
        expect(md.boldHeadingLine('a **bold** word', 'x'), isNull);
      },
    );

    test('headings are dark and bold at every level, smaller with depth', () {
      // Sizes resolved (a bare ThemeData has geometry-less text styles).
      final theme = ThemeData(
        textTheme: Typography.englishLike2021.merge(
          Typography.blackMountainView,
        ),
      );
      final styles = [
        for (var l = 1; l <= 5; l++) md.noteHeadingStyle(theme, l)!,
      ];
      for (final s in styles) {
        expect(s.color, theme.colorScheme.onSurface);
        expect(
          s.fontWeight!.value,
          greaterThanOrEqualTo(FontWeight.w700.value),
        );
      }
      for (var i = 2; i < styles.length; i++) {
        expect(styles[i].fontSize!, lessThanOrEqualTo(styles[i - 1].fontSize!));
      }
    });
  });

  group('personalised notes request', () {
    test(
      'standard sends no variant; a style is sent; never mixed with sections',
      () {
        const std = NotesRequest.complete(
          examId: 'e',
          topicId: 't',
          language: 'hi',
        );
        expect(std.toJson().containsKey('variant'), isFalse);
        const short = NotesRequest.complete(
          examId: 'e',
          topicId: 't',
          language: 'hi',
          variant: 'short',
        );
        expect(short.toJson()['variant'], 'short');
        expect(short.toJson()['coverage'], 'complete');
        expect(kNoteVariants.first, 'standard');
      },
    );
  });
}
