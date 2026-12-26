# ADR-003: Ephemeral `highlightSpans` Instead of Storing Raw Message Text

- **Status:** Accepted
- **Date:** 2026-12-26

## Context
The Result screen must visually highlight suspicious words inside the user's message, while our privacy policy mandates **never permanently storing raw message text or screenshots by default**.

## Decision
The `POST /api/v1/scans/*` response returns ephemeral UTF-16 code-unit offsets (`highlightSpans: [{ start, end, reasonId, severity }]`) referencing the text held strictly **in client memory**. Neither PostgreSQL nor local encrypted Drift SQLite stores raw message text or `highlightSpans`.

## Consequences
- Delivers clear visual highlights on the live Result screen.
- History retains only summary, risk level, category, reasons, actions, and timestamps.
- Clearly communicates *"For your privacy, your original message is not saved."*
