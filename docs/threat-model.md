# Threat Model — FamilyShield

Standards: **OWASP MASVS v2**, **OWASP API Security Top 10**, and **India DPDP Act 2023 / DPDP Rules 2025**.

## Assets to Protect
1. User identity & session tokens (`users`, `refresh_tokens`, `otp_challenges`).
2. Ephemeral scanned message/URL/OCR content (potentially containing OTPs, bank account numbers, phone numbers, family conversations).
3. Family graph & consent records (`families`, `family_members`, `consent_records`).
4. Integrity of risk verdicts (preventing false *"No known threat"* results on real scams).
5. Server-side LLM & Google Web Risk API credentials.

## Trust Boundaries
- **User device ↔ Backend API:** TLS 1.2+, JWT bearer auth, `Idempotency-Key`, strict DTO validation.
- **Third-party message / URL ↔ Backend Detection Engine:** Strictly untrusted input.
- **Backend ↔ LLM Provider:** PII-redacted text only, zero tools, schema-validated JSON output.
- **Backend ↔ Arbitrary Target URL (URL scanner):** Isolated egress-restricted worker with per-hop IP validation.
- **Family Admin ↔ Family Member:** Admins can view membership only, **never** member scans.

## Threat Matrix & Mitigations

| ID | Threat | Framework | Mitigation | Verification |
| --- | --- | --- | --- | --- |
| T1 | Prompt injection downgrades scam to safe | LLM / Safety | Delimited untrusted input, zero tools, strict JSON schema, **immutable rule-engine risk floor** | Adversarial eval suite (`0%` floor bypass) |
| T2 | SSRF / DNS rebinding via URL scanner | API7 / SSRF | Only `http`/`https`, block RFC1918/loopback/link-local/metadata/IPv6-mapped IPs, re-validate resolved IP at every redirect (max 3), 3 s timeout, 64 KB cap | SSRF unit & integration tests |
| T3 | PII leaked to LLM or logs | Privacy / DPDP | Pre-LLM redactor (`[OTP]`, `[PHONE_N]`, `[ACCOUNT]`, `[CARD]`, `[ID]`, `[UPI_ID]`, `[EMAIL]`); global log scrubber strips bodies, phones & tokens | Unit tests + log inspection |
| T4 | Cross-user data access (BOLA) | API1 | Every query scoped by `req.user.id`; return `404` on non-owner; zero member-scan endpoints for admins | API cross-user tests |
| T5 | OTP brute force & user enumeration | API2 / API4 | Argon2id/HMAC hashed OTP, 5-min TTL, max 5 attempts, per-phone & per-IP Redis rate limits, constant-time responses | Integration tests |
| T6 | Stolen refresh token replay | MASVS-AUTH | Rotating refresh tokens with token-family reuse detection (revokes whole chain); stored only in Keystore/Keychain | Auth rotation tests |
| T7 | Lock-screen exposure on shared family phone | Privacy | Generic FCM/APNs text only (*"Family safety alert: please check in with your family member."*). Details load only post-auth | Device push test |
| T8 | OCR misread hiding malicious URL | Safety | On-device ML Kit OCR + mandatory editable review screen + low-confidence warning banner | Widget & device tests |
| T9 | False-negative user harm | Safety | Banned green "safe" UI, neutral Slate *"No known threat found"*, AI disclaimer, `Call 1930` always accessible | 60+ usability test + eval gates |
| T10 | Reverse-engineered APK secret theft | MASVS-RESILIENCE | Zero LLM/Web Risk keys in mobile app; obfuscated release builds (`--obfuscate --split-debug-info`) | Release artifact check |
| T11 | Non-compliant DPDP processing | Regulatory | Versioned notice & consent log, withdrawable consent, automated retention purge, `DELETE /account` + public web URL, breach playbook | Pre-launch legal review |
