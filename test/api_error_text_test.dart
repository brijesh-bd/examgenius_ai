// Error messages for AI generation: one specific text per failure (English
// and Hindi), saved / not saved told accurately, retry advice, backup model.
import 'package:examgenius_ai/core/network/api_client.dart';
import 'package:examgenius_ai/core/network/api_error_text.dart';
import 'package:examgenius_ai/l10n/app_localizations.dart';
import 'package:flutter/widgets.dart';
import 'package:flutter_test/flutter_test.dart';

ApiException _err(String code, {Map<String, dynamic> details = const {}}) =>
    ApiException('x', statusCode: 502, code: code, details: details);

const _serverCodes = [
  'AI_QUOTA_EXHAUSTED',
  'AI_OVERLOADED',
  'AI_TIMEOUT',
  'AI_TRUNCATED',
  'AI_INCOMPLETE',
  'AI_NETWORK',
  'AI_NOT_CONFIGURED',
  'AI_AUTH_FAILED',
  'AI_BAD_REQUEST',
  'AI_MODEL_NOT_FOUND',
  'AI_PROVIDER_ERROR',
  'AI_GATEWAY_ERROR',
  'AI_INTERRUPTED',
  'AI_DECLINED',
  'AI_INVALID_RESPONSE',
  'AI_EMPTY',
  'AI_BUSY',
  'NOTES_SAVE_FAILED',
  kStreamTimeoutCode,
  kBadStreamEventCode,
];

void main() {
  for (final lang in ['en', 'hi']) {
    final l10n = lookupAppLocalizations(Locale(lang));

    test('$lang: every failure code has its own specific message', () {
      final texts = {
        for (final c in _serverCodes) c: apiErrorText(l10n, _err(c)),
      };
      for (final MapEntry(:key, :value) in texts.entries) {
        expect(value, isNot(l10n.errorGeneric), reason: key);
        expect(value.trim(), isNotEmpty, reason: key);
      }
      // No two different failures share one vague text.
      expect(texts.values.toSet().length, texts.length);
    });

    test('$lang: a dropped stream is not "cannot reach the server"', () {
      const dropped = ApiException(
        'lost',
        isNetwork: true,
        code: kStreamDroppedCode,
      );
      expect(apiErrorText(l10n, dropped), l10n.errorStreamDropped);
      const offline = ApiException('no server', isNetwork: true);
      expect(apiErrorText(l10n, offline), l10n.errorNetwork);
    });

    test('$lang: save failure says whether a retry needs a new AI call', () {
      expect(
        apiErrorText(
          l10n,
          _err('NOTES_SAVE_FAILED', details: {'cached': true}),
        ),
        l10n.errorNotesSaveFailed,
      );
      expect(
        apiErrorText(
          l10n,
          _err('NOTES_SAVE_FAILED', details: {'cached': false}),
        ),
        l10n.errorNotesSaveFailedLost,
      );
    });

    test('$lang: says when a backup model was also tried', () {
      final text = apiErrorText(
        l10n,
        _err('AI_OVERLOADED', details: {'fallbackTried': true}),
      );
      expect(text, startsWith(l10n.errorAiOverloaded));
      expect(text, endsWith(l10n.errorFallbackTried));
      expect(apiErrorText(l10n, _err('AI_OVERLOADED')), l10n.errorAiOverloaded);
    });
  }

  test('retry advice: the server decides; otherwise permanent codes are not retryable', () {
    expect(apiErrorRetryable(_err('AI_OVERLOADED')), isTrue);
    expect(apiErrorRetryable(_err('AI_AUTH_FAILED')), isFalse);
    expect(apiErrorRetryable(_err('AI_DECLINED')), isFalse);
    expect(
      apiErrorRetryable(_err('AI_TIMEOUT', details: {'retryable': false})),
      isFalse,
    );
    expect(apiErrorRetryable(const ApiException('x', isNetwork: true)), isTrue);
  });
}
