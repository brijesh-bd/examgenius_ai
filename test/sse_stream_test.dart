// Stream reading for AI Study Notes: the SSE decoder (split bytes, CRLF,
// multi-line data, pings, a missing final blank line, bad JSON) and
// ApiClient.postSse (bad event ≠ lost connection, overall time cap,
// cancelling the HTTP request when the listener goes away).
import 'dart:async';
import 'dart:convert';
import 'dart:typed_data';

import 'package:dio/dio.dart';
import 'package:examgenius_ai/core/network/api_client.dart';
import 'package:examgenius_ai/core/network/sse_parser.dart';
import 'package:examgenius_ai/core/network/token_store.dart';
import 'package:flutter_secure_storage/flutter_secure_storage.dart';
import 'package:flutter_test/flutter_test.dart';

/// Bytes of [text], cut into pieces of [size] bytes (splits UTF-8 characters too).
Stream<List<int>> chunked(String text, int size) {
  final bytes = utf8.encode(text);
  return Stream.fromIterable([
    for (var i = 0; i < bytes.length; i += size)
      bytes.sublist(i, i + size > bytes.length ? bytes.length : i + size),
  ]);
}

Future<List<SseEvent>> decodeAll(String text, int size) =>
    decodeSse(chunked(text, size)).toList();

void main() {
  group('decodeSse', () {
    const body =
        'event: status\ndata: {"stage":"generating"}\n\n'
        ': ping\n\n'
        'event: block\ndata: {"key":"explanation","index":0,"item":{"heading":"कार्य (Work)","body":"W = F × s"}}\n\n'
        'event: done\ndata: {"source":"ai"}\n\n';

    test('every split point gives the same events (UTF-8 and lines split across packets)', () async {
      final whole = await decodeAll(body, 1 << 20);
      expect(whole.map((e) => e.name), ['status', 'block', 'done']);
      expect((whole[1].data['item'] as Map)['heading'], 'कार्य (Work)');
      for (final size in [1, 2, 3, 5, 7, 13, 64]) {
        final parts = await decodeAll(body, size);
        expect(
          parts.map((e) => jsonEncode([e.name, e.data])),
          whole.map((e) => jsonEncode([e.name, e.data])),
          reason: 'chunk size $size',
        );
      }
    });

    test('CRLF and CR line endings', () async {
      final crlf = await decodeAll(body.replaceAll('\n', '\r\n'), 4);
      final cr = await decodeAll(body.replaceAll('\n', '\r'), 4);
      expect(crlf.map((e) => e.name), ['status', 'block', 'done']);
      expect(cr.map((e) => e.name), ['status', 'block', 'done']);
    });

    test(
      'several data lines are joined with a newline; one leading space removed',
      () async {
        final events = await decodeAll(
          'event: block\ndata: {"a":\ndata:  "x  y"}\n\n',
          3,
        );
        expect(events.single.data, {'a': 'x  y'});
      },
    );

    test(
      'no event line → "message"; pings, id and retry are ignored',
      () async {
        final events = await decodeAll(
          ': ping\nid: 7\nretry: 1000\ndata: {"ok":true}\n\n',
          2,
        );
        expect(events.single.name, 'message');
        expect(events.single.data, {'ok': true});
      },
    );

    test('last block without its blank line: kept when complete, dropped when cut off', () async {
      final whole = await decodeAll('event: done\ndata: {"source":"ai"}', 4);
      expect(whole.single.name, 'done');
      final cut = await decodeAll('event: done\ndata: {"source":"a', 4);
      expect(cut, isEmpty);
    });

    test(
      'unreadable data → SseFormatException (not a network error)',
      () async {
        expect(
          decodeAll('event: block\ndata: {broken\n\n', 3),
          throwsA(isA<SseFormatException>()),
        );
        expect(
          decodeAll('event: block\ndata: [1,2]\n\n', 3),
          throwsA(isA<SseFormatException>()),
        );
      },
    );
  });

  group('ApiClient.postSse', () {
    late _FakeAdapter adapter;
    late ApiClient api;

    setUp(() {
      adapter = _FakeAdapter();
      final dio = Dio(BaseOptions(baseUrl: 'http://test'))
        ..httpClientAdapter = adapter;
      api = ApiClient(dio, TokenStore(const FlutterSecureStorage()));
    });

    test(
      'a bad event is a server problem (code), never "connection lost"',
      () async {
        adapter.reply(['event: block\ndata: {broken\n\n']);
        final err = await api
            .postSse('/s', {})
            .toList()
            .then<Object?>((_) => null, onError: (Object e) => e);
        expect(err, isA<ApiException>());
        final e = err! as ApiException;
        expect(e.isNetwork, isFalse);
        expect(e.code, kBadStreamEventCode);
      },
    );

    test(
      'overall time cap: pings alone cannot keep it running forever',
      () async {
        adapter.reply(
          [': ping\n\n'],
          keepOpen: true,
          pingEvery: const Duration(milliseconds: 20),
        );
        final err = await api
            .postSse('/s', {}, maxDuration: const Duration(milliseconds: 150))
            .toList()
            .then<Object?>((_) => null, onError: (Object e) => e)
            .timeout(const Duration(seconds: 5));
        expect((err! as ApiException).code, kStreamTimeoutCode);
        expect((err as ApiException).isNetwork, isFalse);
        expect(adapter.cancelled, isTrue, reason: 'HTTP request cancelled');
      },
    );

    test('listener cancels (screen closed) → the HTTP request is cancelled at once', () async {
      adapter.reply([
        'event: status\ndata: {"stage":"generating"}\n\n',
      ], keepOpen: true);
      final first = Completer<void>();
      final sub = api.postSse('/s', {}).listen((_) {
        if (!first.isCompleted) first.complete();
      });
      await first.future.timeout(const Duration(seconds: 5));
      expect(adapter.cancelled, isFalse);
      await sub.cancel();
      await pumpEventQueue();
      expect(adapter.cancelled, isTrue);
    });

    test('a finished stream does not cancel anything', () async {
      adapter.reply(['event: done\ndata: {"source":"ai"}\n\n']);
      final events = await api.postSse('/s', {}).toList();
      expect(events.single.name, 'done');
      expect(adapter.cancelled, isFalse);
    });
  });
}

