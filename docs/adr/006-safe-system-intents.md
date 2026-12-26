# ADR-006: Use `ACTION_DIAL` (`tel:1930`) and Android System Photo Picker

- **Status:** Accepted
- **Date:** 2026-12-26

## Context
Direct calling (`ACTION_CALL`) requires `CALL_PHONE`, and broad gallery reading requires `READ_MEDIA_IMAGES` / `READ_EXTERNAL_STORAGE` — both unnecessary under modern Android and scrutinized by Google Play.

## Decision
- Dial **1930** via `url_launcher` using `tel:1930` (`ACTION_DIAL`) so the system dialer opens for one-tap confirmation.
- Select screenshots via the **Android System Photo Picker** (`image_picker`). Request `CAMERA` only when the user explicitly taps "Take photo".

## Consequences
- Zero phone or gallery storage permissions in `AndroidManifest.xml`.
- Full alignment with Android 16 (`targetSdk = 36`) privacy requirements.
