/// Pure Dart domain models for scam detection (zero Flutter / network imports).
enum RiskLevel { high, suspicious, uncertain, noKnownThreatDetected }

/// Severity level linked to a highlighted phrase and explanation bullet.
enum ReasonSeverity { high, medium, info }

/// Plain-language reason explaining why content was flagged.
final class ScanReason {
  const new({
    required this.id,
    required this.label,
    required this.severity,
    this.badgeNumber,
  });

  final String id;
  final String label;
  final ReasonSeverity severity;
  final int? badgeNumber;
}

/// Ephemeral UTF-16 code-unit offsets against client's in-memory message text.
final class HighlightSpan {
  const new({
    required this.start,
    required this.end,
    required this.reasonId,
    required this.severity,
    this.badgeNumber,
  });

  final int start;
  final int end;
  final String reasonId;
  final ReasonSeverity severity;
  final int? badgeNumber;
}

/// Immutable scan result displayed on the Result screen.
/// Note: [originalMessageInMemory] is NEVER persisted to DB or history.
final class ScanResult {
  const new({
    required this.id,
    required this.riskLevel,
    required this.scamCategory,
    required this.headline,
    required this.summary,
    required this.recommendedActions,
    required this.reasons,
    required this.highlightSpans,
    required this.originalMessageInMemory,
    required this.spokenSummary,
    required this.createdAtLabel,
    this.isLocalDemo = false,
  });

  final String id;
  final RiskLevel riskLevel;
  final String scamCategory;
  final String headline;
  final String summary;
  final List<String> recommendedActions;
  final List<ScanReason> reasons;
  final List<HighlightSpan> highlightSpans;
  final String originalMessageInMemory;
  final String spokenSummary;
  final String createdAtLabel;
  final bool isLocalDemo;
}

/// Metadata-only summary row shown in History (never includes raw text).
final class ScanSummaryItem {
  const new({
    required this.id,
    required this.title,
    required this.inputTypeLabel,
    required this.dateLabel,
    required this.riskLevel,
    required this.fixtureKey,
  });

  final String id;
  final String title;
  final String inputTypeLabel;
  final String dateLabel;
  final RiskLevel riskLevel;
  final String fixtureKey;
}
