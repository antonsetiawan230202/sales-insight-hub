# Project memory

## Product intent & audience

- Financial reporting app built on spreadsheet data (sheet `Order booking > Billing 2026`), for internal finance/management users.
- Reports include Backlog & Forecast and previously A/R Aging.

## Brand personality & voice

- Not yet observed; assume professional, precise, data-driven tone.

## Visual design & UX direction

- No strong visual direction established yet; dashboard-style report sections with tab/section-based navigation.
- Tabs are content-driven: sections are removed cleanly (including descriptive copy) when their data is dropped, avoiding empty placeholders.

## Decisions, constraints & rationale

- Backlog & Forecast must derive status from Job Status in column Q of sheet `Order booking > Billing 2026`; only rows marked `Open` count toward backlog/forecast totals, using their remaining unbilled value (intake minus billing) — status-blind row logic was the source of incorrect "Capturing value" figures.
- A/R Aging tab removed entirely from Financial Reports, including related descriptive text.
- Validation: project lacks a dedicated type-check script; standard build + type validation used to verify changes.

## Open questions & assumptions

- Assumed column Q values are `Open` / `Closed (Billed)`; other status values may exist and need confirmation for handling.
- No confirmation yet whether other reports (beyond Backlog & Forecast) should also respect column Q status.