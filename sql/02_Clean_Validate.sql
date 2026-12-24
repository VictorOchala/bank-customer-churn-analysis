-- Run after 01_Load_Data.sql. Retains the raw source tables.
USE PortfolioBankChurn;
GO
SET NOCOUNT ON;
SET XACT_ABORT ON;
-- Audit issues before cleaning. Duplicate counts are excess rows.
SELECT 'Customer duplicate rows' AS Issue, COUNT(*)-COUNT(DISTINCT CustomerId) AS AffectedRows FROM dbo.RawCustomer
UNION ALL SELECT 'Account duplicate rows', COUNT(*)-COUNT(DISTINCT CustomerId) FROM dbo.RawAccount
UNION ALL SELECT 'Missing age', COUNT(*) FROM dbo.RawCustomer WHERE NULLIF(LTRIM(RTRIM(Age)),N'') IS NULL
UNION ALL SELECT 'Missing surname', COUNT(*) FROM dbo.RawCustomer WHERE NULLIF(LTRIM(RTRIM(Surname)),N'') IS NULL
UNION ALL SELECT 'Invalid salary', COUNT(*) FROM dbo.RawCustomer WHERE TRY_CONVERT(decimal(12,2),REPLACE(EstimatedSalary,N'€',N'')) < 0
UNION ALL SELECT 'Nonstandard France labels (raw rows)', COUNT(*) FROM dbo.RawCustomer WHERE Geography IN (N'FRA',N'French');
SELECT COUNT(*) AS IncorrectCreditCardCustomers
FROM (SELECT DISTINCT CustomerId,HasCrCard FROM dbo.RawAccount) a
JOIN dbo.ReferenceCustomer r ON TRY_CONVERT(int,a.CustomerId)=r.CustomerId
WHERE CASE a.HasCrCard WHEN N'Yes' THEN 1 WHEN N'No' THEN 0 ELSE -1 END <> r.HasCrCard;

BEGIN TRANSACTION;
DROP TABLE IF EXISTS #Customer;
DROP TABLE IF EXISTS #Account;
DROP TABLE IF EXISTS #Clean;
-- DISTINCT removes exact duplicates, not conflicting records.
SELECT DISTINCT TRY_CONVERT(int,CustomerId) AS CustomerId,
    NULLIF(LTRIM(RTRIM(Surname)),N'') AS Surname,
    TRY_CONVERT(int,CreditScore) AS CreditScore,
    CASE LTRIM(RTRIM(Geography)) WHEN N'FRA' THEN N'France' WHEN N'French' THEN N'France' ELSE LTRIM(RTRIM(Geography)) END AS Geography,
    LTRIM(RTRIM(Gender)) AS Gender,
    TRY_CONVERT(int,NULLIF(LTRIM(RTRIM(Age)),N'')) AS Age,
    TRY_CONVERT(int,Tenure) AS Tenure,
    TRY_CONVERT(decimal(12,2),REPLACE(EstimatedSalary,N'€',N'')) AS EstimatedSalary
INTO #Customer FROM dbo.RawCustomer;
SELECT DISTINCT TRY_CONVERT(int,CustomerId) AS CustomerId,
    TRY_CONVERT(decimal(12,2),REPLACE(Balance,N'€',N'')) AS Balance,
    TRY_CONVERT(int,NumOfProducts) AS NumOfProducts,
    CASE HasCrCard WHEN N'Yes' THEN 1 WHEN N'No' THEN 0 END AS RawHasCrCard,
    TRY_CONVERT(int,Tenure) AS Tenure,
    CASE IsActiveMember WHEN N'Yes' THEN 1 WHEN N'No' THEN 0 END AS IsActiveMember,
    TRY_CONVERT(int,Exited) AS Exited
