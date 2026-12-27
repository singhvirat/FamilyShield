export type Language = 'en' | 'hi' | 'mr';

export type RiskLevel =
  | 'HIGH'
  | 'SUSPICIOUS'
  | 'UNCERTAIN'
  | 'NO_KNOWN_THREAT_DETECTED';

export type ReasonSeverity = 'high' | 'medium' | 'info';

export type InputType = 'message' | 'image_ocr' | 'url';

export type ScanStatus = 'completed' | 'partial_rules_only' | 'failed';

export type ScamCategory =
  | 'OTP_PIN_THEFT'
  | 'REMOTE_ACCESS_SCAM'
  | 'DIGITAL_ARREST'
  | 'KYC_PHISHING'
  | 'UPI_FRAUD'
  | 'CUSTOMER_CARE_SCAM'
  | 'UTILITY_SCAM'
  | 'COURIER_SCAM'
  | 'INVESTMENT_JOB_SCAM'
  | 'LOTTERY_SCAM'
  | 'MALICIOUS_URL'
  | 'SOCIAL_ENGINEERING'
  | 'NONE';

export const RISK_RANK: Readonly<Record<RiskLevel, number>> = {
  NO_KNOWN_THREAT_DETECTED: 0,
  UNCERTAIN: 1,
  SUSPICIOUS: 2,
  HIGH: 3,
};

export function maxRisk(a: RiskLevel, b: RiskLevel): RiskLevel {
  return RISK_RANK[a] >= RISK_RANK[b] ? a : b;
}

export interface ScanReason {
  readonly id: string;
  readonly code: string;
  readonly label: string;
  readonly severity: ReasonSeverity;
  readonly badgeNumber?: number;
}

/**
 * Ephemeral UTF-16 code-unit offsets referencing the client's in-memory text.
 * Never persisted to PostgreSQL or logs.
 */
export interface HighlightSpan {
  readonly start: number;
  readonly end: number;
  readonly reasonId: string;
  readonly severity: ReasonSeverity;
  readonly badgeNumber?: number;
}

export interface RedactionSignals {
  readonly hasOtpValue: boolean;
  readonly hasIndianMobile: boolean;
  readonly hasAccountOrCard: boolean;
  readonly hasUpiHandle: boolean;
  readonly hasEmail: boolean;
  readonly hasPanLike: boolean;
  readonly redactionCount: number;
}

export interface RedactionResult {
  readonly redactedText: string;
  readonly signals: RedactionSignals;
}

export interface RuleHit {
  readonly code: string;
  readonly category: ScamCategory;
  readonly riskFloor: RiskLevel;
  readonly severity: ReasonSeverity;
  readonly start: number;
  readonly end: number;
}

export interface RuleEngineResult {
  readonly rulesVersion: string;
  readonly riskFloor: RiskLevel;
  readonly primaryCategory: ScamCategory;
  readonly hits: readonly RuleHit[];
  readonly hasShortenedUrl: boolean;
  readonly hasProtectiveAdvisory: boolean;
}

export interface LlmAssessment {
  readonly riskLevel: RiskLevel;
  readonly scamCategory: ScamCategory;
  readonly confidence: number;
  readonly summary?: string;
  readonly reasonCodes: readonly string[];
  readonly modelName: string;
}

export interface ScanResultDto {
  readonly id: string;
  readonly inputType: InputType;
  readonly riskLevel: RiskLevel;
  readonly scamCategory: ScamCategory;
  readonly headline: string;
  readonly summary: string;
  readonly recommendedActions: readonly string[];
  readonly reasons: readonly ScanReason[];
  readonly highlightSpans: readonly HighlightSpan[];
  readonly spokenSummary: string;
  readonly language: Language;
  readonly status: ScanStatus;
  readonly engineVersion: string;
  readonly rulesVersion: string;
  readonly promptVersion: string;
  readonly createdAt: string;
  readonly disclaimer: string;
}
