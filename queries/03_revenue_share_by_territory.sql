-- Query 3 | Revenue, share of total and rank by country and region
-- Techniques: CTE, SUM() OVER () for the grand total, RANK()
USE AW_Sales_Analysis;
GO
WITH t AS (
    SELECT tr.Country,
           tr.Region,
           SUM(f.OrderQuantity * d.ProductPrice) AS Revenue
    FROM dbo.Fact_Sales f
    JOIN dbo.Dim_Product d ON f.ProductKey = d.ProductKey
    JOIN dbo.Dim_Territory tr ON f.TerritoryKey = tr.TerritoryKey
    GROUP BY tr.Country, tr.Region
)
SELECT Country,
       Region,
       Revenue,
       CAST(100.0 * Revenue / SUM(Revenue) OVER () AS DECIMAL(5,2)) AS SharePct,
       RANK() OVER (ORDER BY Revenue DESC) AS Rnk
FROM t
ORDER BY Revenue DESC;
