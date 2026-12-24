# Bank Customer Churn | SQL implementation guide

## 1. Open SQL Server Management Studio (SSMS)
Connect to your local SQL Server instance using Windows Authentication (or your configured authentication). SQL Server 2016 SP1 or later is required. If you do not have SQL Server or SSMS installed, stop here and ask for setup instructions. SSMS alone is not the database engine.

## 2. Run the SQL scripts in order
Extract this ZIP to a local folder. In SSMS, choose File > Open > File, select `sql/01_Load_Data.sql` and click Execute (F5). The script creates the dedicated `PortfolioBankChurn` database and loads three source tables using embedded INSERT statements. No import wizard or file path edits are necessary. Expected row counts: 10,001 customer rows, 10,002 account rows and 10,000 reference rows. Check the Messages tab for errors before continuing. Creating the database requires permission to create databases.

Open `sql/02_Clean_Validate.sql` in a new query tab and execute it. Expected audit: 1 duplicate customer row, 2 duplicate account rows, 3 missing ages, 3 missing surnames, 3 invalid salaries, 3,274 raw rows with nonstandard country names, 4,992 mismatched credit card records. Expect 10,000 total customers, 2,037 churned, 7,963 retained, 20.37% churn, and 10,000 reporting view rows. The script checks both directions of reconciliation before replacing the clean table. If there is any error, stop and share the Messages tab.

Open `sql/03_Business_Analysis.sql` and execute it. Compare the results with `Expected_Results.md`. Save screenshots of the successful results for your portfolio if desired.

## 3. What the SQL does
The messy workbook contains two sheets joined using CustomerId. The included extracted CSVs preserve their data values; only empty formatting-only columns/rows are excluded. Exact duplicate rows are removed. France labels are standardised, currency symbols are stripped and numeric values converted, and Yes/No flags are converted to 1/0. Tenure is checked across both sheets. Three customers have missing surnames and ages and a salary sentinel of -999999; those values are restored from the clean CSV. The raw credit card flag duplicates the activity flag for all 10,000 customers, and disagrees with the reference for 4,992, so the entire credit card field is restored from the reference. All 13 fields are reconciled against that supplied reference. This is source-based correction rather than guessing. The reporting view excludes surnames and adds age bands and descriptive labels. No fabricated data is added.

## 4. Power BI connection (next stage)
The eventual report will connect to your SQL Server instance, database `PortfolioBankChurn`, view `dbo.vw_CustomerChurn`, using Import mode. Use the same server name you connected to in SSMS. We will build the dashboard after SQL execution is confirmed.

## 5. Findings and limits
Germany has the highest country churn rate (32.44%). Inactive members churn more frequently (26.85%) than active members (14.27%). Customers aged 50–59 have a 56.04% observed churn rate. The four-product group has only 60 customers, so its 100% churn is not a reliable general prediction. Inactive customers in Germany are a useful segment for further investigation (518 churned of 1,261). These are descriptive associations, not evidence of causes or future churn probabilities. No dates are supplied, so the report must not invent trends over time. The euro denomination is inferred from the messy workbook; balances of churned customers are not confirmed losses.

## 6. Re-running and verification
Scripts replace only the named tables in the dedicated project database. Do not use this database name for unrelated work. Run scripts 01, 02 and 03 in order; do not continue after any error. The data and transformation logic were independently reconciled against the supplied CSV (all 130,000 field values), but a live SQL Server was not available in the development environment. Your execution in SSMS is the remaining test.

Source: Maven Analytics Bank Customer Churn dataset, as supplied by the user (https://mavenanalytics.io/data-playground/bank-customer-churn). Original files are in `data/`. No external data was added.
