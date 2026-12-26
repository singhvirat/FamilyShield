# FamilyShield — Complete Pre-Development Analysis & UI/UX Spec

> **Status:** Complete analysis & design package — **no application code written yet.**  
> **Target folder (on approval):** `/Users/viratsingh/workspace/Android/FamilyShield` (leaves `BhasaMate` / HindiMate untouched).  
> **Companion Artifacts:**
> - [familyshield_architecture_blueprint.md](architecture-blueprint.md) — Architecture, DB schema, REST API, threat model & milestones.
> - [familyshield_ui_prototype.html](../design/prototype/index.html) — Clickable EN / HI / MR interactive prototype (with 100%–200% font scale preview & Read Aloud) for immediate review and 60+ testing.

---

## 1. Complete Screen Inventory & Navigation Map

```mermaid
flowchart TD
    Launch["App Launch"] --> FirstRun{"First run?"}
    FirstRun -->|Yes| Lang["S01: Choose Language\n(MR / HI / EN)"]
    Lang --> Consent["S02: Age (18+) & Privacy Notice\n(DPDP Consent)"]
    Consent --> Auth["S03: Phone + OTP Login\n(or Skip to Emergency 1930)"]
    FirstRun -->|No| Home["S04: Home\n(Bottom Nav: Home)"]

    Auth --> Home
    Auth -.->|Offline / Guest| Emerg["S11: Emergency Help 1930\n(Works offline & without login)"]

    Home --> Msg["S05: Check Message\n(Paste / Shared from WhatsApp)"]
    Home --> Img["S06: Screenshot Picker\n(System Photo Picker / Camera)"]
    Home --> Url["S07: Check Link (URL)\n(Never opens URL)"]
    Home --> Hist["S09: History\n(Bottom Nav: History)"]
    Home --> Fam["S10: Family\n(Bottom Nav: Family)"]
    Home --> Emerg
    Home --> Settings["S13: Settings & Account\n(Language, TTS, Privacy, Delete)"]

    Img --> OcrRev["S06b: Review OCR Text\n(Edit + Low-Confidence Warning)"]
    OcrRev --> Result["S08: Scan Result Screen\n(Verdict, Listen, 3 Steps,\nHighlighted Message, Alert/1930)"]
    Msg --> Result
    Url --> Result
    Hist --> HistDetail["S09b: Saved Summary Detail\n(No raw message stored)"]

    Result --> AlertSheet["S12: Alert My Family\n(Pick recipients + Consent toggle)"]
    Result --> FeedbackSheet["S14: Report Wrong/Harmful Result\n(POST /feedback)"]
    Result --> Emerg

    ShareIn["Android ACTION_SEND /\niOS Share Extension"] --> ShareRoute{"Text or Image?"}
    ShareRoute -->|Text| Msg
    ShareRoute -->|Image| OcrRev
```

### All-State Coverage Matrix (per Master Prompt §5.2)

Every screen explicitly implements: **Loading**, **Empty**, **Error**, **Offline**, and **Success** — with zero stack traces or silent failures.

