import 'package:flutter/material.dart';

import '../../../../core/theme/app_typography.dart';

import '../../../../core/theme/app_colors.dart';
import '../../../../core/theme/app_spacing.dart';

/// Structured study-notes text: the small Markdown subset the notes prompt
/// allows inside text fields, parsed into blocks and drawn natively.
///
///   # / ## / ### / #### / #####   headings (a bold-only line → ####)          **bold**  *italic*  `code`
///   - item  (nested by 2 spaces)  bullets   1. item   numbered steps
///   > note                 important note   | a | b |  table
///   ``` … ```              code block       blank line = new paragraph
///
/// Plain text (older notes) is valid input: it becomes paragraphs. Points
/// the AI ran together on one line ("1. … 2. … 3. …", " • … • …") are put
/// on separate lines first, so independent points never share a line.

// ── Model ───────────────────────────────────────────────────────────────────

sealed class MdBlock {
  const MdBlock();
}

class MdHeading extends MdBlock {
  const MdHeading(this.level, this.text);
  final int level;
  final String text;
}

class MdParagraph extends MdBlock {
  const MdParagraph(this.text);
  final String text;
}

class MdListItem {
  const MdListItem(this.text, {this.depth = 0, this.number});
  final String text;
  final int depth;

  /// Set for numbered items.
  final int? number;
}

class MdList extends MdBlock {
  const MdList(this.items);
  final List<MdListItem> items;
}

class MdQuote extends MdBlock {
  const MdQuote(this.text);
  final String text;
}

class MdCode extends MdBlock {
  const MdCode(this.code);
  final String code;
}

class MdTable extends MdBlock {
  const MdTable(this.headers, this.rows);
  final List<String> headers;
  final List<List<String>> rows;
}

// ── Parsing ─────────────────────────────────────────────────────────────────

/// A line that is only bold text ("**दीर्घ स्वर संधि**": short, not a
/// "**Label:**"), followed by more text, is a sub-heading written as bold:
/// returns "#### …" (same rule as the server's tidyText), else null.
String? boldHeadingLine(String line, String? next) {
  final m = RegExp(r'^\s*\*\*([^*]{2,80})\*\*\s*$').firstMatch(line);
  if (m == null || RegExp(r'[:：]\s*$').hasMatch(m.group(1)!)) return null;
  if (next == null || next.trim().isEmpty) return null;
  return '#### ${m.group(1)!.trim()}';
}

/// Heading hierarchy for notes: always dark (onSurface) and bold, getting
/// smaller with depth (1 = largest … 5 = smallest, still bold).
TextStyle? noteHeadingStyle(ThemeData theme, int level) {
  final t = theme.textTheme;
  final base = switch (level) {
    1 => t.headlineSmall,
    2 => t.titleLarge,
    3 || 4 => t.titleMedium,
    _ => t.titleSmall,
  };
  return base?.copyWith(
    color: theme.colorScheme.onSurface,
    // 3 and 4 share a size; 4 is a step lighter (still bold).
    fontWeight: level <= 3 ? AppFontWeights.extraBold : AppFontWeights.bold,
    height: 1.35,
  );
}

final _inlineNumber = RegExp(r'(?:^|(?<=[\s.:;]))(\d{1,2})[.)]\s+(?=\S)');

/// Splits run-together points onto their own lines (pure; no other change).
String tidyNoteText(String raw) {
  final lines = <String>[];
  final src = raw.replaceAll('\r\n', '\n').split('\n');
  for (final (i, line) in src.indexed) {
    var l =
        boldHeadingLine(line, i + 1 < src.length ? src[i + 1] : null) ?? line;
    // " • a • b" → bullets.
    if (RegExp(r'\s•\s').allMatches(l).length >= 2 ||
        l.trimLeft().startsWith('• ')) {
      final parts = l
          .split('•')
          .map((p) => p.trim())
          .where((p) => p.isNotEmpty)
          .toList();
      if (parts.length >= 2) {
        final lead = l.trimLeft().startsWith('•')
            ? <String>[]
            : [parts.removeAt(0)];
        lines
          ..addAll(lead)
          ..addAll(parts.map((p) => '- $p'));
        continue;
      }
    }
    // "1. a 2. b 3. c" on one line → one numbered line each (only when the
    // numbers run 1, 2, 3… so decimals and years are left alone).
    final ms = _inlineNumber.allMatches(l).toList();
    if (ms.length >= 2 && !l.trimLeft().startsWith('|')) {
      var expect = int.parse(ms.first.group(1)!);
      final seq = <RegExpMatch>[];
      for (final m in ms) {
        if (int.parse(m.group(1)!) == expect) {
          seq.add(m);
          expect++;
        }
      }
      if (seq.length >= 2 && int.parse(seq.first.group(1)!) <= 1) {
        final head = l.substring(0, seq.first.start).trim();
        if (head.isNotEmpty) lines.add(head);
        for (var i = 0; i < seq.length; i++) {
          final end = i + 1 < seq.length ? seq[i + 1].start : l.length;
          lines.add(l.substring(seq[i].start, end).trim());
        }
        continue;
      }
    }
    lines.add(l);
  }
  return lines.join('\n');
}

