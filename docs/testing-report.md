# Testing and validation report

**Review date:** 23 December 2026. Scope: uploaded project archive, source files, SQL text and saved PBIX report definition. Test statuses distinguish offline evidence, owner-reported testing and Desktop screenshot/export evidence.

## Independently verified offline

| Test | Result | Evidence |
| --- | --- | --- |
| Project ZIP and PBIX integrity | Pass | ZIP contents readable; CRC validation |
| Workbook/CSV consistency | Pass | Both workbook sheets matched extracted CSV rows and values, excluding empty columns |
| Raw and reference counts | Pass | 10,001 / 10,002 / 10,000 |
| Embedded SQL payload | Pass | All 30,003 rows match corresponding CSV data, allowing numeric representation differences |
| Cleaning audit | Pass | Expected duplicate, missing, negative salary, label and card discrepancy counts independently reproduced |
| Unique keys and tenure | Pass | 10,000 keys common to all sources, no conflicting duplicate records, tenure agrees |
| Clean reference reconciliation | Pass | Offline equivalent matched all 130,000 field values |
| Overall and segment KPIs | Pass | Recalculated from reconciled data; see results CSV and expected SQL values |
| Recorded balances | Pass | Exact decimal sums €185,588,094.63 churned; €764,858,892.88 total |
| Report structure | Pass | One page, 14 visual objects, one diagram table; valid JSON definitions |
| Card/chart/slicer bindings | Pass (configuration only) | Four cards, four charts, three slicers, three text boxes |
| Tooltips/conditional formatting | Pass (configuration only) | Three charts have customer and churn counts in tooltip bindings; three colour measure bindings present |
| Exact DAX inventory (initial inspection) | Superseded | All nine measure definitions subsequently verified from Desktop metadata export; see below |

Reproduce offline checks: `python validation/validate.py`. Results: [validation JSON](../results/validation-results.json), [segment CSV](../results/segment-results.csv). Workbook comparison was a separate offline check and is not included in the Python script. The original SQL scripts and original PBIX were retained unchanged during offline inspection. The project author subsequently updated the local PBIX connection for release.

## Owner-reported prior testing (not independently rerun)

| Test | Status |
| --- | --- |
| SQL Server database creation and SQL script execution | Reported complete |
| Power BI dashboard development and nine DAX measures | Reported complete |
| Interactive slicers and dynamic formatting | Reported complete |
| Chart tooltip testing | Reported complete |
| Save and reopen PBIX | Reported complete |
| SQL Server refresh (original source) | Owner confirmed successful |

## Release preparation evidence (Power BI Desktop)

| Check | Status | Evidence |
| --- | --- | --- |
| Exact DAX measures | Pass (definition review) | Successful metadata query returned 9 rows and 3 columns; exported names, expressions and format strings reviewed |
| Actual dashboard capture | Pass (visual check) | All three slicers set to All; screenshot cropped to report canvas and saved as `images/dashboard-overview.png` |
| Active connection source | Pass (visible configuration) | Source settings show `localhost\SQLEXPRESS`, database `PortfolioBankChurn`; computer-specific active hostname replaced |
| Authentication | Observed | Windows current credentials selected; no password displayed |
| Encryption | Local exception | Desktop could not establish an encrypted connection; owner accepted fallback for the local practice dataset only |
| Refresh after source change | Owner performed instructed sequence; no visible error in final screenshot | Final screenshot shows all four expected KPI values and updated save time 23:47; refresh completion dialog/log not separately captured |
| Save after source change | Pass (visible save time) | Final Desktop screenshot shows updated last saved time and intact report |

Expected and observed unfiltered KPIs: 10,000 customers; 2,037 churned; 20.37% churn; 79.63% retention. See the [actual dashboard](../images/dashboard-overview.png) and [exact DAX reference](dax-reference.md).

Offline checks are not a substitute for executing T-SQL or DAX in the native engines. No live SQL Server or Power BI Desktop is available in the review environment. Interactive filter combinations were not independently rerun. The updated PBIX binary has not been independently inspected; the source privacy check is limited to visible Desktop configuration and is not a comprehensive security audit.

## Remaining release checks

- Confirm the saved revised PBIX is the copy in the repository `power-bi` folder; review the final package before publication.
- Publish, then verify README, links, image and file downloads in a signed-out browser. A GitHub public repository is not an interactive Power BI web report.