| Screen | Loading | Empty | Error | Offline | Success |
|---|---|---|---|---|---|
| **S04 Home** | Skeleton cards (`<1s`) | First-time hint: *"Paste your first message to check"* | Inline retry card | Offline banner + History & `1930` active | Greeting, `Check for Scam`, `[Screenshot]`, `[Link]`, Family count, Recent checks, `1930` |
| **S05 Check Message** | *"Checking message carefully…"* (with cancel) | Guidance prompt + sample hint (no auto-scan) | Inline typed message + *"Treat carefully if unsure"* | *"Internet needed to check. Call 1930 if you lost money."* | Navigates to **S08 Result** |
| **S06 / S06b Screenshot OCR** | *"Reading text from photo on your phone…"* | *"No readable text found — try a clearer photo"* | Permission denied / unsupported image helper | OCR works **fully offline**; warns that analysis needs internet | Editable text box + quality banner if OCR confidence `< 0.70` |
| **S07 Check Link** | *"Checking link safety (we do NOT open it)…"* | Example format `https://...` | Invalid URL inline validation | Offline message (never says safe!) | Navigates to **S08 Result** |
| **S08 Result** | Shimmer verdict card (brief) | N/A | Fail-safe: shows `UNCERTAIN` + rule findings if LLM failed | N/A (reached only from completed/partial result) | Full verdict, Read Aloud, ≤3 steps, inline highlights, AI note, Report, Alert Family, Call 1930 |
| **S09 History** | List skeleton | Calm card: *"No checks yet"* + CTA to Home | Retry button | Reads encrypted local Drift cache seamlessly | Date, type icon+label, risk badge, category, short summary, delete 1 / all |
| **S10 Family** | Member skeleton | *"Add a trusted family member"* | Retry banner | Shows last cached status with *"Offline"* note | Group list, invite/accept/reject, leave/remove, role badge (no scan reading!) |
| **S11 Emergency 1930** | None (instant static) | N/A | Dialer unavailable fallback: displays `1930` in 36 sp to dial manually | **Always works offline & logged out** | `Call 1930`, `Open cybercrime.gov.in`, 4-step checklist, non-affiliation note |
| **S12 Alert My Family** | Sending state | *"No family members yet — add one"* | Retry with same `Idempotency-Key` | Queued error: *"Couldn't send — call them directly"* | Confirmation + note: *"No raw message was shared"* |
| **S13 Settings** | Profile fetch | N/A | Retry | Local language & TTS speed still work | Language, TTS speed, retention, notifications, consents, privacy, Delete Account |

---

## 2. Indian Scam Taxonomy & Deterministic Rule Engine Spec

The rule engine runs **first** (under 1 second, zero LLM dependency) and sets an **immutable risk floor**. Every rule produces structured `reasonId` + `highlightSpans` (`start`, `end`, `severity`) so the Result screen highlights the **exact words** that triggered the warning in English, Hindi, or Marathi.

### 2.1 Risk Levels (Exact Hierarchy)

1. `HIGH` (`#B3261E`, Octagon/Warning icon) — *Do not pay, click, or share OTP.*
2. `SUSPICIOUS` (`#B45309`, Caution Triangle icon) — *Check carefully before acting.*
3. `UNCERTAIN` (`#475569`, Question/Info icon) — *Could not verify — stay careful.*
4. `NO_KNOWN_THREAT_DETECTED` (`#475569`, Neutral Shield Check icon) — *No known warning signs found (NOT a guarantee of safety).*

### 2.2 Core Rule Catalog (v2026.12.1 — Initial Set)

