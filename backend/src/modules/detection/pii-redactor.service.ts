import type { RedactionResult } from './detection.types.js';

/**
 * Strips personally identifiable information (OTPs, phone numbers, bank/card
 * numbers, Aadhaar-like numbers, PAN, UPI handles, emails) BEFORE text is sent
 * to any external LLM provider, while keeping boolean detection signals intact.
 */
export class PiiRedactorService {
  redact(rawText: string): RedactionResult {
    let text = rawText;
    let redactionCount = 0;

    let hasOtpValue = false;
    let hasIndianMobile = false;
    let hasAccountOrCard = false;
    let hasUpiHandle = false;
    let hasEmail = false;
    let hasPanLike = false;

    // 1. OTP codes near OTP/code keywords (4-8 digits).
    text = text.replace(
      /(?<!\d)(\d{4,8})(?!\d)(?=[^\n]{0,24}(?:otp|one[\s-]?time|code|ओटीपी|पिन))|((?:otp|one[\s-]?time(?:\s+password)?|ओटीपी)\s*(?:is|है|आहे|:|-)?\s*)(\d{4,8})(?!\d)/gi,
      (match, before: string | undefined, prefix: string | undefined, after: string | undefined) => {
        hasOtpValue = true;
        redactionCount += 1;
        if (before !== undefined) return '[OTP]';
        if (prefix !== undefined && after !== undefined) return `${prefix}[OTP]`;
        return match;
      },
    );

    // 2. Emails (before UPI handles so user@gmail.com isn't mislabeled as UPI).
    text = text.replace(
      /[a-zA-Z0-9._%+-]+@[a-zA-Z0-9.-]+\.[a-zA-Z]{2,}/g,
      () => {
        hasEmail = true;
        redactionCount += 1;
        return '[EMAIL]';
      },
    );

    // 3. UPI handles (e.g., name@okaxis, 9876543210@ybl).
    text = text.replace(
      /\b[a-zA-Z0-9._-]{2,}@[a-zA-Z]{2,20}\b/g,
      () => {
        hasUpiHandle = true;
        redactionCount += 1;
        return '[UPI_ID]';
      },
    );

    // 4. PAN numbers (ABCDE1234F).
    text = text.replace(/\b[A-Z]{5}\d{4}[A-Z]\b/gi, () => {
      hasPanLike = true;
      redactionCount += 1;
      return '[PAN]';
    });

    // 5. Indian mobile numbers (+91 optional, 10 digits starting 6-9).
    text = text.replace(/(?:\+91[\s-]?|(?<!\d)91[\s-])?(?<!\d)[6-9]\d{4}[\s-]?\d{5}(?!\d)/g, () => {
      hasIndianMobile = true;
      redactionCount += 1;
      return '[PHONE]';
    });

    // 6. Account / card / Aadhaar-like long numeric sequences (9-18 digits, allowing spaces/dashes).
    text = text.replace(/(?<!\d)\d(?:[\s-]?\d){8,17}(?!\d)/g, () => {
      hasAccountOrCard = true;
      redactionCount += 1;
      return '[ACCOUNT_OR_ID]';
    });

    return {
      redactedText: text,
      signals: {
        hasOtpValue,
        hasIndianMobile,
        hasAccountOrCard,
        hasUpiHandle,
        hasEmail,
        hasPanLike,
        redactionCount,
      },
    };
  }
}
