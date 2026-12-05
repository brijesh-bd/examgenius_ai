import '../../l10n/app_localizations.dart';
import 'api_client.dart';

/// Localized, student-friendly text for any error from a repository call.
///
/// Each message says what failed, whether anything was saved and whether
/// trying again can help. When the server reports that a backup AI model was
/// also tried (`details.fallbackTried`), a sentence says so.
String apiErrorText(AppLocalizations l10n, Object? error) {
  final text = _baseText(l10n, error);
  final tried = error is ApiException && error.details['fallbackTried'] == true;
  return tried ? '$text ${l10n.errorFallbackTried}' : text;
}

String _baseText(AppLocalizations l10n, Object? error) {
  if (error is! ApiException) return l10n.errorGeneric;
  switch (error.code) {
    // The stream broke after it started: the server keeps going and saves.
    case kStreamDroppedCode:
      return l10n.errorStreamDropped;
    case kStreamTimeoutCode:
      return l10n.errorStreamTimeout;
    case kBadStreamEventCode:
      return l10n.errorBadStreamEvent;
  }
  if (error.isNetwork) return l10n.errorNetwork;
  switch (error.code) {
    // Gemini quota used up: nothing was saved or counted; try later.
    case 'AI_QUOTA_EXHAUSTED':
      return l10n.errorAiQuota;
    // Checked against the coverage list and still incomplete (nothing saved).
    case 'CONTENT_INCOMPLETE':
      return l10n.errorContentIncomplete;
    // Why an AI call failed (server codes, from HTTP status / finish reason).
    case 'AI_OVERLOADED':
      return l10n.errorAiOverloaded;
    case 'AI_TIMEOUT':
      return l10n.errorAiTimeout;
    case 'AI_TRUNCATED':
      return l10n.errorAiTruncated;
    case 'AI_INCOMPLETE':
      return l10n.errorAiIncomplete;
    case 'AI_NETWORK':
      return l10n.errorAiNetwork;
    case 'AI_NOT_CONFIGURED':
      return l10n.errorAiNotConfigured;
    case 'AI_AUTH_FAILED':
      return l10n.errorAiAuthFailed;
    case 'AI_BAD_REQUEST':
      return l10n.errorAiBadRequest;
    case 'AI_MODEL_NOT_FOUND':
      return l10n.errorAiModelMissing;
    case 'AI_PROVIDER_ERROR':
      return l10n.errorAiProvider;
    case 'AI_GATEWAY_ERROR':
      return l10n.errorAiGateway;
    case 'AI_INTERRUPTED':
      return l10n.errorAiInterrupted;
    case 'AI_DECLINED':
      return l10n.errorAiDeclined;
    case 'AI_INVALID_RESPONSE':
      return l10n.errorAiInvalid;
    case 'AI_EMPTY':
      return l10n.errorAiEmpty;
    case 'AI_BUSY':
      return l10n.errorAiBusy;
    // Generated, but MongoDB did not confirm the save: never called "saved".
    case 'NOTES_SAVE_FAILED':
      return error.details['cached'] == true
          ? l10n.errorNotesSaveFailed
          : l10n.errorNotesSaveFailedLost;
  }
  if (error.statusCode == 503) return l10n.errorAiBusy;
  if (error.statusCode == 401) return l10n.errorSessionExpired;
  return l10n.errorGeneric;
}

/// True when trying the same request again can help (temporary failures).
/// Permanent ones (authentication, a declined topic, a bad request, a
/// missing model) need another topic or an administrator instead.
bool apiErrorRetryable(Object? error) {
  if (error is! ApiException) return true;
  final fromServer = error.details['retryable'];
  if (fromServer is bool) return fromServer;
  return !const {
    'AI_AUTH_FAILED',
    'AI_BAD_REQUEST',
    'AI_MODEL_NOT_FOUND',
    'AI_DECLINED',
    'AI_NOT_CONFIGURED',
  }.contains(error.code);
}
