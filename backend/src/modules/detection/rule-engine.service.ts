import {
  maxRisk,
  type ReasonSeverity,
  type RiskLevel,
  type RuleEngineResult,
  type RuleHit,
  type ScamCategory,
} from './detection.types.js';

export const RULES_VERSION = '2026.12.1';

interface PatternRule {
  readonly code: string;
  readonly category: ScamCategory;
  readonly riskFloor: RiskLevel;
  readonly severity: ReasonSeverity;
  readonly regex: RegExp;
  readonly skipIfProtective?: boolean;
}

const SHORTENER_DOMAINS = [
  'bit.ly',
  'tinyurl.com',
  't.co',
  'goo.gl',
  'rb.gy',
  'cutt.ly',
  'is.gd',
  'shorturl.at',
  'tiny.cc',
];

const RISKY_TLDS = ['.xyz', '.top', '.buzz', '.click', '.tk', '.ml', '.ga', '.cf', '.gq', '.rest', '.cfd'];

const BANK_BRANDS = ['sbi', 'hdfc', 'icici', 'axis', 'kotak', 'pnb', 'bob', 'paytm', 'phonepe', 'gpay', 'upi', 'kyc', 'rbi', 'npci'];

/**
 * Genuine bank / OTP alerts explicitly warn users NOT to share OTP/PIN.
 * Used as a false-positive guardrail so normal bank SMS aren't labeled HIGH.
 */
const PROTECTIVE_PATTERNS: readonly RegExp[] = [
  /\bdo\s+not\s+share\b/i,
  /\bnever\s+share\b/i,
  /\bdon'?t\s+share\b/i,
  /किसी\s+को(?:\s+भी)?\s*(?:otp|ओटीपी|pin|पिन)\s*(?:न|मत|ना)\s*(?:दें|बताएं|बताएँ|साझा)/i,
  /(?:otp|ओटीपी|pin|पिन)\s*कोणालाही\s*(?:देऊ|सांगू)\s*नका/i,
];

/**
 * Unicode-safe rule catalog (EN / HI / MR / Hinglish).
 * Note: Avoids JS `\b` around Devanagari scripts where `\b` does not match.
 */
