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
- **Offline desktop build (Electron/Vite, Windows x64):** Excel workbooks are staged inside the app under `data\raw`; final artifact is `electron-release/SalesDashboard-win32-x64.zip` (~121 MB, containing `SalesDashboard.exe` + workbooks). App is unsigned → SmartScreen warning (More info → Run anyway). A recurring "placeholder rule" in the project snapshot shrinks the zip to a tiny pointer stub; it must be removed before building and final file size verified — this has recurred multiple times, so always check the on-disk size before trusting the artifact.
- **Distribution via the running app:** Bolt's file explorer offers no download option for large files, and the project has no published/deployed URL. Solution adopted: stage a copy of the zip in the app's `public` folder and serve a `/download` page with a "Download for Windows (64-bit)" button, reachable at `localhost:<port>/download` in the preview. Regenerating the archive is acceptable if the placeholder stub was restored, as long as app code is untouched.
- Validation: no dedicated type-check script; standard build + type validation used to verify changes.

## Open questions & assumptions

- Assumed column Q values are `Open` / `Closed (Billed)`; other status values may exist and need confirmation.
- Unconfirmed whether reports beyond Backlog & Forecast should respect column Q status.
- Open jobs without an EDD are excluded from forecast; confirm whether an estimate fallback is desired.
- Re-verify EDD + 10-day and rollover behavior when sheet data refreshes.
- Confirm whether YTD Billed (EI report, ex-tax) is the correct source/metric for Executive Summary.
- Confirm whether the `/download` page should persist in the app or be removed after the zip is retrieved.