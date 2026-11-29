-- Query 4 | Customers split into 4 spend quartiles
-- Techniques: CTEs, NTILE(4), SUM(SUM()) OVER () for share of total
-- Question answered: do a few customers bring most of the revenue?
USE AW_Sales_Analysis;
GO
WITH c AS (
    SELECT f.CustomerKey,
           SUM(f.OrderQuantity * d.ProductPrice) AS Revenue
    FROM dbo.Fact_Sales f
    JOIN dbo.Dim_Product d ON f.ProductKey = d.ProductKey
    GROUP BY f.CustomerKey
),
q AS (
    SELECT *,
           NTILE(4) OVER (ORDER BY Revenue DESC) AS Quartile
    FROM c
)
SELECT Quartile,
       COUNT(*) AS Customers,
       SUM(Revenue) AS Revenue,
       CAST(100.0 * SUM(Revenue) / SUM(SUM(Revenue)) OVER () AS DECIMAL(5,2)) AS SharePct
FROM q
GROUP BY Quartile
ORDER BY Quartile;
