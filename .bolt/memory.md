# Project memory

## Product intent & audience

- Financial reporting app built on spreadsheet data (workbooks: EI report and quotation status table; sheet `Order booking > Billing 2026`), for internal finance/management users.
- Reports include Backlog & Forecast; A/R Aging was removed.
- Structure: main landing page (limited KPI cards: quotation/pipeline metrics) plus Management Reports with tabs, including an Executive tab (Executive Summary, Forecast cards, YTD Billed).

## Brand personality & voice

- Not yet observed; assume professional, precise, data-driven tone.

## Visual design & UX direction

- Dashboard-style report sections with tab/section-based navigation; deeper detail lives in Management Reports tabs.
- Tabs are content-driven: sections and descriptive copy are removed cleanly when their data is dropped, avoiding empty placeholders.

## Decisions, constraints & rationale

- Backlog & Forecast logic: only rows with Job Status `Open` (column Q) count, using remaining unbilled value (intake minus billing).
- Forecast timing (user-specified): MTD basis rolled into following months; revenue timing estimated as EDD + 10 days; encoded in the shared forecast formula. Open jobs without EDD excluded.
- YTD Billed = IDR billed amount from the EI report, excluding tax.
- **Offline desktop app (Electron 37 / Vite, Windows x64):** Electron main loads the built frontend from disk via relative paths (`./assets/...`); no localhost, dev-server, Node.js, or npm dependency for end users. Both Excel workbooks are staged/copied into the package. App is unsigned → SmartScreen warning (More info → Run anyway).
- **LFS stub issue (root cause confirmed):** `.gitattributes` LFS rule for `electron-release/*.zip` causes every snapshot to replace zips with ~134-byte pointer stubs; real bytes unrecoverable in sandbox. Recurred 4+ times. Zips were deleted and the rule rewritten with explicit exclusions.
- **Build strategy switched to local (user decision):** Bolt cannot build the release zip anymore; user builds locally on Windows 11. Project contains `build-windows.ps1` (PowerShell): checks Node ≥18/npm, removes stale/placeholder releases, installs deps + Windows Electron runtime, builds production frontend, packages win-x64, stages workbooks into `data\raw`, zips to `electron-release\SalesDashboard-win32-x64.zip`, validates archive, verifies `SalesDashboard.exe`, refuses zips < 100 MB, reports size + SHA-256. No git available in Bolt terminal.
- Build must not modify dashboard functionality, business calculations, or Electron config; no publishing, no in-sandbox zip rebuilds.
- Validation: standard build + type validation (no dedicated type-check script); zip integrity via full archive test.

## Open questions & assumptions

- Assumed column Q values are `Open` / `Closed (Billed)`; other values may exist.
- Unconfirmed whether reports beyond Backlog & Forecast should respect column Q status.
- Confirm whether an EDD fallback estimate is desired for open jobs lacking one; re-verify EDD + 10-day and rollover behavior when sheet data refreshes.
- Confirm whether YTD Billed (EI report, ex-tax) is the correct Executive Summary metric.
- Windows runtime execution remains NOT TESTED (Linux sandbox); treat as unverified until user confirms on a real machine.
- User's local build result (size/checksum) not yet reported back; verify when available.