import 'package:flutter/widgets.dart';

import '../domain/app_failure.dart';
import '../domain/ui_effect.dart';
import 'app_localizations.dart';
import 'app_localizations_en.dart';
import 'app_localizations_id.dart';

/// Maps [AppFailure] and [MessageKey] to localized user-facing copy.
abstract final class FailureMessages {
  static AppLocalizations _l10nOf(BuildContext context) {
    final found = AppLocalizations.of(context);
    if (found != null) return found;
    final code = Localizations.maybeLocaleOf(context)?.languageCode;
    return code == 'id' ? AppLocalizationsId() : AppLocalizationsEn();
  }

  static String forContext(BuildContext context, AppFailure failure) =>
      fromFailure(failure, _l10nOf(context));

  static String messageForContext(BuildContext context, MessageKey key) =>
      fromMessageKey(key, _l10nOf(context));
  static String fromFailure(AppFailure failure, AppLocalizations l10n) {
    return switch (failure) {
      NetworkFailure() => l10n.errNetwork,
      UnauthenticatedFailure(:final isInvalidCredentials) =>
        isInvalidCredentials
            ? l10n.errInvalidCredentials
            : l10n.errUnauthenticated,
      ForbiddenFailure() => l10n.errForbidden,
      NotFoundFailure() => l10n.errNotFound,
      ValidationFailure(:final message) =>
        (message != null && message.isNotEmpty) ? message : l10n.errValidation,
      ConflictFailure() => l10n.errConflict,
      RateLimitedFailure() => l10n.errRateLimited,
      UpdateRequiredFailure() => l10n.errUpdateRequired,
      StorageFailure() => l10n.errStorage,
      ServerFailure(:final requestId) => (requestId != null && requestId.isNotEmpty)
          ? l10n.errServerWithRef(shortRef(requestId))
          : l10n.errServer,
    };
  }

  static String fromMessageKey(MessageKey key, AppLocalizations l10n) {
    return switch (key) {
      MessageKey.savedOnPhone => l10n.msgSavedOnPhone,
      MessageKey.syncCompleted => l10n.msgSyncCompleted,
      MessageKey.inspectionSubmitted => l10n.msgInspectionSubmitted,
      MessageKey.repairVerified => l10n.msgRepairVerified,
      MessageKey.repairRejected => l10n.msgRepairRejected,
      MessageKey.handoverOpened => l10n.msgHandoverOpened,
      MessageKey.handoverApproved => l10n.msgHandoverApproved,
      MessageKey.handoverAccepted => l10n.msgHandoverAccepted,
      MessageKey.handoverRejected => l10n.msgHandoverRejected,
      MessageKey.handoverResumed => l10n.msgHandoverResumed,
      MessageKey.documentReady => l10n.msgDocumentReady,
      MessageKey.documentDownloaded => l10n.msgDocumentDownloaded,
      MessageKey.actionFailed => l10n.msgActionFailed,
    };
  }

  static String shortRef(String requestId) {
    final cleaned = requestId.replaceAll('-', '');
    if (cleaned.length <= 6) return cleaned.toUpperCase();
    return cleaned.substring(cleaned.length - 6).toUpperCase();
  }
}
