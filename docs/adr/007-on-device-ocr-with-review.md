# ADR-007: On-Device ML Kit OCR with Mandatory User Review Screen

- **Status:** Accepted
- **Date:** 2026-12-26

## Context
Uploading raw screenshots exposes personal photos, chat headers, and bank balances unnecessarily, while OCR can misread blurry Devanagari or lookalike URL characters (`l` vs `1`, `rn` vs `m`).

## Decision
Run `google_mlkit_text_recognition` (Latin + Devanagari) strictly **on-device**. Display extracted text in an editable review screen with a low-confidence warning before analysis. By default, send **only** the user-reviewed text to `POST /api/v1/scans/image`.

## Consequences
- Works offline for extraction; zero screenshot storage on servers.
- Reduces OCR-driven false negatives on lookalike URLs.
