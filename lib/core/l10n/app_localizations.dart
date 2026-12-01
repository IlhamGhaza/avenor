import 'dart:async';

import 'package:flutter/foundation.dart';
import 'package:flutter/widgets.dart';
import 'package:flutter_localizations/flutter_localizations.dart';
import 'package:intl/intl.dart' as intl;

import 'app_localizations_en.dart';
import 'app_localizations_id.dart';

// ignore_for_file: type=lint

/// Callers can lookup localized strings with an instance of AppLocalizations
/// returned by `AppLocalizations.of(context)`.
///
/// Applications need to include `AppLocalizations.delegate()` in their app's
/// `localizationDelegates` list, and the locales they support in the app's
/// `supportedLocales` list. For example:
///
/// ```dart
/// import 'l10n/app_localizations.dart';
///
/// return MaterialApp(
///   localizationsDelegates: AppLocalizations.localizationsDelegates,
///   supportedLocales: AppLocalizations.supportedLocales,
///   home: MyApplicationHome(),
/// );
/// ```
///
/// ## Update pubspec.yaml
///
/// Please make sure to update your pubspec.yaml to include the following
/// packages:
///
/// ```yaml
/// dependencies:
///   # Internationalization support.
///   flutter_localizations:
///     sdk: flutter
///   intl: any # Use the pinned version from flutter_localizations
///
///   # Rest of dependencies
/// ```
///
/// ## iOS Applications
///
/// iOS applications define key application metadata, including supported
/// locales, in an Info.plist file that is built into the application bundle.
/// To configure the locales supported by your app, you’ll need to edit this
/// file.
///
/// First, open your project’s ios/Runner.xcworkspace Xcode workspace file.
/// Then, in the Project Navigator, open the Info.plist file under the Runner
/// project’s Runner folder.
///
/// Next, select the Information Property List item, select Add Item from the
/// Editor menu, then select Localizations from the pop-up menu.
///
/// Select and expand the newly-created Localizations item then, for each
/// locale your application supports, add a new item and select the locale
/// you wish to add from the pop-up menu in the Value field. This list should
/// be consistent with the languages listed in the AppLocalizations.supportedLocales
/// property.
abstract class AppLocalizations {
  AppLocalizations(String locale)
    : localeName = intl.Intl.canonicalizedLocale(locale.toString());

  final String localeName;

  static AppLocalizations of(BuildContext context) {
    return Localizations.of<AppLocalizations>(context, AppLocalizations)!;
  }

  static const LocalizationsDelegate<AppLocalizations> delegate =
      _AppLocalizationsDelegate();

  /// A list of this localizations delegate along with the default localizations
  /// delegates.
  ///
  /// Returns a list of localizations delegates containing this delegate along with
  /// GlobalMaterialLocalizations.delegate, GlobalCupertinoLocalizations.delegate,
  /// and GlobalWidgetsLocalizations.delegate.
  ///
  /// Additional delegates can be added by appending to this list in
  /// MaterialApp. This list does not have to be used at all if a custom list
  /// of delegates is preferred or required.
  static const List<LocalizationsDelegate<dynamic>> localizationsDelegates =
      <LocalizationsDelegate<dynamic>>[
        delegate,
        GlobalMaterialLocalizations.delegate,
        GlobalCupertinoLocalizations.delegate,
        GlobalWidgetsLocalizations.delegate,
      ];

  /// A list of this localizations delegate's supported locales.
  static const List<Locale> supportedLocales = <Locale>[
    Locale('en'),
    Locale('id'),
  ];

  /// No description provided for @appTitleField.
  ///
  /// In en, this message translates to:
  /// **'AVENOR Field'**
  String get appTitleField;

  /// No description provided for @appTitleAdmin.
  ///
  /// In en, this message translates to:
  /// **'AVENOR Admin'**
  String get appTitleAdmin;

  /// No description provided for @retry.
  ///
  /// In en, this message translates to:
  /// **'Try again'**
  String get retry;

  /// No description provided for @cancel.
  ///
  /// In en, this message translates to:
  /// **'Cancel'**
  String get cancel;

  /// No description provided for @syncLocalOnly.
  ///
  /// In en, this message translates to:
  /// **'Draft on this phone'**
  String get syncLocalOnly;

  /// No description provided for @syncPending.
  ///
  /// In en, this message translates to:
  /// **'Waiting to sync'**
  String get syncPending;

  /// No description provided for @syncSyncing.
  ///
  /// In en, this message translates to:
  /// **'Syncing'**
  String get syncSyncing;

  /// No description provided for @syncSynced.
  ///
  /// In en, this message translates to:
  /// **'Synced'**
  String get syncSynced;

  /// No description provided for @syncFailed.
  ///
  /// In en, this message translates to:
  /// **'Not synced, tap to see why'**
  String get syncFailed;

  /// No description provided for @syncConflict.
  ///
  /// In en, this message translates to:
  /// **'Needs your decision'**
  String get syncConflict;

  /// No description provided for @msgSavedOnPhone.
  ///
  /// In en, this message translates to:
  /// **'Saved on this phone'**
  String get msgSavedOnPhone;

  /// No description provided for @msgSyncCompleted.
  ///
  /// In en, this message translates to:
  /// **'Sync completed'**
  String get msgSyncCompleted;

  /// No description provided for @msgInspectionSubmitted.
  ///
  /// In en, this message translates to:
  /// **'Inspection submitted'**
  String get msgInspectionSubmitted;

  /// No description provided for @msgRepairVerified.
  ///
  /// In en, this message translates to:
  /// **'Repair verified'**
  String get msgRepairVerified;

