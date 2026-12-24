# Bank Customer Churn Analysis

**SQL Server · T-SQL · Power BI · DAX · Data quality · Customer retention**

## Project overview

This portfolio project analyses customer attrition across 10,000 bank customers in France, Germany and Spain. It uses a deliberately messy two-table workbook, a supplied clean reference, reproducible SQL transformations and a single-page Power BI report to identify customer segments for retention investigation.

## Executive summary

| Metric | Result |
| --- | ---: |
| Total customers | 10,000 |
| Churned customers | 2,037 |
| Retained customers | 7,963 |
| Churn rate | 20.37% |
| Retention rate | 79.63% |

![Power BI dashboard showing the full customer churn analysis with all slicers set to All](images/dashboard-overview.png)

*Actual Power BI Desktop report, captured with all slicers set to All. Download the PBIX below to explore the interactive report.*

[View the independently calculated country and activity churn summary](images/churn-summary.svg).

## Key findings and recommended actions

| Finding | Recommended action |
| --- | --- |
| Germany: 32.44% churn (814 of 2,509) | Investigate market-specific service and product issues. |
| Inactive German customers: 41.08% (518 of 1,261) | Prioritise a controlled retention outreach pilot. |
| Inactive customers: 26.85% vs 14.27% active | Test engagement and reactivation initiatives. |
| Customers aged 50–59: 56.04% (487 of 869) | Investigate service accessibility and product suitability; avoid age-only targeting. |
| Three products: 82.71%; four products: 100% | Investigate product combinations and data quality before acting; the four-product cohort has only 60 customers. |

[Read the full business insights and recommendations](docs/business-insights.md).

## Dashboard

[Download the Power BI report (.pbix)](power-bi/Bank_Customer_Churn_Analysis.pbix). Open it in a compatible recent Power BI Desktop version on Windows. The report includes four KPI cards, country, age and product churn charts, a retention breakdown, country/gender/activity slicers and contextual chart tooltips. The saved full-dataset insight is static and explicitly labelled.

## Technical workflow

```mermaid
flowchart LR
    A[Messy workbook / CSV extracts] --> B[SQL raw tables]
    R[Clean reference CSV] --> B
    B --> C[Audit, deduplicate, transform and reconcile]
    C --> D[CustomerChurn table]
    D --> E[vw_CustomerChurn]
    E --> F[Power BI report]
    E --> G[SQL segment analysis]
```

The SQL pipeline restores incorrect or missing fields from the supplied reference, rather than inventing values. Offline validation independently reconciled all 130,000 reference field values and checked all 30,003 embedded SQL source rows. The reporting view excludes surnames. The Power BI model diagram contains one reporting table, appropriate to the one-customer-per-row grain.

## Repository guide

| Location | Contents |
| --- | --- |
| [data/](data/) | Original workbook, extracts, clean reference and dictionary |
| [sql/](sql/) | Ordered database loading, cleaning and analysis scripts |
| [power-bi/](power-bi/) | Original PBIX, theme and DAX metadata query |
| [docs/](docs/) | Technical documentation, DAX reference, insights and testing |
| [results/](results/) | Independently computed segment results and validation output |
| [validation/](validation/) | Reproducible Python validation script |
| [images/](images/) | Actual dashboard screenshot and independently calculated analytical graphic |

## Reproduce the project

1. Install SQL Server 2016 SP1 or later and SQL Server Management Studio (SSMS). Use a dedicated local project database.
2. Execute `sql/01_Load_Data.sql`, `sql/02_Clean_Validate.sql` and `sql/03_Business_Analysis.sql` in that order. Stop on any error. The load script embeds the source records; no CSV path edits are needed.
3. Open the PBIX in Power BI Desktop. For refresh, change the SQL Server source to your own instance, using database `PortfolioBankChurn` and view `dbo.vw_CustomerChurn`. Authenticate locally. A viewer can inspect the saved report without rebuilding the SQL database if the cached import is available.
4. Compare with the [expected SQL results](docs/expected-sql-results.md). For an independent offline check, run `python validation/validate.py` (Python 3.9+, standard library only).

Further details: [technical documentation](docs/technical-documentation.md) · [DAX reference](docs/dax-reference.md) · [testing report](docs/testing-report.md).

## Scope and limitations

This is descriptive analysis of a public practice dataset, not a production banking system or predictive model. The data contains no observation dates, so the churn rate describes the supplied snapshot, not a monthly or annual rate. Associations do not establish causation. Recorded balances of churned customers are not verified financial losses. The euro denomination is inferred from the messy workbook. SQL execution and a successful Power BI refresh were reported by the project author, and the saved dashboard KPIs were visually checked against independently calculated results. All nine DAX definitions were retrieved from the model and reviewed. Live SQL execution and refresh were not independently rerun; see the testing report for evidence status.

## Data source

[Maven Analytics: Bank Customer Churn](https://mavenanalytics.io/data-playground/bank-customer-churn) (original source listed as Kaggle; dataset licence listed as Public Domain). The supplied messy workbook and extracts are retained for reproducibility. This repository does not claim ownership of the underlying dataset. No separate licence for original project code or documentation has been selected.