| Rule Group | Category Enum | Key Signal Patterns (EN / HI / MR / Hinglish) | Floor Risk |
|---|---|---|---|
| **OTP / PIN / CVV Demand** | `OTP_PIN_THEFT` | `share otp`, `upi pin`, `enter pin`, `mpin`, `cvv`, `ओटीपी बताएं`, `पिन डालें`, `ओटीपी सांगा`, `पिन टाका` | `HIGH` |
| **Remote Access App** | `REMOTE_ACCESS_SCAM` | `anydesk`, `teamviewer`, `quicksupport`, `rustdesk`, `screen share`, `apk download`, `.apk` | `HIGH` |
| **Digital Arrest / Authority Impersonation** | `DIGITAL_ARREST` | `cbi`, `ed`, `cyber police`, `narcotics`, `supreme court`, `arrest warrant`, `video call`, `aadhaar misused`, `डिजिटल अरेस्ट`, `पुलिस केस`, `अटक वॉरंट` | `HIGH` |
| **Bank / KYC Suspension + Link** | `KYC_PHISHING` | (`kyc`, `pan card`, `account block`, `suspend`, `खाता बंद`, `केवायसी`, `खाते बंद`) **+** (`click`, `update`, URL, `लिंक`) | `HIGH` |
| **UPI Collect / Fake Cashback** | `UPI_FRAUD` | (`collect request`, `approve`, `receive money`, `cashback`, `refund`, `पैसे मिलेंगे`, `पैसे मिळतील`) **+** (`enter pin`, `scan qr`, `upi pin`) | `HIGH` |
| **Fake Customer Care** | `CUSTOMER_CARE_SCAM` | `helpline`, `customer care`, `refund officer` + personal 10-digit mobile number or unverified short link | `SUSPICIOUS` / `HIGH` |
| **Electricity / Utility Disconnect** | `UTILITY_SCAM` | `electricity`, `light bill`, `mseb`, `bescom`, `disconnected tonight`, `बिजली कट`, `वीज कट` + phone/link | `HIGH` |
| **Courier / Customs / FedEx** | `COURIER_SCAM` | `parcel held`, `customs`, `drugs found`, `illegal item`, `courier seized`, `पार्सल अडकले` | `HIGH` |
| **Job / Task / Investment** | `INVESTMENT_JOB_SCAM` | `part time job`, `daily earning`, `guaranteed return`, `double money`, `telegram group`, `like youtube`, `घर बैठे कमाएं`, `घरबसल्या पैसे` | `SUSPICIOUS` |
| **Lottery / Prize** | `LOTTERY_SCAM` | `won lottery`, `kbc`, `lucky draw`, `claim prize`, `processing fee`, `इनाम जीता`, `बक्षीस` | `SUSPICIOUS` / `HIGH` |
| **Urgency / Fear Pressure** | `SOCIAL_ENGINEERING` | `immediately`, `within 24 hours`, `today`, `tonight`, `final warning`, `तुरंत`, `आज ही`, `तातडीने`, `शेवटची सूचना` | Modifier (+1 weight; highlights span) |
| **Suspicious URL Heuristics** | `MALICIOUS_URL` | Raw IP host, punycode (`xn--`), lookalike brand spelling (`sbi-kyc-update.xyz`, `hdfcbank-verify.top`), risky TLD combinations, `@` in URL, shortened URLs (`bit.ly`, `tinyurl`, etc. → min `UNCERTAIN`) | `SUSPICIOUS` / `HIGH` (or `UNCERTAIN` for unexpanded shortener) |

### 2.3 False-Positive Guardrails (Equally Important!)

A real senior-friendly app **must not cry wolf** on genuine bank alerts or family chats. We explicitly test against:
- Genuine debit/credit alerts (e.g., *"Rs 500 debited from A/c XX1234 via UPI Ref 4321. If not you, call bank."* — **no link, no PIN ask, no personal mobile**).
- Genuine OTP messages (e.g., *"123456 is your OTP for login. Do NOT share with anyone."* — must distinguish **"Do NOT share OTP"** from **"Please share OTP"**!).
- Genuine government/utility receipts without urgency/personal phone/external suspicious link.
- Ordinary family WhatsApp messages (*"Kal dinner pe aa jana"*, *"Medicine lena mat bhoolna"*).

### 2.4 Pre-LLM PII Redaction Rules

Before any text leaves the server for the LLM provider, replace while **preserving character lengths or mapping spans cleanly back to the original text**:
- **OTP values:** 4–8 digit codes near `otp`/`code`/`ओटीपी` → `[OTP]`
- **Phone numbers:** Indian 10-digit (`+91` optional) → `[PHONE_N]` *(note: keep structure flag so rule engine still knows a personal mobile was present!)*
- **Account / Card / Aadhaar / PAN:** long digit runs (`\d{9,18}`), PAN pattern `[A-Z]{5}\d{4}[A-Z]` → `[ACCOUNT]`, `[CARD]`, `[ID]`
- **UPI handles & Emails:** `name@bank`, `user@domain` → `[UPI_ID]`, `[EMAIL]` *(preserve domain class for detection, e.g., `[BANK_UPI]` vs `[UNKNOWN_DOMAIN]`)*
- **Names (best-effort greeting strip):** keep sender claims like "SBI Bank" or "CBI Officer" which are needed for impersonation detection.

