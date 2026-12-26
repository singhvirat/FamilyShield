# ADR-005: Bundle `Noto Sans` and `Noto Sans Devanagari` Fonts

- **Status:** Accepted
- **Date:** 2026-12-26

## Context
System Devanagari rendering varies widely across OEM Android skins, and runtime font fetching adds latency and breaks offline emergency screens.

## Decision
Bundle `Noto Sans` and `Noto Sans Devanagari` TTF assets directly inside the app (`assets/fonts/`) with `1.5` body line-height to accommodate Hindi and Marathi matras cleanly.

## Consequences
- Consistent, crisp English/Hindi/Marathi glyphs offline and on cold start.
- Modest APK/IPA size increase (~1–2 MB subsetted).
