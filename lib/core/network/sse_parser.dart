import 'dart:convert';

/// One Server-Sent Event: its name and JSON data.
class SseEvent {
  const SseEvent(this.name, this.data);

  final String name;
  final Map<String, dynamic> data;
}

/// The server sent an event whose data is not a JSON object. This is a
/// server/content problem, never a lost connection (it must not trigger the
/// automatic resume).
class SseFormatException implements Exception {
  const SseFormatException(this.event);

  final String event;

  @override
  String toString() => 'Unreadable "$event" event from the server';
}

/// Decodes a Server-Sent Events byte stream into [SseEvent]s, following the
/// SSE rules:
/// - bytes may be split anywhere (inside a UTF-8 character, a line, a field);
/// - lines end with LF, CR or CRLF;
/// - several `data:` lines are joined with a newline; one space after the
///   colon is removed (not all leading whitespace);
/// - a block without `event:` is a `message` event; lines starting with `:`
///   are comments (keep-alive pings); `id:` / `retry:` are ignored;
/// - a block is sent on the blank line that ends it. At the end of the stream
///   a last block without its blank line is sent only when its data is
///   complete JSON (a cut-off block is never shown as real content).
Stream<SseEvent> decodeSse(Stream<List<int>> bytes) async* {
  final lines = bytes.transform(utf8.decoder).transform(const LineSplitter());
  String? event;
  final data = <String>[];

  SseEvent decode(String name, String text) {
    if (text.trim().isEmpty) return SseEvent(name, const {});
    final Object? json;
    try {
      json = jsonDecode(text);
    } on FormatException {
      throw SseFormatException(name);
    }
    if (json is! Map<String, dynamic>) throw SseFormatException(name);
    return SseEvent(name, json);
  }

  await for (final line in lines) {
    if (line.isEmpty) {
      if (data.isNotEmpty) yield decode(event ?? 'message', data.join('\n'));
      event = null;
      data.clear();
      continue;
    }
    if (line.startsWith(':')) continue; // comment / ping
    final colon = line.indexOf(':');
    final field = colon < 0 ? line : line.substring(0, colon);
    var value = colon < 0 ? '' : line.substring(colon + 1);
    if (value.startsWith(' ')) value = value.substring(1);
    switch (field) {
      case 'event':
        event = value;
      case 'data':
        data.add(value);
    }
  }
  // Stream ended without the final blank line: keep the block only if whole.
  if (data.isNotEmpty) {
    final text = data.join('\n');
    try {
      final json = jsonDecode(text);
      if (json is Map<String, dynamic>) {
        yield SseEvent(event ?? 'message', json);
      }
    } on FormatException {
      // Cut off mid-event: dropped (the caller reports the lost connection).
    }
  }
}
