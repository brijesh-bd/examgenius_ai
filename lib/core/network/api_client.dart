import 'dart:async';
import 'dart:convert';

import 'package:dio/dio.dart';
import 'package:flutter_riverpod/flutter_riverpod.dart';

import 'api_config.dart';
import 'sse_parser.dart';
import 'token_store.dart';

export 'sse_parser.dart' show SseEvent;

/// Failure from the backend, with the server's message when it sent one.
class ApiException implements Exception {
  const ApiException(
    this.message, {
    this.statusCode,
    this.isNetwork = false,
    this.code,
    this.details = const {},
  });

  final String message;
  final int? statusCode;

  /// No response at all (server down, wrong IP, no internet, timeout).
  final bool isNetwork;

  /// Machine-readable reason from the server, e.g. `DAILY_SETS`, `SET_SIZE`.
  final String? code;
  final Map<String, dynamic> details;

  bool get isUnauthorized => statusCode == 401;

  @override
  String toString() => message;
}

/// Codes the app itself gives a stream failure (no server code available).
const kStreamTimeoutCode = 'STREAM_TIMEOUT';
const kBadStreamEventCode = 'BAD_STREAM_EVENT';

/// The stream had started and then the connection broke (network, idle).
const kStreamDroppedCode = 'STREAM_DROPPED';

/// Thin wrapper over Dio: base URL, bearer token, JSON, error mapping.
class ApiClient {
  ApiClient(this._dio, this._tokens);

  final Dio _dio;
  final TokenStore _tokens;

  /// Called when an authenticated request gets 401 (expired/invalid token).
  void Function()? onUnauthorized;

  factory ApiClient.create(TokenStore tokens, {String? baseUrl}) => ApiClient(
    Dio(
      BaseOptions(
        baseUrl: baseUrl ?? kApiBaseUrl,
        connectTimeout: kApiTimeout,
        receiveTimeout: kApiTimeout,
        sendTimeout: kApiTimeout,
        contentType: Headers.jsonContentType,
        responseType: ResponseType.json,
      ),
    ),
    tokens,
  );

  Future<Map<String, dynamic>> get(String path) => _send('GET', path);

  Future<Map<String, dynamic>> post(
    String path, [
    Object? body,
    Duration? timeout,
  ]) => _send('POST', path, body: body, timeout: timeout);

  Future<Map<String, dynamic>> patch(String path, [Object? body]) =>
      _send('PATCH', path, body: body);

  Future<Map<String, dynamic>> put(String path, [Object? body]) =>
      _send('PUT', path, body: body);

  Future<void> delete(String path) => _send('DELETE', path);

  /// POSTs and reads a Server-Sent Events response: one [SseEvent] per
  /// event block, as it arrives (see [decodeSse]).
  /// - A non-stream reply (e.g. a 400 JSON error before streaming starts)
  ///   becomes an [ApiException] with the server's code.
  /// - A dropped connection or silence longer than [idleTimeout] (the server
  ///   pings every 15 s) → a network [ApiException] (resumable).
  /// - An unreadable event → [kBadStreamEventCode] (NOT a network error).
  /// - Longer than [maxDuration] in total → [kStreamTimeoutCode], even while
  ///   pings keep arriving, so a spinner can never run forever.
  /// - When the listener cancels (screen closed), the HTTP request is
  ///   cancelled at once instead of staying open until the next event.
  Stream<SseEvent> postSse(
    String path,
    Object? body, {
    Duration idleTimeout = const Duration(seconds: 60),
    Duration? maxDuration,
  }) async* {
    final token = _tokens.token;
    final cancel = CancelToken();
    var timedOut = false;
    final deadline = maxDuration == null
        ? null
        : Timer(maxDuration, () {
            timedOut = true;
            cancel.cancel('overall time limit');
          });
    const tooLong = ApiException(
      'The server took too long to finish',
      code: kStreamTimeoutCode,
    );
    var completed = false;
    try {
      final Response<ResponseBody> res;
      try {
        res = await _dio.post<ResponseBody>(
          path,
          data: body,
          cancelToken: cancel,
          options: Options(
            responseType: ResponseType.stream,
            receiveTimeout: idleTimeout,
            headers: {
              'accept': 'text/event-stream',
              if (token != null) 'Authorization': 'Bearer $token',
            },
          ),
        );
      } on DioException catch (e) {
        if (timedOut) throw tooLong;
        throw await _streamError(e, token);
      }
      try {
        await for (final e in decodeSse(res.data!.stream.cast<List<int>>())) {
          yield e;
        }
        completed = true;
      } on SseFormatException catch (e) {
        throw ApiException(
          e.toString(),
          statusCode: 502,
          code: kBadStreamEventCode,
        );
      } on ApiException {
        rethrow;
      } on Object {
        // Broken after the stream started (network loss, idle timeout).
        if (timedOut) throw tooLong;
        throw const ApiException(
          'Connection to the server was lost',
          isNetwork: true,
          code: kStreamDroppedCode,
        );
      }
    } finally {
      deadline?.cancel();
      // Listener gone early (screen closed) or failed: close the connection.
      if (!completed && !cancel.isCancelled) cancel.cancel('closed');
    }
  }

  /// A streamed request's error: the JSON body when the server sent one.
  Future<ApiException> _streamError(DioException e, String? token) async {
    final status = e.response?.statusCode;
    if (status == 401 && token != null) onUnauthorized?.call();
    Map<String, dynamic>? json;
    final raw = e.response?.data;
    if (raw is ResponseBody) {
      try {
        final text = await utf8.decodeStream(raw.stream.cast<List<int>>());
        final decoded = jsonDecode(text);
        if (decoded is Map<String, dynamic>) json = decoded;
      } on Object {
        json = null;
      }
    }
    return ApiException(
      json?['error'] as String? ??
          (e.response == null
              ? 'Cannot reach the ExamGenius server'
              : 'Request failed'),
      statusCode: status,
      isNetwork: e.response == null,
      code: json?['code'] as String?,
    );
  }

  Future<Map<String, dynamic>> _send(
    String method,
    String path, {
    Object? body,
    Duration? timeout,
  }) async {
    final token = _tokens.token;
    try {
      final res = await _dio.request<dynamic>(
        path,
        data: body,
        options: Options(
          method: method,
          receiveTimeout: timeout,
          headers: {if (token != null) 'Authorization': 'Bearer $token'},
        ),
      );
      final data = res.data;
      return data is Map<String, dynamic> ? data : <String, dynamic>{};
    } on DioException catch (e) {
      final status = e.response?.statusCode;
      if (status == 401 && token != null) onUnauthorized?.call();
      final data = e.response?.data;
      final serverMsg = data is Map && data['error'] is String
          ? data['error'] as String
          : null;
      final noResponse = e.response == null;
      throw ApiException(
        serverMsg ??
            (noResponse
                ? 'Cannot reach the ExamGenius server'
                : 'Request failed'),
        statusCode: status,
        isNetwork: noResponse,
        code: data is Map && data['code'] is String
            ? data['code'] as String
            : null,
        details: data is Map && data['details'] is Map
            ? Map<String, dynamic>.from(data['details'] as Map)
            : const {},
      );
    }
  }
}

final apiClientProvider = Provider<ApiClient>(
  (ref) => ApiClient.create(ref.watch(tokenStoreProvider)),
);
