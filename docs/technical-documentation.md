# Technical documentation

## Objective and architecture

Identify observed customer attrition patterns and produce a reusable, auditable reporting dataset. Technology: Microsoft SQL Server, SSMS, T-SQL, Power BI Desktop and DAX. Offline verification uses Python's standard library. The reporting grain is one row per unique customer; no transactions or observation dates are present.

## Source inventory

| File | Rows excluding header | Role |
| --- | ---: | --- |
| Bank_Churn_Messy.xlsx | 10,001 customer; 10,002 account | Original messy workbook, two sheets |
| Customer_Info.csv | 10,001 | Customer demographics and salary |
| Account_Info.csv | 10,002 | Account characteristics and churn flag |
| Bank_Churn.csv | 10,000 | Clean reference used for reconciliation and repairs |
| Bank_Churn_Data_Dictionary.csv | 13 fields | Field definitions |

All source files are preserved unchanged. CustomerId is the shared join key. The two messy sheets match the included CSV extracts (excluding empty formatting-only columns). The clean reference is a necessary dependency for the specific repairs; the pipeline does not infer missing personal attributes from other customers.

## SQL implementation

| Script | Purpose |
| --- | --- |
| `01_Load_Data.sql` | Creates `PortfolioBankChurn` if absent; replaces three named raw/reference tables and loads embedded rows inside a transaction. Checks row counts. |
| `02_Clean_Validate.sql` | Audits defects, normalises labels and types, removes duplicates, checks join keys and tenure, restores reference values, validates in both directions with `EXCEPT`, replaces the clean table, applies a primary key and creates the reporting view. |
| `03_Business_Analysis.sql` | Calculates overall KPIs, churn by geography, age, activity and products, ranks geography/activity segments and sums recorded balances. |

### Data quality decisions

| Issue | Affected rows/customers | Treatment |
| --- | ---: | --- |
| Exact customer duplicates | 1 excess row | DISTINCT |
| Exact account duplicates | 2 excess rows | DISTINCT |
| Missing age | 3 | Restore from reference |
| Missing surname | 3 | Restore from reference |
| Negative salary sentinel | 3 | Restore from reference |
| Nonstandard France labels | 3,274 raw rows | FRA/French mapped to France |
| Card flag disagrees with reference | 4,992 unique customers | Restore full card field from reference; raw card equals activity for all 10,000 customers |

Currency symbols are stripped, decimals converted to `decimal(12,2)`, Yes/No flags mapped to integers and join tenure checked. Conflicting duplicates and failed reconciliation trigger errors. The offline equivalent matched 130,000 field values, including customer IDs, and every embedded source row.

### Database objects

`dbo.RawCustomer` (8 fields, strings), `dbo.RawAccount` (7 fields, strings), `dbo.ReferenceCustomer` (13 typed fields), `dbo.CustomerChurn` (13 clean fields, CustomerId primary key), `dbo.vw_CustomerChurn` (16 reporting fields).

The view removes Surname; adds `AgeGroup` (18–29, 30–39, 40–49, 50–59, 60+), `AgeGroupSort` (1–5), `ActivityStatus` (Active/Inactive) and `ChurnStatus` (Churned/Retained). Other definitions are in the [source dictionary](../data/Bank_Churn_Data_Dictionary.csv).

## Power BI report configuration

The inspected original PBIX contains one 1920 × 1080 report page named **Customer Churn Overview**, one model diagram table (`vw_CustomerChurn`), and 14 visual objects. No additional relationship is shown in the diagram. The reporting source is `dbo.vw_CustomerChurn` in `PortfolioBankChurn` using Import mode, as specified in the original implementation guide. During release preparation, the project author changed the active source in Power BI Desktop to `localhost\SQLEXPRESS` (same database), selected Windows authentication with current credentials, and saved the report. The source settings screenshot confirms the generic server address; the revised PBIX binary and its compressed semantic model have not been independently inspected.

| Visual | Fields / measure binding |
| --- | --- |
| Four cards | Total Customers; Churned Customers; Churn Rate; Retention Rate |
| Country bar chart | Geography, Churn Rate, Country Colour |
| Age column chart | AgeGroup, Churn Rate, Age Group Colour |
| Product column chart | NumOfProducts, Churn Rate, Product Colour |
| Retention doughnut | ChurnStatus, Total Customers |
| Three dropdown slicers | Geography, Gender, ActivityStatus |
| Three text boxes | Heading, subtitle, full-dataset insight |

All three churn charts have Total Customers and Churned Customers in tooltip field bindings. Conditional colour measure bindings are present. All nine exact measure definitions and format strings were retrieved using the read-only DAX metadata query in Desktop and reviewed; see [DAX reference](dax-reference.md). The final unfiltered dashboard screenshot confirms the visible KPI values and colour rendering. Some age and product chart formatting selectors refer to unrelated categories (likely copied visual formatting); no visual edits were made during release preparation, and the reported interactive conditional formatting tests are not independently repeated here. Check this only if colours render incorrectly.

Theme file: [Bank_Churn_Dark_Theme.json](../power-bi/Bank_Churn_Dark_Theme.json). The PBIX contains a registered custom theme as well. The static insight at the bottom intentionally describes the full dataset rather than changing with slicers.

## Reproducibility and operational notes

Use a dedicated database: the SQL scripts replace named tables, so never use the project database for unrelated work. SQL Server 2016 SP1+ is required for `CREATE OR ALTER VIEW`. For local refresh use Power BI Desktop > Transform data > Data source settings > Change Source (or edit the SQL source step if needed), set your own server and database, then authenticate and refresh. The default release source is `localhost\SQLEXPRESS`; users with another instance must change it. Windows credentials are supplied locally. A local encryption fallback warning appeared during the release connection test; the author accepted it for this localhost practice dataset only. For remote or production connections, use properly configured encrypted transport and trusted certificates. Do not commit passwords, credentials or private server details. The visible active data source was reviewed; this is not a comprehensive security audit of the PBIX binary. Use a current Desktop build compatible with the saved report (metadata reports 2026.12).

For original setup details see [the preserved implementation guide](original-sql-implementation-guide.md), which was written before the Power BI stage and should be read as historical context.
