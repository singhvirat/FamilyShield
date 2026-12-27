import 'dart:async';

import 'package:flutter/foundation.dart';
import 'package:flutter/widgets.dart';
import 'package:flutter_localizations/flutter_localizations.dart';
import 'package:intl/intl.dart' as intl;

import 'app_localizations_en.dart';
import 'app_localizations_hi.dart';
import 'app_localizations_mr.dart';

// ignore_for_file: type=lint

/// Callers can lookup localized strings with an instance of AppLocalizations
/// returned by `AppLocalizations.of(context)`.
///
/// Applications need to include `AppLocalizations.delegate()` in their app's
/// `localizationDelegates` list, and the locales they support in the app's
/// `supportedLocales` list. For example:
///
/// ```dart
/// import 'generated/app_localizations.dart';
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
    Locale('hi'),
    Locale('mr'),
  ];

  /// No description provided for @appName.
  ///
  /// In en, this message translates to:
  /// **'FamilyShield'**
  String get appName;

  /// No description provided for @welcomeEyebrow.
  ///
  /// In en, this message translates to:
  /// **'YOUR FAMILY SAFETY COMPANION'**
  String get welcomeEyebrow;

  /// No description provided for @chooseLanguageTitle.
  ///
  /// In en, this message translates to:
  /// **'Choose your language'**
  String get chooseLanguageTitle;

  /// No description provided for @chooseLanguageSubtitle.
  ///
  /// In en, this message translates to:
  /// **'You can change this anytime from Home.'**
  String get chooseLanguageSubtitle;

  /// No description provided for @continueBtn.
  ///
  /// In en, this message translates to:
  /// **'Continue'**
  String get continueBtn;

  /// No description provided for @independentNotice.
  ///
  /// In en, this message translates to:
  /// **'Independent safety app · Not affiliated with any government agency.'**
  String get independentNotice;

  /// No description provided for @goodMorning.
  ///
  /// In en, this message translates to:
  /// **'Good morning'**
  String get goodMorning;

  /// No description provided for @demoUserName.
  ///
  /// In en, this message translates to:
  /// **'Asha'**
  String get demoUserName;

  /// No description provided for @langSwitchPill.
  ///
  /// In en, this message translates to:
  /// **'अ / A'**
  String get langSwitchPill;

  /// No description provided for @changeLanguageLabel.
  ///
  /// In en, this message translates to:
  /// **'Change language'**
  String get changeLanguageLabel;

  /// No description provided for @heroEyebrow.
  ///
  /// In en, this message translates to:
  /// **'INSTANT SAFETY CHECK'**
  String get heroEyebrow;

  /// No description provided for @checkForScam.
  ///
  /// In en, this message translates to:
  /// **'Check for Scam'**
  String get checkForScam;

  /// No description provided for @checkForScamSub.
  ///
  /// In en, this message translates to:
  /// **'Paste a suspicious message or link'**
  String get checkForScamSub;

  /// No description provided for @startCheck.
  ///
  /// In en, this message translates to:
  /// **'Start check'**
  String get startCheck;

  /// No description provided for @screenshot.
  ///
  /// In en, this message translates to:
  /// **'Screenshot'**
  String get screenshot;

  /// No description provided for @screenshotSub.
  ///
  /// In en, this message translates to:
  /// **'Scan a photo'**
  String get screenshotSub;

  /// No description provided for @checkLink.
  ///
  /// In en, this message translates to:
  /// **'Check Link'**
  String get checkLink;

  /// No description provided for @checkLinkSub.
  ///
  /// In en, this message translates to:
  /// **'Safe URL test'**
  String get checkLinkSub;

  /// No description provided for @familyCircle.
  ///
  /// In en, this message translates to:
  /// **'Family circle'**
  String get familyCircle;

  /// No description provided for @familyCount.
  ///
  /// In en, this message translates to:
  /// **'3 protected members'**
  String get familyCount;

  /// No description provided for @latestCheck.
  ///
  /// In en, this message translates to:
  /// **'Latest check'**
  String get latestCheck;

  /// No description provided for @seeAll.
  ///
  /// In en, this message translates to:
  /// **'See all'**
  String get seeAll;

  /// No description provided for @lostMoneyCall1930.
  ///
  /// In en, this message translates to:
  /// **'Lost money? Call 1930'**
  String get lostMoneyCall1930;

  /// No description provided for @helpline24x7.
  ///
  /// In en, this message translates to:
  /// **'24×7 cyber helpline'**
  String get helpline24x7;

  /// No description provided for @navHome.
  ///
  /// In en, this message translates to:
  /// **'Home'**
  String get navHome;

  /// No description provided for @navHistory.
  ///
  /// In en, this message translates to:
  /// **'History'**
  String get navHistory;

  /// No description provided for @navFamily.
  ///
  /// In en, this message translates to:
  /// **'Family'**
  String get navFamily;

  /// No description provided for @checkMessageTitle.
  ///
  /// In en, this message translates to:
  /// **'Check Message'**
  String get checkMessageTitle;

  /// No description provided for @pastePrivacyNote.
  ///
  /// In en, this message translates to:
  /// **'Paste or share from WhatsApp. We never read your private chats.'**
  String get pastePrivacyNote;

  /// No description provided for @messageTextLabel.
  ///
  /// In en, this message translates to:
  /// **'Message text'**
  String get messageTextLabel;

  /// No description provided for @pasteHint.
  ///
  /// In en, this message translates to:
  /// **'Paste suspicious SMS or WhatsApp text here...'**
  String get pasteHint;

  /// No description provided for @analyzeMessageBtn.
  ///
  /// In en, this message translates to:
  /// **'Check Message'**
  String get analyzeMessageBtn;

  /// No description provided for @tryExampleLabel.
  ///
  /// In en, this message translates to:
  /// **'Try a demo example'**
  String get tryExampleLabel;

  /// No description provided for @sampleKyc.
  ///
  /// In en, this message translates to:
  /// **'KYC scam'**
  String get sampleKyc;

  /// No description provided for @sampleJob.
  ///
  /// In en, this message translates to:
  /// **'Job scam'**
  String get sampleJob;

  /// No description provided for @sampleFamily.
  ///
  /// In en, this message translates to:
  /// **'Family msg'**
  String get sampleFamily;

  /// No description provided for @resultTitle.
  ///
  /// In en, this message translates to:
  /// **'Result'**
  String get resultTitle;

  /// No description provided for @eyebrowHigh.
  ///
  /// In en, this message translates to:
  /// **'HIGH RISK ALERT'**
  String get eyebrowHigh;

  /// No description provided for @eyebrowSuspicious.
  ///
  /// In en, this message translates to:
  /// **'SUSPICIOUS MESSAGE'**
  String get eyebrowSuspicious;

  /// No description provided for @eyebrowUncertain.
  ///
  /// In en, this message translates to:
  /// **'UNVERIFIED LINK'**
  String get eyebrowUncertain;

  /// No description provided for @eyebrowNeutral.
  ///
  /// In en, this message translates to:
  /// **'NO KNOWN SIGN'**
  String get eyebrowNeutral;

  /// No description provided for @listenToResult.
  ///
  /// In en, this message translates to:
  /// **'Listen to result'**
  String get listenToResult;

  /// No description provided for @stopListening.
  ///
  /// In en, this message translates to:
  /// **'Stop listening'**
  String get stopListening;

  /// No description provided for @whatToDoNext.
  ///
  /// In en, this message translates to:
  /// **'What to do next'**
  String get whatToDoNext;

  /// No description provided for @whyWeFlagged.
  ///
  /// In en, this message translates to:
  /// **'Why we flagged this'**
  String get whyWeFlagged;

  /// No description provided for @notSavedChip.
  ///
  /// In en, this message translates to:
  /// **'Not saved'**
  String get notSavedChip;

  /// No description provided for @messageCheckedLabel.
  ///
  /// In en, this message translates to:
  /// **'Message you checked'**
  String get messageCheckedLabel;

  /// No description provided for @ephemeralPrivacyNote.
  ///
  /// In en, this message translates to:
  /// **'Your original message disappears when you leave this screen.'**
  String get ephemeralPrivacyNote;

  /// No description provided for @aiDisclaimer.
  ///
  /// In en, this message translates to:
  /// **'Automated check can make mistakes and is not a guarantee. Always confirm with your bank.'**
  String get aiDisclaimer;

  /// No description provided for @reportWrongResult.
  ///
  /// In en, this message translates to:
  /// **'Report wrong or harmful result'**
  String get reportWrongResult;

  /// No description provided for @alertFamily.
  ///
  /// In en, this message translates to:
  /// **'Alert family'**
  String get alertFamily;

  /// No description provided for @call1930.
  ///
  /// In en, this message translates to:
  /// **'Call 1930'**
  String get call1930;

  /// No description provided for @alertModalTitle.
  ///
  /// In en, this message translates to:
  /// **'Alert my family'**
  String get alertModalTitle;

  /// No description provided for @alertModalSub.
  ///
  /// In en, this message translates to:
  /// **'Choose who gets a generic alert. Your message text is NOT sent.'**
  String get alertModalSub;

  /// No description provided for @sendAlertBtn.
  ///
  /// In en, this message translates to:
  /// **'Send Alert'**
  String get sendAlertBtn;

  /// No description provided for @cancelBtn.
  ///
  /// In en, this message translates to:
  /// **'Cancel'**
  String get cancelBtn;

  /// No description provided for @alertSentSnack.
  ///
  /// In en, this message translates to:
  /// **'Generic family alert queued: \"Please check in with Asha.\"'**
  String get alertSentSnack;

  /// No description provided for @reportModalTitle.
  ///
  /// In en, this message translates to:
  /// **'Report result'**
  String get reportModalTitle;

  /// No description provided for @reportModalSub.
  ///
  /// In en, this message translates to:
  /// **'Help us improve accuracy and safety.'**
  String get reportModalSub;

  /// No description provided for @reportMissedScam.
  ///
  /// In en, this message translates to:
  /// **'Missed a real scam'**
  String get reportMissedScam;

  /// No description provided for @reportFalsePositive.
  ///
  /// In en, this message translates to:
  /// **'Flagged a genuine message'**
  String get reportFalsePositive;

  /// No description provided for @reportConfusing.
  ///
  /// In en, this message translates to:
  /// **'Explanation was confusing or harmful'**
  String get reportConfusing;

  /// No description provided for @submitBtn.
  ///
  /// In en, this message translates to:
  /// **'Submit'**
  String get submitBtn;

  /// No description provided for @reportSentSnack.
  ///
  /// In en, this message translates to:
  /// **'Thank you — feedback recorded.'**
  String get reportSentSnack;

  /// No description provided for @historyTitle.
  ///
  /// In en, this message translates to:
  /// **'History'**
  String get historyTitle;

  /// No description provided for @historySub.
  ///
  /// In en, this message translates to:
  /// **'Summaries only — raw messages are never saved.'**
  String get historySub;

  /// No description provided for @familyTitle.
  ///
  /// In en, this message translates to:
  /// **'Family'**
  String get familyTitle;

  /// No description provided for @familyPrivacyNote.
  ///
  /// In en, this message translates to:
  /// **'Private checks stay private — admins cannot read your messages.'**
  String get familyPrivacyNote;

  /// No description provided for @inviteMember.
  ///
  /// In en, this message translates to:
  /// **'Invite Member'**
  String get inviteMember;

  /// No description provided for @emergencyTitle.
  ///
  /// In en, this message translates to:
  /// **'Emergency Help'**
  String get emergencyTitle;

  /// No description provided for @emergencyOfflineBadge.
  ///
  /// In en, this message translates to:
  /// **'WORKS OFFLINE · NO LOGIN NEEDED'**
  String get emergencyOfflineBadge;

  /// No description provided for @emergencySub.
  ///
  /// In en, this message translates to:
  /// **'National Cyber Financial Fraud Helpline'**
  String get emergencySub;

  /// No description provided for @openPortalBtn.
  ///
  /// In en, this message translates to:
  /// **'Open cybercrime.gov.in'**
  String get openPortalBtn;

  /// No description provided for @emergencyStep1.
  ///
  /// In en, this message translates to:
  /// **'Call 1930 immediately if money was sent or debited.'**
  String get emergencyStep1;

  /// No description provided for @emergencyStep2.
  ///
  /// In en, this message translates to:
  /// **'Contact your bank using the number printed on your card.'**
  String get emergencyStep2;

  /// No description provided for @emergencyStep3.
  ///
  /// In en, this message translates to:
  /// **'File a complaint on cybercrime.gov.in (opens in browser).'**
  String get emergencyStep3;

  /// No description provided for @emergencyStep4.
  ///
  /// In en, this message translates to:
  /// **'Save screenshots and UPI transaction IDs as evidence.'**
  String get emergencyStep4;

  /// No description provided for @recoveryWarning.
  ///
  /// In en, this message translates to:
  /// **'Never share OTP or PIN with anyone claiming to recover lost money. This app cannot recover funds.'**
  String get recoveryWarning;

  /// No description provided for @comingInPhase3.
  ///
  /// In en, this message translates to:
  /// **'On-device OCR and SSRF-safe URL checking will be connected in Phase 3.'**
  String get comingInPhase3;

  /// No description provided for @dialerFallback.
  ///
  /// In en, this message translates to:
  /// **'Could not open phone dialer. Please dial 1930 manually.'**
  String get dialerFallback;

  /// No description provided for @demoModeNotice.
  ///
  /// In en, this message translates to:
  /// **'Phase 1.5 preview: using local sample checks for senior usability testing.'**
  String get demoModeNotice;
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
      <String>['en', 'hi', 'mr'].contains(locale.languageCode);

  @override
  bool shouldReload(_AppLocalizationsDelegate old) => false;
}

AppLocalizations lookupAppLocalizations(Locale locale) {
  // Lookup logic when only language code is specified.
  switch (locale.languageCode) {
    case 'en':
      return AppLocalizationsEn();
    case 'hi':
      return AppLocalizationsHi();
    case 'mr':
      return AppLocalizationsMr();
  }

  throw FlutterError(
    'AppLocalizations.delegate failed to load unsupported locale "$locale". This is likely '
    'an issue with the localizations generation tool. Please file an issue '
    'on GitHub with a reproducible sample app and the gen-l10n configuration '
    'that was used.',
  );
}
