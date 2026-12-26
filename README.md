# FamilyShield

> **"Check before you click. Think before you pay. Protect your family."**

**FamilyShield** is a privacy-first, senior-friendly Flutter fraud detection and family protection app designed for Indian families (English, Hindi, Marathi). It checks suspicious WhatsApp/SMS messages, links, and screenshots without requesting restricted SMS, Call Log, or Accessibility permissions—built to comply with Google Play policies and India's DPDP Act 2023.

> **Status:** Pre-development — architecture, Google Play policy compliance analysis, and modern Material 3 interactive UI prototype complete. Application code begins in Phase 1.

> **Independent App Notice:** FamilyShield is an independent safety tool and is **not** affiliated with any government agency or cybercrime portal. Emergency guidance links directly to India's official **1930** helpline (`ACTION_DIAL`) and `https://www.cybercrime.gov.in/`.

---

## Interactive Prototype

Open [`design/prototype/index.html`](design/prototype/index.html) directly in any browser (zero external dependencies—ready for GitHub Pages) to test:
- All key screens (**Welcome**, **Home**, **Check Message**, **OCR Review**, **Check Link**, **Result**, **History**, **Family**, **Emergency 1930**)
- Instant **English / हिन्दी / मराठी** language switching (`अ / A`)
- All 4 risk verdicts (`HIGH`, `SUSPICIOUS`, `UNCERTAIN`, `NO_KNOWN_THREAT_DETECTED`)
- **Read Aloud** speech preview & **100%–140%** live text-scale preview

---

## Prototype Screenshots (Modern Material 3 — Senior-First)

Designed with **calm layered surfaces**, **high-contrast typography (`Noto Sans` / `Noto Sans Devanagari`)**, **`≥56dp` main buttons**, **icons always paired with labels**, **no Liquid Glass blur**, and **no green "safe" verdicts**.

| Welcome & Language | Home (English) | Home (Hindi) |
| :---: | :---: | :---: |
| <img src="design/screenshots/01-welcome-language.png" width="240" alt="Welcome & Language Screen" /> | <img src="design/screenshots/02-home-en.png" width="240" alt="Home Screen English" /> | <img src="design/screenshots/03-home-hi.png" width="240" alt="Home Screen Hindi" /> |

| Result: High Risk (EN) | Result: Suspicious (MR) | Result: No Known Threat (Slate) |
| :---: | :---: | :---: |
| <img src="design/screenshots/04-result-high-en.png" width="240" alt="High Risk Result Screen" /> | <img src="design/screenshots/05-result-suspicious-mr.png" width="240" alt="Suspicious Result Screen Marathi" /> | <img src="design/screenshots/06-result-neutral-en.png" width="240" alt="No Known Threat Result Screen" /> |

| History | Family Circle | Emergency Help (Offline 1930) |
| :---: | :---: | :---: |
| <img src="design/screenshots/07-history.png" width="240" alt="History Screen" /> | <img src="design/screenshots/08-family.png" width="240" alt="Family Circle Screen" /> | <img src="design/screenshots/09-emergency-1930.png" width="240" alt="Emergency 1930 Screen" /> |

---

## Design Tokens

| Element | Hex | Contrast / Notes |
| --- | --- | --- |
| Primary Navy | `#0B2545` | **14.7:1** on `#F8FAFC` (AAA) |
| Background | `#F8FAFC` / `#F4F6FA` | Calm off-white canvas |
| High Risk | `#B3261E` | **6.1:1** on `#FFFFFF` (AA+) |
| Suspicious | `#B45309` | **4.9:1** on `#FFFFFF` (AA) |
| Uncertain / No Known Threat | `#475569` | **7.1:1** on `#FFFFFF` (never green "safe") |
| Fonts | `Noto Sans` & `Noto Sans Devanagari` | Body `18 sp`, headings `24–28 sp` |
| Touch targets | `≥56 dp` main actions | Icons always paired with text labels |

---

## Google Play Policy Highlights

- **Zero restricted permissions:** No `READ_SMS`, `RECEIVE_SMS`, `READ_CALL_LOG`, `BIND_ACCESSIBILITY_SERVICE`, `BIND_NOTIFICATION_LISTENER_SERVICE`, `QUERY_ALL_PACKAGES`, or `SYSTEM_ALERT_WINDOW`.
- **Safe system intents:** Android `ACTION_SEND` / iOS Share Extension for explicit user sharing, System Photo Picker for screenshots, and `ACTION_DIAL` (`tel:1930`) with no `CALL_PHONE` permission.
- **Privacy & AI compliance:** Pre-LLM PII redaction, deterministic rule-engine risk floor (LLM can raise risk, never lower it), no raw message retention by default, in-app **"Report wrong or harmful result"** button, and both in-app + web account deletion paths.

---

## Documentation

- [`docs/architecture-blueprint.md`](docs/architecture-blueprint.md) — System architecture, module boundaries, folder layout, PostgreSQL/Drift schema, REST API contracts, threat model, Play Store policy matrix & phased milestones.
- [`docs/complete-analysis.md`](docs/complete-analysis.md) — Complete screen inventory, state matrices, Indian scam rule catalog, EN/HI/MR safety copy matrix, evaluation dataset gates, Data Safety draft, ADRs & 60+ usability test script.
- [`docs/adr/`](docs/adr/README.md) — Architecture Decision Records (`ADR-001` through `ADR-008`).
- [`docs/api/openapi.yaml`](docs/api/openapi.yaml) — OpenAPI 3.1 REST API contract (`/api/v1`).
- [`docs/threat-model.md`](docs/threat-model.md) — OWASP MASVS, API Top 10, LLM prompt injection, SSRF & DPDP threat model.
- [`docs/play-compliance/checklist.md`](docs/play-compliance/checklist.md) — Google Play pre-launch compliance checklist.

---

## Planned Stack

- **Mobile:** Flutter (Dart), Riverpod, `go_router`, Dio, `freezed`, Drift (SQLCipher), `flutter_secure_storage`, `google_mlkit_text_recognition` (Latin + Devanagari), `flutter_tts`, `firebase_messaging`, `flutter_localizations` (EN/HI/MR)
- **Backend:** Node.js, TypeScript, NestJS, PostgreSQL, Prisma, Redis, Google Web Risk, provider-neutral LLM gateway
- **Target API:** Android 16 (`targetSdk = 36`), iOS Share Extension + App Group

---

## Roadmap

1. **Phase 0:** Finalize decisions (package ID, cloud region, LLM/SMS provider, domain) & ADRs
2. **Phase 1:** Flutter shell, design system, EN/HI/MR localisation, TTS, Share PoC
3. **Phase 1.5:** Usability test on Home + Result screens with adults over 60
4. **Phase 2:** Auth, PII redactor, Rule Engine (`highlightSpans`), LLM gateway, Result & feedback
5. **Phase 3:** SSRF-safe URL scanner + Web Risk, on-device OCR review, encrypted History
6. **Phase 4:** Family groups, explicit consent invites, generic lock-screen alerts
7. **Phase 5:** Security audit, eval report, Play Console Data Safety & closed beta (Practice Mode follows)
