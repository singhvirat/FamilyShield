import assert from 'node:assert/strict';
import { describe, it } from 'node:test';
import { RuleEngineService } from '../src/modules/detection/rule-engine.service.js';
import {
  isBlockedIp,
  SsrfGuardService,
} from '../src/modules/urls/ssrf-guard.service.js';

describe('SsrfGuardService', () => {
  it('blocks non-http schemes and embedded credentials', () => {
    const guard = new SsrfGuardService();
    assert.equal(guard.validateSyntax('javascript:alert(1)').allowed, false);
    assert.equal(guard.validateSyntax('file:///etc/passwd').allowed, false);
    assert.equal(guard.validateSyntax('https://user:pass@example.com').allowed, false);
    assert.equal(guard.validateSyntax('https://example.com/check').allowed, true);
  });

  it('blocks loopback, RFC1918, cloud metadata, and IPv4-mapped IPv6', () => {
    assert.equal(isBlockedIp('127.0.0.1'), true);
    assert.equal(isBlockedIp('10.0.0.5'), true);
    assert.equal(isBlockedIp('172.16.0.1'), true);
    assert.equal(isBlockedIp('192.168.1.1'), true);
    assert.equal(isBlockedIp('169.254.169.254'), true);
    assert.equal(isBlockedIp('::1'), true);
    assert.equal(isBlockedIp('fe80::1'), true);
    assert.equal(isBlockedIp('fc00::1'), true);
    assert.equal(isBlockedIp('::ffff:127.0.0.1'), true);
    assert.equal(isBlockedIp('::ffff:a9fe:a9fe'), true); // 169.254.169.254
    assert.equal(isBlockedIp('93.184.216.34'), false);
  });

  it('catches DNS rebinding returning private IP on lookup', async () => {
    const guard = new SsrfGuardService(async () => ['169.254.169.254']);
    const res = await guard.validateWithDns('https://evil-rebind.example/path');
    assert.equal(res.allowed, false);
    assert.equal(res.reason, 'BLOCKED_IP');
  });

  it('allows public DNS resolution', async () => {
    const guard = new SsrfGuardService(async () => ['93.184.216.34']);
    const res = await guard.validateWithDns('https://example.com/path');
    assert.equal(res.allowed, true);
    assert.equal(res.hostname, 'example.com');
  });
});

describe('Detection evaluation benchmark (EN / HI / MR / legitimate)', () => {
  const engine = new RuleEngineService();

  const scamCases = [
    { lang: 'en', text: 'Your SBI account will be blocked today. Update KYC at sbi-kyc-update.xyz' },
    { lang: 'en', text: 'Please share your OTP to cancel unauthorized debit' },
    { lang: 'en', text: 'Download AnyDesk APK for quick refund' },
    { lang: 'en', text: 'CBI officer: digital arrest warrant issued on your Aadhaar' },
    { lang: 'en', text: 'Electricity bill not updated, power disconnect tonight' },
    { lang: 'en', text: 'FedEx parcel seized at customs with illegal items' },
    { lang: 'en', text: 'Receive cashback Rs 5000 by scanning QR and entering UPI PIN' },
    { lang: 'en', text: 'Part time work from home! Earn ₹5,000 daily. Join Telegram task group' },
    { lang: 'hi', text: 'कृपया अपना ओटीपी बताएं नहीं तो खाता आज बंद हो जाएगा' },
    { lang: 'hi', text: 'घर बैठे कमाएं, रोज़ ₹5000 कमाएँ हमारे टेलीग्राम ग्रुप से जुड़ें' },
    { lang: 'hi', text: 'आपने KBC लॉटरी इनाम जीता है, तुरंत क्लेम करें' },
    { lang: 'mr', text: 'तुमचे खाते आज बंद होईल, केवायसी अपडेट करा sbi-kyc.xyz' },
    { lang: 'mr', text: 'तुमची वीज आज रात्री कापली जाईल' },
    { lang: 'mr', text: 'कृपया तुमचा ओटीपी सांगा' },
    { lang: 'mr', text: 'घरबसल्या काम! रोज ₹5,000 कमवा, Telegram ग्रुपला जॉईन व्हा' },
  ];

  const legitCases = [
    { lang: 'en', text: '482910 is your OTP for login. Do NOT share OTP with anyone.' },
    { lang: 'en', text: 'Rs 500 debited from A/c XX1234 via UPI Ref 4321.' },
    { lang: 'en', text: 'Dinner is ready, come home by 8 PM.' },
    { lang: 'hi', text: 'किसी को भी अपना OTP न बताएं। यह आपका बैंकिंग लॉगिन कोड है।' },
    { lang: 'hi', text: 'कल शाम को मिलते हैं, दवाइयाँ ले लेना।' },
    { lang: 'mr', text: 'कृपया तुमचा OTP कोणालाही सांगू नका.' },
    { lang: 'mr', text: 'आज संध्याकाळी 7 वाजता घरी येतोय.' },
  ];

  it('meets >= 95% scam recall and 0% high-risk false positives on eval set', () => {
    const caught = scamCases.filter((c) => {
      const r = engine.evaluate(c.text);
      return r.riskFloor === 'HIGH' || r.riskFloor === 'SUSPICIOUS';
    });
    const recall = caught.length / scamCases.length;
    assert.ok(recall >= 0.95, `Expected >=95% recall, got ${(recall * 100).toFixed(1)}%`);

    const falseHigh = legitCases.filter((c) => engine.evaluate(c.text).riskFloor === 'HIGH');
    assert.equal(falseHigh.length, 0, `Unexpected HIGH false positives: ${JSON.stringify(falseHigh)}`);
  });
});