/// Dio adapter that streams canned SSE text and records cancellation.
class _FakeAdapter implements HttpClientAdapter {
  List<String> _chunks = const [];
  bool _keepOpen = false;
  Duration? _pingEvery;
  bool cancelled = false;

  void reply(
    List<String> chunks, {
    bool keepOpen = false,
    Duration? pingEvery,
  }) {
    _chunks = chunks;
    _keepOpen = keepOpen;
    _pingEvery = pingEvery;
    cancelled = false;
  }

  @override
  Future<ResponseBody> fetch(
    RequestOptions options,
    Stream<Uint8List>? requestStream,
    Future<void>? cancelFuture,
  ) async {
    final out = StreamController<Uint8List>();
    Timer? ping;
    unawaited(
      cancelFuture?.then((_) {
        cancelled = true;
        ping?.cancel();
        if (!out.isClosed) {
          out.addError(
            DioException.requestCancelled(
              requestOptions: options,
              reason: 'cancelled',
            ),
          );
          out.close();
        }
      }),
    );
    for (final c in _chunks) {
      out.add(Uint8List.fromList(utf8.encode(c)));
    }
    if (_pingEvery != null) {
      ping = Timer.periodic(_pingEvery!, (_) {
        if (!out.isClosed) {
          out.add(Uint8List.fromList(utf8.encode(': ping\n\n')));
        }
      });
    }
    if (!_keepOpen) unawaited(out.close());
    return ResponseBody(
      out.stream,
      200,
      headers: {
        Headers.contentTypeHeader: ['text/event-stream'],
      },
    );
  }

  @override
  void close({bool force = false}) {}
}