List<String> _cells(String line) {
  var t = line.trim();
  if (t.startsWith('|')) t = t.substring(1);
  if (t.endsWith('|')) t = t.substring(0, t.length - 1);
  return t.split('|').map((c) => c.trim()).toList();
}

bool _isTableSep(String line) =>
    RegExp(r'^\s*\|?\s*:?-{2,}:?\s*(\|\s*:?-{2,}:?\s*)*\|?\s*$').hasMatch(line);

/// Parsed blocks of recently shown texts. While notes stream in, every new
/// block rebuilds the page; without this, every section already on screen
/// would be parsed again each time. Texts are immutable values, so the same
/// text always gives the same blocks. Small LRU (oldest dropped first).
final _parsedCache = <String, List<MdBlock>>{};
const _kParsedCacheSize = 400;

/// [parseNoteMarkdown] with a cache for rendering (results are read-only).
List<MdBlock> parseNoteMarkdownCached(String source) {
  final hit = _parsedCache.remove(source);
  if (hit != null) return _parsedCache[source] = hit; // most recent last
  final blocks = List<MdBlock>.unmodifiable(parseNoteMarkdown(source));
  _parsedCache[source] = blocks;
  if (_parsedCache.length > _kParsedCacheSize) {
    _parsedCache.remove(_parsedCache.keys.first);
  }
  return blocks;
}

List<MdBlock> parseNoteMarkdown(String source) {
  final lines = tidyNoteText(source).split('\n');
  final out = <MdBlock>[];
  final para = <String>[];
  final items = <MdListItem>[];
  final quote = <String>[];

  void flush() {
    if (para.isNotEmpty) {
      out.add(MdParagraph(para.join('\n')));
      para.clear();
    }
    if (items.isNotEmpty) {
      out.add(MdList([...items]));
      items.clear();
    }
    if (quote.isNotEmpty) {
      out.add(MdQuote(quote.join('\n')));
      quote.clear();
    }
  }

  for (var i = 0; i < lines.length; i++) {
    final raw = lines[i];
    final line = raw.trimRight();
    final t = line.trim();
    if (t.isEmpty) {
      flush();
      continue;
    }
    // Code block.
    if (t.startsWith('```')) {
      flush();
      final code = <String>[];
      for (i++; i < lines.length && !lines[i].trim().startsWith('```'); i++) {
        code.add(lines[i]);
      }
      out.add(MdCode(code.join('\n')));
      continue;
    }
    // Table: header row + separator row.
    if (t.startsWith('|') &&
        i + 1 < lines.length &&
        _isTableSep(lines[i + 1])) {
      flush();
      final headers = _cells(t);
      final rows = <List<String>>[];
      for (i += 2; i < lines.length && lines[i].trim().startsWith('|'); i++) {
        final r = _cells(lines[i]);
        rows.add([
          for (var c = 0; c < headers.length; c++) c < r.length ? r[c] : '',
        ]);
      }
      i--;
      out.add(MdTable(headers, rows));
      continue;
    }
    final h = RegExp(r'^(#{1,5})\s+(.+)$').firstMatch(t);
    if (h != null) {
      flush();
      out.add(MdHeading(h.group(1)!.length, h.group(2)!.trim()));
      continue;
    }
    if (t.startsWith('>')) {
      if (para.isNotEmpty || items.isNotEmpty) flush();
      quote.add(t.replaceFirst(RegExp(r'^>\s?'), ''));
      continue;
    }
    final indent = line.length - line.trimLeft().length;
    final bullet = RegExp(r'^[-*•]\s+(.+)$').firstMatch(t);
    final numbered = RegExp(r'^(\d{1,3})[.)]\s+(.+)$').firstMatch(t);
    if (bullet != null || numbered != null) {
      if (para.isNotEmpty || quote.isNotEmpty) flush();
      items.add(
        MdListItem(
          (bullet?.group(1) ?? numbered!.group(2))!.trim(),
          depth: (indent ~/ 2).clamp(0, 3),
          number: numbered == null ? null : int.parse(numbered.group(1)!),
        ),
      );
      continue;
    }
    if (items.isNotEmpty && indent >= 2) {
      // Continuation of the previous list item.
      final last = items.removeLast();
      items.add(
        MdListItem('${last.text} $t', depth: last.depth, number: last.number),
      );
      continue;
    }
    if (items.isNotEmpty || quote.isNotEmpty) flush();
    para.add(t);
  }
  flush();
  return out;
}

