/// Static non-secret configuration constants for FamilyShield.
/// Override `API_BASE_URL` at build/run time via `--dart-define-from-file`.
abstract final class AppConfig {
  /// Optional backend base URL (e.g. `https://api.yourdomain.com`).
  /// When empty, Phase 1.5 local sample fixtures are used for usability testing.
  static const String apiBaseUrl = String.fromEnvironment('API_BASE_URL');

  /// Whether the app is configured to call a live backend API.
  static bool get hasRemoteApi => apiBaseUrl.trim().isNotEmpty;

  /// National Cyber Financial Fraud Helpline (dialed via ACTION_DIAL).
  static const String emergencyHelpline = '1930';

  /// Official National Cyber Crime Reporting Portal (opened externally).
  static const String cybercrimePortalUrl = 'https://www.cybercrime.gov.in/';

  /// Minimum height for primary action buttons per senior accessibility spec.
  static const double minPrimaryButtonHeight = 56;

  /// Minimum touch target size per WCAG / Material guidance.
  static const double minTouchTarget = 48;
}
