# Project memory

## Product intent & audience

- Financial reporting app built on spreadsheet data (sheet `Order booking > Billing 2026`), for internal finance/management users.
- Reports include Backlog & Forecast and previously A/R Aging.
- Structure: a main/front landing page plus Management Reports with tabs, including an Executive tab (Executive Summary).

## Brand personality & voice

- Not yet observed; assume professional, precise, data-driven tone.

## Visual design & UX direction

- Dashboard-style report sections with tab/section-based navigation; main page hosts headline KPI cards, deeper detail lives in Management Reports tabs.
- Main page KPI row is now limited to quotation and pipeline metrics.
- Tabs are content-driven: sections (and their descriptive copy) are removed cleanly when their data is dropped, avoiding empty placeholders.

## Decisions, constraints & rationale

- Backlog & Forecast logic: only rows with Job Status `Open` (column Q) count, using remaining unbilled value (intake minus billing). Status-blind row logic caused incorrect figures previously.
- Forecast timing rules (user-specified): month forecast covers undelivered goods, estimated on an MTD basis and rolled over into following months; forecast revenue timing is estimated as EDD + 10 days. Encoded in the shared forecast formula.
- Forecast cards removed from the front/main page and relocated to Management Reports → Executive tab.
- YTD Billed also moved from main page KPI cards to Management Reports → Executive tab (Executive Summary), alongside Forecast This Month and Forecast 90D. Value uses IDR billed amount from the EI report, excluding tax.
- A/R Aging tab removed entirely from Financial Reports, including related descriptive text.
- Validation: project lacks a dedicated type-check script; standard build + type validation used to verify changes.

## Open questions & assumptions

- Assumed column Q values are `Open` / `Closed (Billed)`; other status values may exist and need confirmation.
- Unconfirmed whether reports beyond Backlog & Forecast should respect column Q status.
- Open jobs without an EDD are currently excluded from forecast; confirm whether an estimate fallback is desired.
- Exact EDD + 10-day and rollover behavior should be re-verified against the sheet when data is refreshed.
- Confirm whether YTD Billed (EI report, ex-tax) is the correct source/metric for Executive Summary.