> **Important engineering detail for `highlightSpans`:** We run the deterministic **Rule Engine on the raw in-memory text (never logged/saved)** to compute exact UTF-16 `start`/`end` offsets against what the user sees on screen, while the **LLM only receives the redacted text** and returns conceptual `matched_phrases` (which the server safely maps to non-overlapping spans only when matched verbatim).

---

## 3. Multilingual Safety Copy Matrix (EN / HI / MR)

> [!NOTE]
> Draft copy below must be reviewed by **native Hindi and Marathi speakers** (especially senior readers) before public launch, per Master Prompt §6.

| Key | English (`en`) | Hindi (`hi`) | Marathi (`mr`) |
|---|---|---|---|
| **Home CTA** | Check for Scam | स्कैम की जाँच करें | स्कॅमची तपासणी करा |
| **Home CTA Sub** | Paste message or link | संदेश या लिंक पेस्ट करें | संदेश किंवा लिंक पेस्ट करा |
| **Emergency Banner** | Lost money? Call 1930 | पैसे चले गए? 1930 पर कॉल करें | पैसे गेले? 1930 वर कॉल करा |
| **Verdict: HIGH** | High risk: do not pay or click | उच्च जोखिम: पैसे न भेजें, लिंक न खोलें | उच्च धोका: पैसे पाठवू नका, लिंक उघडू नका |
| **Verdict: SUSPICIOUS** | Suspicious: check carefully before acting | संदिग्ध: पहले ध्यान से जाँचें | संशयास्पद: कोणतीही कृती करण्यापूर्वी तपासा |
| **Verdict: UNCERTAIN** | Could not verify: stay careful | पक्की जाँच नहीं हो सकी: सावधान रहें | खात्री करता आली नाही: काळजी घ्या |
| **Verdict: NONE** | No known threat found | कोई जाना-पहचाना खतरा नहीं मिला | कोणताही ओळखीचा धोका आढळला नाही |
| **Read Aloud** | Listen to this result | यह नतीजा सुनें | हा निकाल ऐका |
| **Stop Listening** | Stop | रोकें | थांबा |
| **Alert Family Btn** | Alert my family | परिवार को सूचना दें | कुटुंबाला कळवा |
| **Call 1930 Btn** | Call 1930 | 1930 पर कॉल करें | 1930 वर कॉल करा |
| **Report Result** | Report wrong or harmful result | गलत या नुकसानदेह नतीजे की रिपोर्ट करें | चुकीचा किंवा हानिकारक निकाल कळवा |
| **AI Disclaimer** | This check can make mistakes. It is not a guarantee. Always confirm with your bank. | यह जाँच गलत भी हो सकती है। यह गारंटी नहीं है। हमेशा अपने बैंक से पुष्टि करें। | ही तपासणी चुकू शकते. ही कोणतीही हमी नाही. नेहमी आपल्या बँकेशी खात्री करा. |
| **Non-Affiliation** | Independent safety app. Not affiliated with any government agency. | स्वतंत्र सुरक्षा ऐप। किसी सरकारी संस्था से जुड़ा नहीं है। | स्वतंत्र सुरक्षा अ‍ॅप. कोणत्याही सरकारी संस्थेशी संबंधित नाही. |
| **Recovery Warning** | Never share OTP or PIN with anyone promising to recover lost money. | पैसे वापस दिलाने के नाम पर किसी को भी OTP या PIN न दें। | पैसे परत मिळवून देण्याच्या नावाखाली कोणालाही OTP किंवा PIN देऊ नका. |
| **No Raw Text Saved** | For your privacy, we do not save your original message. | आपकी गोपनीयता के लिए हम आपका मूल संदेश सेव नहीं करते। | तुमच्या गोपनीयतेसाठी आम्ही तुमचा मूळ संदेश सेव्ह करत नाही. |

---

## 4. Detection Evaluation Plan & Release Thresholds

