/// Static non-secret configuration constants for FamilyShield.
abstract final class AppConfig {
  /// National Cyber Financial Fraud Helpline (dialed via ACTION_DIAL).
  static const String emergencyHelpline = '1930';

  /// Official National Cyber Crime Reporting Portal (opened externally).
  static const String cybercrimePortalUrl = 'https://www.cybercrime.gov.in/';

  /// Minimum height for primary action buttons per senior accessibility spec.
  static const double minPrimaryButtonHeight = 56;

  /// Minimum touch target size per WCAG / Material guidance.
  static const double minTouchTarget = 48;
}