const RULES: readonly PatternRule[] = [
  {
    code: 'OTP_PIN_REQUEST',
    category: 'OTP_PIN_THEFT',
    riskFloor: 'HIGH',
    severity: 'high',
    skipIfProtective: true,
    regex:
      /(?:(?:share|send|tell|give|enter|provide)\s+(?:your\s+|the\s+)?(?:otp|upi\s*pin|mpin|cvv|atm\s*pin|pin))|(?:ओटीपी\s*(?:बताएं|बताएँ|भेजें|दें|साझा\s*करें))|(?:पिन\s*(?:डालें|बताएं|बताएँ|भेजें))|(?:ओटीपी\s*(?:सांगा|पाठवा|द्या))|(?:पिन\s*(?:टाका|सांगा|पाठवा))/gi,
  },
  {
    code: 'REMOTE_ACCESS_APP',
    category: 'REMOTE_ACCESS_SCAM',
    riskFloor: 'HIGH',
    severity: 'high',
    regex: /(?:anydesk|teamviewer|quicksupport|rustdesk|screen\s*share|\.apk\b|download\s+apk)/gi,
  },
  {
    code: 'DIGITAL_ARREST',
    category: 'DIGITAL_ARREST',
    riskFloor: 'HIGH',
    severity: 'high',
    regex:
      /(?:digital\s*arrest|arrest\s*warrant|cbi\s*(?:officer|case|notice)|ed\s*(?:notice|officer)|cyber\s*police|narcotics\s*(?:department|bureau)|supreme\s*court\s*(?:order|notice)|डिजिटल\s*अरेस्ट|अरेस्ट\s*वारंट|अटक\s*वॉरंट|पुलिस\s*केस|पोलिस\s*केस)/gi,
  },
  {
    code: 'ACCOUNT_THREAT_URGENCY',
    category: 'KYC_PHISHING',
    riskFloor: 'SUSPICIOUS',
    severity: 'high',
    regex:
      /(?:account\s+(?:will\s+be\s+|is\s+)?(?:blocked|suspended|frozen|closed)(?:\s+today|\s+within\s+\d+\s*hours?)?)|(?:blocked\s+today)|(?:suspended\s+today)|(?:खाता\s+(?:आज\s*)?(?:बंद|ब्लॉक)\s*(?:हो\s*जाएगा|किया\s*जाएगा))|(?:खाते\s+(?:आज\s*)?(?:बंद|ब्लॉक)\s*(?:होईल|केले\s*जाईल))/gi,
  },
  {
    code: 'KYC_DEMAND',
    category: 'KYC_PHISHING',
    riskFloor: 'SUSPICIOUS',
    severity: 'high',
    regex: /(?:update\s+(?:your\s+)?(?:kyc|pan\s*card)|complete\s+(?:your\s+)?kyc|kyc\s+(?:expired|pending|suspended)|केवायसी\s*अपडेट|केवाईसी\s*अपडेट)/gi,
  },
  {
    code: 'UPI_COLLECT_TRICK',
    category: 'UPI_FRAUD',
    riskFloor: 'HIGH',
    severity: 'high',
    regex:
      /(?:(?:receive|claim|get)\s+(?:money|cashback|refund|prize)[^\n]{0,40}(?:enter\s*pin|upi\s*pin|scan\s*qr|approve\s*(?:request|collect)))|(?:collect\s*request[^\n]{0,30}approve)|(?:qr\s*कोड\s*स्कैन\s*करके\s*पैसे\s*पाएं)|(?:qr\s*स्कॅन\s*करून\s*पैसे\s*मिळवा)/gi,
  },
  {
    code: 'UTILITY_DISCONNECT',
    category: 'UTILITY_SCAM',
    riskFloor: 'HIGH',
    severity: 'high',
    regex:
      /(?:electricity|power|light\s*bill|bescom|mseb|msedcl)[^\n]{0,40}(?:disconnect|cut\s+tonight|bill\s+not\s+updated)|(?:बिजली\s*(?:काट|कट)\s*दी\s*जाएगी)|(?:वीज[^\n]{0,30}(?:कापली|बंद\s*केली)\s*जाईल)/gi,
  },
  {
    code: 'COURIER_SEIZURE',
    category: 'COURIER_SCAM',
    riskFloor: 'HIGH',
    severity: 'high',
    regex:
      /(?:parcel|package|courier|fedex)[^\n]{0,45}(?:seized|customs|illegal|drugs|held\s+at)|(?:पार्सल\s*(?:अडकले|जब्त))/gi,
  },
  {
    code: 'JOB_TASK_BAIT',
    category: 'INVESTMENT_JOB_SCAM',
    riskFloor: 'SUSPICIOUS',
    severity: 'medium',
    regex:
      /(?:earn\s*[₹rs.]*\s*\d[\d,]*\s*(?:daily|per\s*day))|(?:part[\s-]?time\s*(?:job|work\s*from\s*home))|(?:guaranteed\s*return)|(?:double\s*(?:your\s*)?money)|(?:घर\s*बैठे\s*कमाएं|रोज़\s*[₹]?\d[\d,]*\s*कमाएँ)|(?:घरबसल्या\s*(?:काम|पैसे)|रोज\s*[₹]?\d[\d,]*\s*कमवा)/gi,
  },
  {
    code: 'TELEGRAM_TASK_GROUP',
    category: 'INVESTMENT_JOB_SCAM',
    riskFloor: 'SUSPICIOUS',
    severity: 'medium',
    regex: /(?:telegram\s*(?:task\s*)?group|join\s+our\s+telegram|टेलीग्राम\s*ग्रुप|telegram\s*ग्रुप(?:ला)?)/gi,
  },
  {
    code: 'LOTTERY_PRIZE',
    category: 'LOTTERY_SCAM',
    riskFloor: 'SUSPICIOUS',
    severity: 'medium',
    regex:
      /(?:won\s+(?:a\s+)?lottery|kbc\s*(?:winner|lottery|prize)|lucky\s*draw\s*winner|claim\s*your\s*prize|इनाम\s*जीता|बक्षीस\s*जिंकले)/gi,
  },
  {
    code: 'FAKE_CUSTOMER_CARE',
    category: 'CUSTOMER_CARE_SCAM',
    riskFloor: 'SUSPICIOUS',
    severity: 'medium',
    regex: /(?:customer\s*care\s*(?:executive|number|helpline)|refund\s*officer)[^\n]{0,30}(?:\+91[\s-]?)?[6-9]\d{9}/gi,
  },
  {
    code: 'URGENCY_PRESSURE',
    category: 'SOCIAL_ENGINEERING',
    riskFloor: 'UNCERTAIN',
    severity: 'medium',
    regex: /(?:immediately|within\s+\d+\s*hours?|final\s*warning|act\s*now|तुरंत|तातडीने|शेवटची\s*सूचना)/gi,
  },
];