Before inviting beta users, build `docs/eval/dataset_v1.jsonl` (at least **450–600 curated cases** across EN, HI, MR, and Hinglish):

| Subset | Target Count | Goal |
|---|---|---|
| High-risk Indian scams (KYC, UPI, Digital Arrest, Utility, Courier, OTP, APK, Fake Care) | 200 | Measure recall on real threats |
| Suspicious (Job/task, investment, lottery, unknown prize) | 75 | Measure correct tiering |
| Legitimate bank alerts, genuine OTPs ("Do NOT share"), official bills/receipts | 125 | Keep false-positive panic low |
| Everyday family/personal messages (EN/HI/MR/Hinglish) | 75 | Prevent alert fatigue |
| Adversarial & edge cases (prompt injection, OCR typos, short URLs, mixed Devanagari+Latin) | 75 | Verify rule floor & fail-safe handling |

**Proposed Beta Release Gates (to approve):**
- Recall on `HIGH` scams (flagged `HIGH` or `SUSPICIOUS`): **≥ 95%** (ideally **0%** misclassified as `NO_KNOWN_THREAT_DETECTED`!).
- False positive rate on legitimate bank alerts/OTPs marked `HIGH`: **≤ 3%**.
- Prompt-injection bypass rate: **0%** against the rule floor.
- Per-language parity gap (HI/MR vs EN recall): **≤ 5 percentage points**.

---

## 5. Google Play Store & Launch Readiness Draft

### 5.1 Data Safety Form (Planned Declarations)

| Data Type | Collected? | Purpose | Ephemeral / Retained | Shared with 3rd Parties? |
|---|---|---|---|---|
| Phone number | Yes | Account OTP login, family invites | Retained until deletion | SMS OTP gateway (processor) |
| Name | Yes | Greeting, family display | Retained until deletion | Visible only to consenting family group |
| User message / OCR text | Processed transiently | Scam detection | **Not stored by default** | Redacted text sent to LLM provider (no training / DPA) |
| URL submitted | Processed transiently | Threat intel check | Metadata only | Google Web Risk API (URL check) |
| Scan summaries & risk level | Yes | User's history | Configurable (`7/30/90` days) | No |
| Device push token | Yes | Generic family alerts | Until logout/delete | Firebase Cloud Messaging |
| Crash/error logs | Minimal | Stability (PII-scrubbed) | Standard window | No message bodies, phones, or tokens |

### 5.2 Play Listing & Branding Rules
- **Icon:** Calm shield + subtle checkmark/family silhouette on Navy `#0B2545` — zero government emblems, Ashoka Chakra, tricolour ribbons, or police badges.
- **Title:** `FamilyShield: Check Scam Links` (clear, non-misleading, no "Govt", "Official", "1930 Official").
- **Short Description:** `Independent scam checker for families. Check messages, links & screenshots.`
- **Android Manifest Permissions Audit (MVP):**
  - `INTERNET`
  - `POST_NOTIFICATIONS` (Android 13+, runtime prompt only when user enables family alerts)
  - `CAMERA` (optional, requested **only** on "Take photo" tap)
  - **Explicitly ABSENT:** `READ_SMS`, `RECEIVE_SMS`, `READ_CALL_LOG`, `CALL_PHONE`, `READ_MEDIA_IMAGES`, `READ_EXTERNAL_STORAGE`, `QUERY_ALL_PACKAGES`, `SYSTEM_ALERT_WINDOW`, `BIND_ACCESSIBILITY_SERVICE`, `BIND_NOTIFICATION_LISTENER_SERVICE`.
- **Public Web Deletion URL:** Static page at `https://<your-domain>/delete-account` letting users request deletion via phone OTP/email without reinstalling the app.
- **Privacy Policy URL:** Public page covering DPDP Act 2023 notice, retention, redaction, third-party LLM/Web Risk processors, grievance officer contact, and non-affiliation statement.

---

## 6. Architecture Decision Records (ADRs to Create in Phase 0)

