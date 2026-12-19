# Project memory

## Product intent & audience

- Financial reporting app built on spreadsheet data (workbooks: EI report and quotation status table; sheet `Order booking > Billing 2026`), for internal finance/management users.
- Reports include Backlog & Forecast; previously A/R Aging (removed).
- Structure: main/front landing page (headline KPI cards) plus Management Reports with tabs, including an Executive tab (Executive Summary).

## Brand personality & voice

- Not yet observed; assume professional, precise, data-driven tone.

## Visual design & UX direction

- Dashboard-style report sections with tab/section-based navigation; deeper detail lives in Management Reports tabs.
- Main page KPI row is limited to quotation and pipeline metrics.
- Tabs are content-driven: sections (and descriptive copy) are removed cleanly when their data is dropped, avoiding empty placeholders.

## Decisions, constraints & rationale

- Backlog & Forecast logic: only rows with Job Status `Open` (column Q) count, using remaining unbilled value (intake minus billing). Status-blind row logic caused incorrect figures previously.
- Forecast timing rules (user-specified): month forecast covers undelivered goods, estimated on an MTD basis and rolled into following months; forecast revenue timing estimated as EDD + 10 days. Encoded in the shared forecast formula.
- Forecast cards and YTD Billed (IDR billed amount from the EI report, excluding tax) relocated from main page KPI cards to Management Reports → Executive tab, alongside Forecast This Month and Forecast 90D.
- A/R Aging tab removed entirely from Financial Reports, including related descriptive text.
- **Offline desktop build (Electron 37 / Vite, Windows x64):** Electron main loads the built frontend via `file://` — no Bolt dev-server, localhost, Node.js, or npm dependency for end users. Workbooks staged under `data\raw` next to the exe (bundled fallback); UI state persisted to local JSON. Business logic untouched by packaging. App is unsigned → SmartScreen warning (More info → Run anyway).
- **Recurring LFS placeholder-stub issue (root cause confirmed):** project's `.gitattributes` declares `electron-release/*.zip filter=lfs`; every project snapshot replaces the zip(s) with ~134-byte Git LFS pointer stubs. The real bytes cannot be recovered from the sandbox — a rebuild is required each time it happens. Mitigation: rewrite the rule with explicit exclusions and re-verify on-disk byte size/checksum of both copies after every snapshot. This has recurred 4+ times; always verify size before trusting any artifact or reporting success.
- **Latest validated release:** `electron-release/SalesDashboard-win32-x64.zip`, 126,947,820 bytes (~121.1 MB), SHA-256 `70ce158684c95da8322a6438b2fcb28338c25bd5425a168213a201b002d6bc1a`; contains `SalesDashboard.exe` (real Electron binary, 79 entries incl. runtime + workbooks). Byte-identical verified copy at `public/downloads/`.
- **Distribution via the running app:** no download option for large files in Bolt's file explorer and no published/deployed URL. Serve the zip from `public/downloads/` via a `/downloads/page` route in the preview (e.g. `localhost:8080/downloads/page`) with a "Download for Windows (64-bit)" button. Nothing is published externally; only the local preview serves it.
- Validation: no dedicated type-check script; standard build + type validation used to verify changes. ZIP integrity validated by full archive test on all entries.

## Open questions & assumptions

- Assumed column Q values are `Open` / `Closed (Billed)`; other status values may exist and need confirmation.
- Unconfirmed whether reports beyond Backlog & Forecast should respect column Q status.
- Open jobs without an EDD are excluded from forecast; confirm whether an estimate fallback is desired.
- Re-verify EDD + 10-day and rollover behavior when sheet data refreshes.
- Confirm whether YTD Billed (EI report, ex-tax) is the correct source/metric for Executive Summary.
- Confirm whether the `/downloads/page` route should persist in the app or be removed after the zip is retrieved.
- Windows runtime execution remains NOT TESTED (Linux sandbox, no Windows/VM); treat as an open limitation until user confirms on a real machine.