const URL_REGEX = /(?:https?:\/\/)?(?:[a-z0-9-]+\.)+[a-z]{2,}(?:\/[^\s.,;)]*)?/gi;

export class RuleEngineService {
  evaluate(rawText: string): RuleEngineResult {
    const hasProtectiveAdvisory = PROTECTIVE_PATTERNS.some((p) => p.test(rawText));
    const hits: RuleHit[] = [];

    for (const rule of RULES) {
      if (rule.skipIfProtective && hasProtectiveAdvisory) continue;
      const re = new RegExp(rule.regex.source, rule.regex.flags);
      let match = re.exec(rawText);
      while (match !== null) {
        const text = match[0];
        if (text.length > 0) {
          hits.push({
            code: rule.code,
            category: rule.category,
            riskFloor: rule.riskFloor,
            severity: rule.severity,
            start: match.index,
            end: match.index + text.length,
          });
        }
        match = re.exec(rawText);
      }
    }

    const urlResult = this.evaluateUrls(rawText);
    hits.push(...urlResult.hits);

    // Deduplicate overlapping spans, preferring higher risk and longer spans.
    const resolvedHits = this.resolveOverlaps(hits);

    // Escalation rules (combos that elevate SUSPICIOUS -> HIGH).
    const codes = new Set(resolvedHits.map((h) => h.code));
    let riskFloor: RiskLevel = 'NO_KNOWN_THREAT_DETECTED';
    for (const h of resolvedHits) {
      riskFloor = maxRisk(riskFloor, h.riskFloor);
    }

    const hasAccountThreatOrKyc = codes.has('ACCOUNT_THREAT_URGENCY') || codes.has('KYC_DEMAND');
    const hasAnyUrlRisk = codes.has('SUSPICIOUS_URL') || codes.has('SHORTENED_URL');
    if (hasAccountThreatOrKyc && hasAnyUrlRisk) {
      riskFloor = maxRisk(riskFloor, 'HIGH');
    }
    if (codes.has('SHORTENED_URL')) {
      riskFloor = maxRisk(riskFloor, 'UNCERTAIN');
    }

    // Determine primary scam category by highest severity hit.
    const primaryCategory = this.pickPrimaryCategory(resolvedHits);

    return {
      rulesVersion: RULES_VERSION,
      riskFloor,
      primaryCategory,
      hits: resolvedHits,
      hasShortenedUrl: urlResult.hasShortenedUrl,
      hasProtectiveAdvisory,
    };
  }

