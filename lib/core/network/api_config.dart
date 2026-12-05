import 'dart:io' show Platform;

import 'package:flutter/foundation.dart';
import 'package:flutter_riverpod/flutter_riverpod.dart';

/// Backend base URL. Default `127.0.0.1:3000` everywhere.
///
/// Android (USB phone or emulator): forward the device's port to the PC once
/// per connection —  `adb reverse tcp:3000 tcp:3000`  — then the app reaches
/// the server on the PC through the cable (no Wi-Fi / firewall setup).
///
/// Or point at the PC over Wi-Fi instead:
///   flutter run --dart-define=API_BASE_URL=http://192.168.1.10:3000/api/v1
const String _definedBaseUrl = String.fromEnvironment('API_BASE_URL');

String get kApiBaseUrl => _definedBaseUrl.isNotEmpty
    ? _definedBaseUrl
    : 'http://127.0.0.1:3000/api/v1';

/// AI generation can take a while when Gemini is busy (the backend tries
/// several models), so generation gets a long timeout.
const Duration kApiTimeout = Duration(seconds: 30);
const Duration kGenerateTimeout = Duration(minutes: 3);

/// Complete AI Study Notes can take several minutes when a model is busy.
/// A retry after a timeout joins the server's running generation (same
/// request key), so nothing is generated or saved twice.
const Duration kNotesTimeout = Duration(minutes: 6);

/// Overall cap of one streamed notes generation in the app. The server stops
/// the AI at its own deadline (AI_STREAM_DEADLINE_MS, 8 min by default) and
/// then still saves, so the app waits a little longer than that; pings alone
/// never keep the spinner running past this.
const Duration kNotesStreamMaxDuration = Duration(minutes: 10);

/// true → in-app mock repositories (no server). Used automatically by
/// `flutter test`, or on demand with `--dart-define=USE_MOCK_BACKEND=true`.
final useMockBackendProvider = Provider<bool>((ref) {
  const forced = bool.fromEnvironment('USE_MOCK_BACKEND');
  final underTest = !kIsWeb && Platform.environment.containsKey('FLUTTER_TEST');
  return forced || underTest;
});
