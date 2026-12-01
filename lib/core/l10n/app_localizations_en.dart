// ignore: unused_import
import 'package:intl/intl.dart' as intl;

import 'app_localizations.dart';

// ignore_for_file: type=lint

/// The translations for English (`en`).
class AppLocalizationsEn extends AppLocalizations {
  AppLocalizationsEn([String locale = 'en']) : super(locale);

  @override
  String get appTitleField => 'AVENOR Field';

  @override
  String get appTitleAdmin => 'AVENOR Admin';

  @override
  String get retry => 'Try again';

  @override
  String get cancel => 'Cancel';

  @override
  String get syncLocalOnly => 'Draft on this phone';

  @override
  String get syncPending => 'Waiting to sync';

  @override
  String get syncSyncing => 'Syncing';

  @override
  String get syncSynced => 'Synced';

  @override
  String get syncFailed => 'Not synced, tap to see why';

  @override
  String get syncConflict => 'Needs your decision';

  @override
  String get msgSavedOnPhone => 'Saved on this phone';

  @override
  String get msgSyncCompleted => 'Sync completed';

  @override
  String get msgInspectionSubmitted => 'Inspection submitted';

  @override
  String get msgRepairVerified => 'Repair verified';

  @override
  String get msgRepairRejected => 'Repair rejected';

  @override
  String get msgHandoverOpened => 'Handover opened';

  @override
  String get msgHandoverApproved => 'Handover approved';

  @override
  String get msgHandoverAccepted => 'Unit handover accepted';

  @override
  String get msgHandoverRejected => 'Handover rejected';

  @override
  String get msgHandoverResumed => 'Handover preparation resumed';

  @override
  String get msgDocumentReady => 'Document ready';

  @override
  String get msgDocumentDownloaded => 'PDF saved to device';

  @override
  String get msgActionFailed => 'Could not complete action. Try again.';

  @override
  String get errNetwork =>
      'You appear to be offline. Your work is saved on this phone and will sync when you are online.';

  @override
  String get errUnauthenticated =>
      'Your session expired. Sign in again to continue.';

  @override
  String get errInvalidCredentials => 'Incorrect email or password.';

  @override
  String get errForbidden => 'You do not have permission for this action.';

  @override
  String get errNotFound => 'This record is no longer available.';

  @override
  String get errValidation => 'Check the highlighted fields and try again.';

  @override
  String get errConflict =>
      'This record changed on the server. Review the latest version.';

  @override
  String get errRateLimited =>
      'Too many requests. Wait a moment and try again.';

  @override
  String get errUpdateRequired =>
      'Update AVENOR to continue. Your pending work stays safe on this phone.';

  @override
  String get errStorage =>
      'Could not save data on this phone. Check available storage.';

  @override
  String get errServer => 'Something went wrong on our end. Try again.';

  @override
  String errServerWithRef(String ref) {
    return 'Something went wrong on our end. Try again. (Ref $ref)';
  }

  @override
  String get inboxTitle => 'Inbox';

  @override
  String get resolveConflictTitle => 'Resolve conflict';

  @override
  String get prepareOfflineTitle => 'Prepare for offline';

  @override
  String get floorPlansTitle => 'Floor plans';

  @override
  String get scanUnitQrTitle => 'Scan unit QR';

  @override
  String get biometricUnlockTitle => 'Biometric unlock';

  @override
  String get deviceReportedLabel => 'Device-reported';
}