  /// No description provided for @msgRepairRejected.
  ///
  /// In en, this message translates to:
  /// **'Repair rejected'**
  String get msgRepairRejected;

  /// No description provided for @msgHandoverOpened.
  ///
  /// In en, this message translates to:
  /// **'Handover opened'**
  String get msgHandoverOpened;

  /// No description provided for @msgHandoverApproved.
  ///
  /// In en, this message translates to:
  /// **'Handover approved'**
  String get msgHandoverApproved;

  /// No description provided for @msgHandoverAccepted.
  ///
  /// In en, this message translates to:
  /// **'Unit handover accepted'**
  String get msgHandoverAccepted;

  /// No description provided for @msgHandoverRejected.
  ///
  /// In en, this message translates to:
  /// **'Handover rejected'**
  String get msgHandoverRejected;

  /// No description provided for @msgHandoverResumed.
  ///
  /// In en, this message translates to:
  /// **'Handover preparation resumed'**
  String get msgHandoverResumed;

  /// No description provided for @msgDocumentReady.
  ///
  /// In en, this message translates to:
  /// **'Document ready'**
  String get msgDocumentReady;

  /// No description provided for @msgDocumentDownloaded.
  ///
  /// In en, this message translates to:
  /// **'PDF saved to device'**
  String get msgDocumentDownloaded;

  /// No description provided for @msgActionFailed.
  ///
  /// In en, this message translates to:
  /// **'Could not complete action. Try again.'**
  String get msgActionFailed;

  /// No description provided for @errNetwork.
  ///
  /// In en, this message translates to:
  /// **'You appear to be offline. Your work is saved on this phone and will sync when you are online.'**
  String get errNetwork;

  /// No description provided for @errUnauthenticated.
  ///
  /// In en, this message translates to:
  /// **'Your session expired. Sign in again to continue.'**
  String get errUnauthenticated;

  /// No description provided for @errInvalidCredentials.
  ///
  /// In en, this message translates to:
  /// **'Incorrect email or password.'**
  String get errInvalidCredentials;

  /// No description provided for @errForbidden.
  ///
  /// In en, this message translates to:
  /// **'You do not have permission for this action.'**
  String get errForbidden;

  /// No description provided for @errNotFound.
  ///
  /// In en, this message translates to:
  /// **'This record is no longer available.'**
  String get errNotFound;

  /// No description provided for @errValidation.
  ///
  /// In en, this message translates to:
  /// **'Check the highlighted fields and try again.'**
  String get errValidation;

  /// No description provided for @errConflict.
  ///
  /// In en, this message translates to:
  /// **'This record changed on the server. Review the latest version.'**
  String get errConflict;

  /// No description provided for @errRateLimited.
  ///
  /// In en, this message translates to:
  /// **'Too many requests. Wait a moment and try again.'**
  String get errRateLimited;

  /// No description provided for @errUpdateRequired.
  ///
  /// In en, this message translates to:
  /// **'Update AVENOR to continue. Your pending work stays safe on this phone.'**
  String get errUpdateRequired;

  /// No description provided for @errStorage.
  ///
  /// In en, this message translates to:
  /// **'Could not save data on this phone. Check available storage.'**
  String get errStorage;

  /// No description provided for @errServer.
  ///
  /// In en, this message translates to:
  /// **'Something went wrong on our end. Try again.'**
  String get errServer;

  /// No description provided for @errServerWithRef.
  ///
  /// In en, this message translates to:
  /// **'Something went wrong on our end. Try again. (Ref {ref})'**
  String errServerWithRef(String ref);

  /// No description provided for @inboxTitle.
  ///
  /// In en, this message translates to:
  /// **'Inbox'**
  String get inboxTitle;

  /// No description provided for @resolveConflictTitle.
  ///
  /// In en, this message translates to:
  /// **'Resolve conflict'**
  String get resolveConflictTitle;

  /// No description provided for @prepareOfflineTitle.
  ///
  /// In en, this message translates to:
  /// **'Prepare for offline'**
  String get prepareOfflineTitle;

  /// No description provided for @floorPlansTitle.
  ///
  /// In en, this message translates to:
  /// **'Floor plans'**
  String get floorPlansTitle;

  /// No description provided for @scanUnitQrTitle.
  ///
  /// In en, this message translates to:
  /// **'Scan unit QR'**
  String get scanUnitQrTitle;

  /// No description provided for @biometricUnlockTitle.
  ///
  /// In en, this message translates to:
  /// **'Biometric unlock'**
  String get biometricUnlockTitle;

  /// No description provided for @deviceReportedLabel.
  ///
  /// In en, this message translates to:
  /// **'Device-reported'**
  String get deviceReportedLabel;
}

class _AppLocalizationsDelegate
    extends LocalizationsDelegate<AppLocalizations> {
  const _AppLocalizationsDelegate();

  @override
  Future<AppLocalizations> load(Locale locale) {
    return SynchronousFuture<AppLocalizations>(lookupAppLocalizations(locale));
  }

  @override
  bool isSupported(Locale locale) =>
      <String>['en', 'id'].contains(locale.languageCode);

  @override
  bool shouldReload(_AppLocalizationsDelegate old) => false;
}

AppLocalizations lookupAppLocalizations(Locale locale) {
  // Lookup logic when only language code is specified.
  switch (locale.languageCode) {
    case 'en':
      return AppLocalizationsEn();
    case 'id':
      return AppLocalizationsId();
  }

  throw FlutterError(
    'AppLocalizations.delegate failed to load unsupported locale "$locale". This is likely '
    'an issue with the localizations generation tool. Please file an issue '
    'on GitHub with a reproducible sample app and the gen-l10n configuration '
    'that was used.',
  );
}