/// `**bold**`, `*italic*` and `` `code` `` → spans (unclosed markers stay text).
List<InlineSpan> noteInlineSpans(String text, TextStyle? base) {
  final spans = <InlineSpan>[];
  final re = RegExp(
    r'\*\*(.+?)\*\*|(?<![\w*])\*(?!\s)(.+?)(?<!\s)\*(?![\w*])|`([^`]+)`',
  );
  var at = 0;
  for (final m in re.allMatches(text)) {
    if (m.start > at) spans.add(TextSpan(text: text.substring(at, m.start)));
    if (m.group(1) != null) {
      spans.add(
        TextSpan(
          text: m.group(1),
          style: const TextStyle(fontWeight: FontWeight.w700),
        ),
      );
    } else if (m.group(2) != null) {
      spans.add(
        TextSpan(
          text: m.group(2),
          style: const TextStyle(fontStyle: FontStyle.italic),
        ),
      );
    } else {
      spans.add(
        TextSpan(
          text: m.group(3),
          style: TextStyle(
            fontFamily: 'monospace',
            backgroundColor: AppColors.surface.withValues(alpha: 0.6),
          ),
        ),
      );
    }
    at = m.end;
  }
  if (at < text.length) spans.add(TextSpan(text: text.substring(at)));
  return spans;
}

/// One line of rich inline text (list items, steps, cells).
class NoteInlineText extends StatelessWidget {
  const NoteInlineText(this.text, {super.key, this.style});
  final String text;
  final TextStyle? style;

  @override
  Widget build(BuildContext context) {
    final s =
        style ?? Theme.of(context).textTheme.bodyLarge?.copyWith(height: 1.6);
    return Text.rich(TextSpan(style: s, children: noteInlineSpans(text, s)));
  }
}

// ── Rendering ───────────────────────────────────────────────────────────────

/// Renders structured notes text as headings, paragraphs, lists, notes,
/// tables and code. [tableBuilder] / [codeBuilder] reuse the note blocks.
class NoteMarkdown extends StatelessWidget {
  const NoteMarkdown(
    this.text, {
    super.key,
    required this.tableBuilder,
    required this.codeBuilder,
  });

  final String text;
  final Widget Function(List<String> headers, List<List<String>> rows)
  tableBuilder;
  final Widget Function(String code) codeBuilder;

  @override
  Widget build(BuildContext context) {
    final theme = Theme.of(context);
    final body = theme.textTheme.bodyLarge?.copyWith(height: 1.6);
    final blocks = parseNoteMarkdownCached(text);
    final children = <Widget>[];
    for (final (i, b) in blocks.indexed) {
      final gap = i == 0 ? 0.0 : AppSpacing.sm;
      children.add(
        Padding(
          padding: EdgeInsets.only(top: gap),
          child: switch (b) {
            MdHeading(:final level, :final text) => Semantics(
              header: true,
              child: Padding(
                padding: EdgeInsets.only(top: level <= 2 ? AppSpacing.xs : 0),
                child: NoteInlineText(
                  text,
                  style: noteHeadingStyle(theme, level),
                ),
              ),
            ),
            MdParagraph(:final text) => SelectableText.rich(
              TextSpan(style: body, children: noteInlineSpans(text, body)),
            ),
            MdList(:final items) => Column(
              crossAxisAlignment: CrossAxisAlignment.start,
              children: [
                for (final it in items)
                  Padding(
                    padding: EdgeInsetsDirectional.only(
                      start: it.depth * 18.0,
                      bottom: 4,
                    ),
                    child: Row(
                      crossAxisAlignment: CrossAxisAlignment.start,
                      children: [
                        SizedBox(
                          width: it.number == null ? 18 : 26,
                          child: Text(
                            it.number == null
                                ? (it.depth == 0 ? '•' : '◦')
                                : '${it.number}.',
                            style: body?.copyWith(
                              color: theme.colorScheme.primary,
                              fontWeight: FontWeight.w600,
                            ),
                          ),
                        ),
                        Expanded(child: NoteInlineText(it.text, style: body)),
                      ],
                    ),
                  ),
              ],
            ),
            MdQuote(:final text) => Container(
              width: double.infinity,
              padding: const EdgeInsets.all(AppSpacing.sm),
              decoration: BoxDecoration(
                color: AppColors.secondary.withValues(alpha: 0.10),
                border: const BorderDirectional(
                  start: BorderSide(color: AppColors.secondary, width: 3),
                ),
              ),
              child: NoteInlineText(text, style: body),
            ),
            MdCode(:final code) => codeBuilder(code),
            MdTable(:final headers, :final rows) => tableBuilder(headers, rows),
          },
        ),
      );
    }
    return Column(
      crossAxisAlignment: CrossAxisAlignment.stretch,
      children: children,
    );
  }
}