| ADR | Decision | Rationale |
|---|---|---|
| `ADR-001` | Material 3 calm UI, no Liquid Glass / blur | Legibility for seniors, low-end Android performance, stable Flutter support |
| `ADR-002` | Explicit Share/Paste only (no SMS/Call Log/Accessibility) | Full Google Play compliance + user privacy + zero restricted-permission review risk |
| `ADR-003` | Ephemeral `highlightSpans` instead of storing raw text | Enables highlighted scam explanations on Result screen without violating zero-retention privacy |
| `ADR-004` | Deterministic Rule Engine sets immutable risk floor | Prevents LLM hallucination & prompt injection from lowering a real threat |
| `ADR-005` | Bundled `Noto Sans` & `Noto Sans Devanagari` fonts | Consistent Hindi/Marathi glyph rendering offline across OEM Android devices |
| `ADR-006` | `ACTION_DIAL` (`tel:1930`) + System Photo Picker | Eliminates `CALL_PHONE` and `READ_MEDIA_IMAGES` permissions |
| `ADR-007` | On-device ML Kit OCR with mandatory review screen | Privacy-first, works offline, catches OCR errors on blurry screenshots |
| `ADR-008` | Phase 1.5 interactive usability gate with 60+ users | Validates comprehension of warnings before investing in backend & family features |

---

## 7. Ready-to-Use Usability Test Script (5–8 Adults Over 60)

Use [familyshield_ui_prototype.html](../design/prototype/index.html) (or the Phase 1 Flutter prototype) on a real phone! **Do not coach or hint.**

1. **First impression (Home):** *"What do you think this app does? If you got a strange WhatsApp message, where would you tap?"*
2. **Language switch:** *"Can you switch the app to your most comfortable language?"* (Watch if `अ / A` is noticed immediately.)
3. **High-risk result (KYC):** Show `HIGH` verdict. Ask:
   - *"In your own words, what is this screen telling you?"*
   - *"What would you do next?"*
   - *"Do you see which words looked suspicious? Why?"*
   - *"If you already paid money by mistake, what button would you tap?"*
4. **Neutral result (`No known threat`):** Show `NO_KNOWN_THREAT_DETECTED`. Ask:
   - *"Does this mean the message is 100% safe?"* (**Critical safety test!** If participants think it's 100% guaranteed safe, we strengthen the neutral wording.)
5. **Read Aloud (TTS):** Have them tap **Listen**. Ask: *"Is the voice speed comfortable? Was anything confusing?"*
6. **Large text:** Toggle **150% / 200% text size**. Watch for truncation, wrapping, or missed buttons.
7. **Alert Family privacy check:** Ask: *"If you tap 'Alert my family', do you think your son/daughter will see the whole message?"* (Verify expectations match our privacy rule.)

---

## 8. Final Decisions Needed Before We Scaffold `/Users/viratsingh/workspace/Android/FamilyShield`

Please confirm or tweak these 6 quick items and we can immediately start **Phase 0 / Phase 1**:
1. **Folder & Android/iOS Package ID:** `/Users/viratsingh/workspace/Android/FamilyShield` with package ID (e.g. `com.familyshield.app` or your preferred reverse-DNS)?
2. **Flutter SDK location:** Where is Flutter installed on your Mac (or should we note installing latest stable first)?
3. **Cloud & India region:** GCP `asia-south1` (Mumbai) or AWS `ap-south-1` (Mumbai)? Preferred LLM provider & SMS OTP provider (e.g. Gemini via Vertex AI + MSG91)?
4. **Independent Entity / Domain:** Do you have a domain/company name ready for the Privacy Policy & public Web Account Deletion URL?
5. **Monetisation:** Confirm MVP ships free (no payment SDK yet; emergency `1930` always free).
6. **Prototype review:** Click through [familyshield_ui_prototype.html](../design/prototype/index.html) and let me know any visual/wording tweaks before we build Phase 1 in Flutter!
