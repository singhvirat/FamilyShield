# ADR-001: Calm Material 3 UI without Liquid Glass or Heavy Blur

- **Status:** Accepted
- **Date:** 2026-12-26

## Context
FamilyShield targets Indian families and senior citizens on both modern and budget Android phones. Experimental Liquid Glass / translucent blur effects reduce text contrast for older eyes, increase GPU frame drops on low-end devices, and lack official stable Flutter support.

## Decision
Use stable **Flutter Material 3** with restrained Expressive touches: layered crisp surfaces (`#FFFFFF` on `#F4F6FA` / `#F8FAFC`), generous rounded corners (`24–28 dp`), bold high-contrast typography (`Noto Sans` / `Noto Sans Devanagari`), `≥56 dp` primary buttons, and zero backdrop blur or translucency. Never use green "safe" styling on scan results.

## Consequences
- Strong WCAG 2.2 AA/AAA legibility (`14.7:1` navy on off-white).
- Smooth scrolling and `<3 s` cold start on budget Android devices.
- Uses standard, long-term maintained Flutter widgets.
