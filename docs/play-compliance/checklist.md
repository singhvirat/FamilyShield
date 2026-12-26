# Google Play Policy Compliance Checklist

Review and sign off every item before uploading to Google Play Console (Internal / Closed / Production).

## 1. Permissions & Manifest Audit
- [ ] `targetSdk = 36` and `compileSdk = 36` (Android 16)
- [ ] Present only where needed: `INTERNET`, `POST_NOTIFICATIONS` (runtime, when enabling alerts), `CAMERA` (optional, only on "Take photo")
- [ ] **ABSENT:** `READ_SMS`, `RECEIVE_SMS`, `SEND_SMS`, `READ_CALL_LOG`, `CALL_PHONE`, `READ_MEDIA_IMAGES`, `READ_EXTERNAL_STORAGE`, `QUERY_ALL_PACKAGES`, `SYSTEM_ALERT_WINDOW`, `BIND_ACCESSIBILITY_SERVICE`, `BIND_NOTIFICATION_LISTENER_SERVICE`
- [ ] `1930` uses `ACTION_DIAL` (`tel:1930`), never `ACTION_CALL`
- [ ] Screenshots use **Android System Photo Picker** (`image_picker`)
- [ ] Explicit user sharing uses `ACTION_SEND` (text/image)

## 2. Branding, Impersonation & Misleading Claims
- [ ] App icon & name contain **zero** national emblems, Ashoka Chakra, tricolour seals, police badges, or words like "Official" / "Govt"
- [ ] Independent non-affiliation notice visible in onboarding, Home, Emergency Help, and Play listing
- [ ] Never claim *"100% safe"*, *"guaranteed protection"*, or *"we recover lost money"*
- [ ] `cybercrime.gov.in` opens in the external browser (never impersonated inside a WebView)

## 3. Generative AI Content Policy
- [ ] Prominent in-app **"Report wrong or harmful result"** button on every Result screen (`POST /api/v1/feedback`)
- [ ] Clear disclaimer that automated checks can make mistakes
- [ ] LLM runs server-side with schema validation and zero tools

## 4. User Data, Data Safety & Account Deletion
- [ ] Accurate **Data Safety** form matching actual collection (phone, name, transient message/URL processing, summary metadata, push token)
- [ ] Pre-scan disclosure explains how text is analyzed (including PII redaction before LLM)
- [ ] **In-app** `Settings → Delete Account` (`DELETE /api/v1/account`)
- [ ] **Public Web Account Deletion URL** live & accessible without logging into the app (declared in Play Console)
- [ ] Public **Privacy Policy URL** covering DPDP Act 2023, retention, processors, grievance officer, and non-affiliation

## 5. Target Audience & Accessibility
- [ ] Declared **18+ adults only** (with onboarding confirmation)
- [ ] WCAG 2.2 AA contrast verified, `≥56 dp` primary actions, 200% text scaling, TalkBack verified
- [ ] Native Hindi and Marathi speakers reviewed all safety & verdict copy
