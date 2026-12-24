USE PortfolioBankChurn;
GO
SET NOCOUNT ON;
-- 1. Overall churn
SELECT COUNT(*) AS Customers, SUM(Exited) AS Churned, COUNT(*)-SUM(Exited) AS Retained,
       CAST(100.0*SUM(Exited)/NULLIF(COUNT(*),0) AS decimal(6,2)) AS ChurnRatePercent
FROM dbo.vw_CustomerChurn;
-- 2. Geography
SELECT Geography,COUNT(*) AS Customers,SUM(Exited) AS Churned,
       CAST(100.0*SUM(Exited)/COUNT(*) AS decimal(6,2)) AS ChurnRatePercent
FROM dbo.vw_CustomerChurn GROUP BY Geography ORDER BY ChurnRatePercent DESC;
-- 3. Age bands (ordered by age rather than churn)
SELECT AgeGroup,COUNT(*) AS Customers,SUM(Exited) AS Churned,
       CAST(100.0*SUM(Exited)/COUNT(*) AS decimal(6,2)) AS ChurnRatePercent
FROM dbo.vw_CustomerChurn GROUP BY AgeGroup,AgeGroupSort ORDER BY AgeGroupSort;
-- 4. Activity
SELECT ActivityStatus,COUNT(*) AS Customers,SUM(Exited) AS Churned,
       CAST(100.0*SUM(Exited)/COUNT(*) AS decimal(6,2)) AS ChurnRatePercent
FROM dbo.vw_CustomerChurn GROUP BY ActivityStatus ORDER BY ChurnRatePercent DESC;
-- 5. Product ownership. Small groups need cautious interpretation.
SELECT NumOfProducts,COUNT(*) AS Customers,SUM(Exited) AS Churned,
       CAST(100.0*SUM(Exited)/COUNT(*) AS decimal(6,2)) AS ChurnRatePercent
FROM dbo.vw_CustomerChurn GROUP BY NumOfProducts ORDER BY NumOfProducts;
-- 6. Country/activity segments: rank by observed churn rate and include volume.
WITH Segments AS (
 SELECT Geography,ActivityStatus,COUNT(*) AS Customers,SUM(Exited) AS Churned,
        100.0*SUM(Exited)/COUNT(*) AS ChurnRate
 FROM dbo.vw_CustomerChurn GROUP BY Geography,ActivityStatus
)
SELECT DENSE_RANK() OVER (ORDER BY ChurnRate DESC) AS RateRank,Geography,ActivityStatus,Customers,Churned,
       CAST(ChurnRate AS decimal(6,2)) AS ChurnRatePercent
FROM Segments ORDER BY RateRank,Geography,ActivityStatus;
-- Context: observed balances of churned customers, not actual financial losses.
SELECT SUM(CASE WHEN Exited=1 THEN Balance ELSE 0 END) AS ChurnedCustomerBalance,
       SUM(Balance) AS TotalCustomerBalance
FROM dbo.vw_CustomerChurn;
GO