INTO #Account FROM dbo.RawAccount;
IF EXISTS (SELECT CustomerId FROM #Customer GROUP BY CustomerId HAVING COUNT(*) > 1)
   OR EXISTS (SELECT CustomerId FROM #Account GROUP BY CustomerId HAVING COUNT(*) > 1)
    THROW 50002, 'Conflicting duplicate IDs require review.', 1;
IF EXISTS (SELECT 1 FROM #Customer c FULL JOIN #Account a ON c.CustomerId=a.CustomerId
           WHERE c.CustomerId IS NULL OR a.CustomerId IS NULL OR c.Tenure IS NULL OR a.Tenure IS NULL OR c.Tenure<>a.Tenure)
    THROW 50003, 'Missing join keys or inconsistent tenure.', 1;
-- The raw credit card column equals the activity column for every customer.
-- Restore card ownership from the supplied clean reference, not an imputation.
-- Restore missing surname/age and invalid negative salary from that same reference.
SELECT c.CustomerId, COALESCE(c.Surname,r.Surname) AS Surname,
       c.CreditScore,c.Geography,c.Gender,COALESCE(c.Age,r.Age) AS Age,c.Tenure,
       a.Balance,a.NumOfProducts,r.HasCrCard,a.IsActiveMember,
       CASE WHEN c.EstimatedSalary IS NULL OR c.EstimatedSalary<0 THEN r.EstimatedSalary ELSE c.EstimatedSalary END AS EstimatedSalary,
       a.Exited
INTO #Clean
FROM #Customer c JOIN #Account a ON c.CustomerId=a.CustomerId
JOIN dbo.ReferenceCustomer r ON c.CustomerId=r.CustomerId;
-- Bidirectional EXCEPT verifies every field against the supplied clean version.
IF (SELECT COUNT(*) FROM #Clean)<>10000
   OR EXISTS (SELECT * FROM #Clean EXCEPT SELECT * FROM dbo.ReferenceCustomer)
   OR EXISTS (SELECT * FROM dbo.ReferenceCustomer EXCEPT SELECT * FROM #Clean)
    THROW 50004, 'Reconciliation failed; clean table not replaced.', 1;
DROP TABLE IF EXISTS dbo.CustomerChurn;
SELECT * INTO dbo.CustomerChurn FROM #Clean;
ALTER TABLE dbo.CustomerChurn ALTER COLUMN CustomerId int NOT NULL;
ALTER TABLE dbo.CustomerChurn ADD CONSTRAINT PK_CustomerChurn PRIMARY KEY (CustomerId);
COMMIT TRANSACTION;
SELECT COUNT(*) AS TotalCustomers, SUM(Exited) AS ChurnedCustomers,
       COUNT(*)-SUM(Exited) AS RetainedCustomers,
       CAST(100.0*SUM(Exited)/COUNT(*) AS decimal(6,2)) AS ChurnRatePercent
FROM dbo.CustomerChurn;
GO
-- One reporting view for Power BI. Surnames are deliberately excluded.
CREATE OR ALTER VIEW dbo.vw_CustomerChurn AS
SELECT CustomerId,CreditScore,Geography,Gender,Age,Tenure,Balance,NumOfProducts,
       HasCrCard,IsActiveMember,EstimatedSalary,Exited,
       CASE WHEN Age<30 THEN '18-29' WHEN Age<40 THEN '30-39' WHEN Age<50 THEN '40-49' WHEN Age<60 THEN '50-59' ELSE '60+' END AS AgeGroup,
       CASE WHEN Age<30 THEN 1 WHEN Age<40 THEN 2 WHEN Age<50 THEN 3 WHEN Age<60 THEN 4 ELSE 5 END AS AgeGroupSort,
       CASE IsActiveMember WHEN 1 THEN 'Active' ELSE 'Inactive' END AS ActivityStatus,
       CASE Exited WHEN 1 THEN 'Churned' ELSE 'Retained' END AS ChurnStatus
FROM dbo.CustomerChurn;
GO
SELECT COUNT(*) AS ReportingViewRows FROM dbo.vw_CustomerChurn;
GO
