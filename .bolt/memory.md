# Project memory

## Product intent & audience

- Financial reporting app ("SalesDashboard") built on spreadsheet data (sheet `Order booking > Billing 2026`), for internal finance/management users.
- Reports include Backlog & Forecast and previously A/R Aging.
- Structure: a main/front landing page plus Management Reports with tabs, including an Executive tab (Executive Summary).
- Packaged as a desktop app: Electron builds for Windows 32-bit and 64-bit, distributed as ZIPs (portable, no install, data bundled in `data\raw` next to the exe).

## Brand personality & voice

- Not yet observed; assume professional, precise, data-driven tone.

## Visual design & UX direction

- Dashboard-style report sections with tab/section-based navigation; main page hosts headline KPI cards, deeper detail lives in Management Reports tabs.
- Main page KPI row is limited to quotation and pipeline metrics.
- Tabs are content-driven: sections (and descriptive copy) removed cleanly when data is dropped, avoiding empty placeholders.

## Decisions, constraints & rationale

- Backlog & Forecast logic: only rows with Job Status `Open` (column Q) count, using remaining unbilled value (intake minus billing). Status-blind row logic caused incorrect figures previously.
- Forecast timing rules (user-specified): month forecast covers undelivered goods, estimated MTD basis and rolled over into following months; forecast revenue timing estimated as EDD + 10 days. Encoded in shared forecast formula.
- Forecast cards and YTD Billed relocated to Management Reports → Executive tab. YTD Billed uses IDR billed amount from EI report, excluding tax.
- A/R Aging tab removed entirely from Financial Reports, including descriptive text.
- Desktop packaging: Electron runtime bundled (unsigned), separate win-x64 and win-ia32 ZIP outputs in `electron-release`; Excel data files copied into each package so the dashboard loads on first launch. Users can refresh data by replacing `.xlsx` files in `data\raw`. Rebuild via `npm run electron:release:win` (needs Node.js).
- Large-file storage: a `.gitattributes` LFS-style rule was storing zips as pointer placeholders instead of real files; rule removed so `electron-release` zips persist as normal downloadable files. After download, verify zip size (~121 MB x64, ~112 MB ia32); a tiny file means the placeholder issue returned.
- Validation: project lacks a dedicated type-check script; standard build + type validation used to verify changes.

## Open questions & assumptions

- Assumed column Q values are `Open` / `Closed (Billed)`; other statuses may exist and need confirmation.
- Unconfirmed whether reports beyond Backlog & Forecast should respect column Q status.
- Open jobs without an EDD are excluded from forecast; confirm whether an estimate fallback is desired.
- Exact EDD + 10-day and rollover behavior should be re-verified against the sheet when data is refreshed.
- Confirm whether YTD Billed (EI report, ex-tax) is the correct source/metric for Executive Summary.
- Windows binaries are unsigned (SmartScreen warning on first run); code-signing not yet addressed.
- Whether the workspace panel reliably supports direct download of large zips is unconfirmed; fallback is full project download + local packaging.