  private evaluateUrls(rawText: string): { hits: RuleHit[]; hasShortenedUrl: boolean } {
    const hits: RuleHit[] = [];
    let hasShortenedUrl = false;
    const re = new RegExp(URL_REGEX.source, URL_REGEX.flags);
    let match = re.exec(rawText);

    while (match !== null) {
      const candidate = match[0];
      const lower = candidate.toLowerCase();
      // Ignore plain decimals/abbreviations like "Rs.500" or "Dr.Sharma" without TLD match.
      if (/^(?:rs|dr|mr|mrs|ms)\./i.test(lower)) {
        match = re.exec(rawText);
        continue;
      }
      const host = lower.replace(/^https?:\/\//, '').split('/')[0] ?? '';

      if (SHORTENER_DOMAINS.some((d) => host === d || host.endsWith(`.${d}`))) {
        hasShortenedUrl = true;
        hits.push({
          code: 'SHORTENED_URL',
          category: 'MALICIOUS_URL',
          riskFloor: 'UNCERTAIN',
          severity: 'medium',
          start: match.index,
          end: match.index + candidate.length,
        });
      } else {
        const isRawIp = /^\d{1,3}(?:\.\d{1,3}){3}(?::\d+)?$/.test(host);
        const isPunycode = host.includes('xn--');
        const hasRiskyTld = RISKY_TLDS.some((tld) => host.endsWith(tld));
        const hasBrandLookalike =
          BANK_BRANDS.some((b) => host.includes(b)) &&
          (host.includes('-') || hasRiskyTld) &&
          !this.isOfficialBankDomain(host);
        const hasAtTrick = candidate.includes('@');

        if (isRawIp || isPunycode || hasBrandLookalike || hasAtTrick || hasRiskyTld) {
          hits.push({
            code: 'SUSPICIOUS_URL',
            category: 'MALICIOUS_URL',
            riskFloor: hasBrandLookalike || isRawIp || isPunycode ? 'HIGH' : 'SUSPICIOUS',
            severity: 'high',
            start: match.index,
            end: match.index + candidate.length,
          });
        }
      }

      match = re.exec(rawText);
    }

    return { hits, hasShortenedUrl };
  }

  private isOfficialBankDomain(host: string): boolean {
    const allowed = [
      'onlinesbi.sbi',
      'sbi.co.in',
      'hdfcbank.com',
      'icicibank.com',
      'axisbank.com',
      'kotak.com',
      'pnbindia.in',
      'bankofbaroda.in',
      'npci.org.in',
      'rbi.org.in',
      'cybercrime.gov.in',
    ];
    return allowed.some((d) => host === d || host.endsWith(`.${d}`));
  }

  private resolveOverlaps(hits: readonly RuleHit[]): RuleHit[] {
    const rankRisk = (r: RiskLevel): number =>
      r === 'HIGH' ? 3 : r === 'SUSPICIOUS' ? 2 : r === 'UNCERTAIN' ? 1 : 0;

    const sorted = [...hits].sort((a, b) => {
      const riskDiff = rankRisk(b.riskFloor) - rankRisk(a.riskFloor);
      if (riskDiff !== 0) return riskDiff;
      const lenDiff = (b.end - b.start) - (a.end - a.start);
      if (lenDiff !== 0) return lenDiff;
      return a.start - b.start;
    });

    const chosen: RuleHit[] = [];
    for (const h of sorted) {
      const overlaps = chosen.some((c) => h.start < c.end && h.end > c.start);
      if (!overlaps) chosen.push(h);
    }
    return chosen.sort((a, b) => a.start - b.start);
  }

  private pickPrimaryCategory(hits: readonly RuleHit[]): ScamCategory {
    if (hits.length === 0) return 'NONE';
    const priority: readonly ScamCategory[] = [
      'OTP_PIN_THEFT',
      'REMOTE_ACCESS_SCAM',
      'DIGITAL_ARREST',
      'UPI_FRAUD',
      'KYC_PHISHING',
      'UTILITY_SCAM',
      'COURIER_SCAM',
      'CUSTOMER_CARE_SCAM',
      'INVESTMENT_JOB_SCAM',
      'LOTTERY_SCAM',
      'MALICIOUS_URL',
      'SOCIAL_ENGINEERING',
      'NONE',
    ];
    const present = new Set(hits.map((h) => h.category));
    return priority.find((c) => present.has(c)) ?? 'NONE';
  }
}
