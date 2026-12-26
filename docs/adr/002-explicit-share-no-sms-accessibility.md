# ADR-002: Explicit Share/Paste Only (No SMS, Call Log, or Accessibility Permissions)

- **Status:** Accepted
- **Date:** 2026-12-26

## Context
Google Play heavily restricts `READ_SMS`, `RECEIVE_SMS`, `READ_CALL_LOG`, `BIND_ACCESSIBILITY_SERVICE`, `BIND_NOTIFICATION_LISTENER_SERVICE`, `QUERY_ALL_PACKAGES`, and `SYSTEM_ALERT_WINDOW`. Anti-smishing exceptions require an established industry track record and frequent policy reviews that can suspend new apps.

## Decision
Analyze **only** content explicitly pasted, shared via OS share sheets (Android `ACTION_SEND` / iOS Share Extension with App Group), or selected via Photo Picker/Camera. Request **zero** SMS, Call Log, Accessibility, or Notification Listener permissions.

## Consequences
- Eliminates Google Play restricted-permission rejection risk.
- Aligns strictly with privacy-by-design and India's DPDP Act 2023.
- Slight friction (user taps Share → FamilyShield), mitigated by clear UX and fast cold start.
