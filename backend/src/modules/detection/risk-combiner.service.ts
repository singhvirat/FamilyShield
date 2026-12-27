import { randomUUID } from 'node:crypto';
import {
  maxRisk,
  type HighlightSpan,
  type InputType,
  type Language,
  type LlmAssessment,
  type RiskLevel,
  type RuleEngineResult,
  type ScanReason,
  type ScanResultDto,
  type ScanStatus,
} from './detection.types.js';
import { PROMPT_VERSION } from './llm-gateway.service.js';
import {
  DISCLAIMER_COPY,
  defaultSummaryFor,
  REASON_COPY,
  RECOMMENDED_ACTIONS,
  VERDICT_HEADLINES,
} from './localized-copy.js';

export const ENGINE_VERSION = '1.0.0';

/**
 * Combines deterministic rule findings with optional LLM assessment.
 * Safety invariant: LLM can RAISE risk, NEVER lower the rule floor.
 * Fail-safe: if LLM was expected and failed, never return NO_KNOWN_THREAT_DETECTED.
 */
export class RiskCombinerService {
  combine(params: {
    readonly inputType: InputType;
    readonly language: Language;
    readonly rules: RuleEngineResult;
    readonly llm: LlmAssessment | null;
    readonly llmAttempted: boolean;
  }): ScanResultDto {
    const { inputType, language, rules, llm, llmAttempted } = params;

    let finalRisk: RiskLevel = rules.riskFloor;
    if (llm !== null) {
      finalRisk = maxRisk(finalRisk, llm.riskLevel);
    } else if (llmAttempted && finalRisk === 'NO_KNOWN_THREAT_DETECTED') {
      // Fail-safe degradation when LLM fails and no rule fired.
      finalRisk = 'UNCERTAIN';
    }

    const status: ScanStatus =
      llm !== null ? 'completed' : llmAttempted ? 'partial_rules_only' : 'completed';

    const scamCategory =
      rules.primaryCategory !== 'NONE'
        ? rules.primaryCategory
        : llm?.scamCategory ?? 'NONE';

    // Build deduplicated reasons & exact ephemeral highlight spans linked by badge number.
    const reasons: ScanReason[] = [];
    const highlightSpans: HighlightSpan[] = [];
    const codeToReason = new Map<string, ScanReason>();
    let nextBadge = 1;

    for (const hit of rules.hits) {
      let reason = codeToReason.get(hit.code);
      if (reason === undefined) {
        const badge = nextBadge;
        nextBadge += 1;
        const copy = REASON_COPY[hit.code]?.[language] ?? hit.code;
        reason = {
          id: `r${badge}`,
          code: hit.code,
          label: copy,
          severity: hit.severity,
          badgeNumber: badge,
        };
        codeToReason.set(hit.code, reason);
        reasons.push(reason);
      }

      highlightSpans.push({
        start: hit.start,
        end: hit.end,
        reasonId: reason.id,
        severity: hit.severity,
        ...(reason.badgeNumber !== undefined ? { badgeNumber: reason.badgeNumber } : {}),
      });
    }

    if (reasons.length === 0) {
      reasons.push({
        id: 'r0',
        code: finalRisk === 'UNCERTAIN' ? 'INSUFFICIENT_SIGNAL' : 'NO_KNOWN_SIGNAL',
        label:
          finalRisk === 'UNCERTAIN'
            ? {
                en: 'Could not complete full verification right now — treat carefully.',
                hi: 'अभी पूरी जाँच नहीं हो सकी — सावधानी रखें।',
                mr: 'आत्ता पूर्ण तपासणी होऊ शकली नाही — काळजी घ्या.',
              }[language]
            : {
                en: 'No suspicious link, OTP request, or urgent threat detected.',
                hi: 'कोई भुगतान लिंक, OTP माँग या डराने वाली धमकी नहीं मिली।',
                mr: 'कोणतीही पेमेंट लिंक, OTP मागणी किंवा धमकी आढळली नाही.',
              }[language],
        severity: 'info',
      });
    }

    const headline = VERDICT_HEADLINES[finalRisk][language];
    const summary =
      llm?.summary !== undefined && llm.summary.trim().length > 0 && finalRisk !== 'NO_KNOWN_THREAT_DETECTED'
        ? llm.summary.trim()
        : defaultSummaryFor(finalRisk, scamCategory, language);
    const recommendedActions = RECOMMENDED_ACTIONS[finalRisk][language].slice(0, 3);
    const spokenSummary = `${headline}. ${summary} ${recommendedActions
      .map((s, idx) => `${idx + 1}: ${s}`)
      .join(' ')}`;

    return {
      id: randomUUID(),
      inputType,
      riskLevel: finalRisk,
      scamCategory,
      headline,
      summary,
      recommendedActions,
      reasons,
      highlightSpans,
      spokenSummary,
      language,
      status,
      engineVersion: ENGINE_VERSION,
      rulesVersion: rules.rulesVersion,
      promptVersion: PROMPT_VERSION,
      createdAt: new Date().toISOString(),
      disclaimer: DISCLAIMER_COPY[language],
    };
  }
}
