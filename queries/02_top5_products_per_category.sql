-- Query 2 | Top 5 products by revenue inside each category
-- Techniques: CTEs, ROW_NUMBER() OVER (PARTITION BY ... ORDER BY ...)
-- Revenue = OrderQuantity x ProductPrice. Profit = OrderQuantity x (ProductPrice - ProductCost).
USE AW_Sales_Analysis;
GO
WITH p AS (
    SELECT c.CategoryName,
           d.ProductName,
           SUM(f.OrderQuantity * d.ProductPrice) AS Revenue,
           SUM(f.OrderQuantity * (d.ProductPrice - d.ProductCost)) AS Profit
    FROM dbo.Fact_Sales f
    JOIN dbo.Dim_Product d ON f.ProductKey = d.ProductKey
    JOIN dbo.Dim_Subcategory s ON d.SubcategoryKey = s.SubcategoryKey
    JOIN dbo.Dim_Category c ON s.CategoryKey = c.CategoryKey
    GROUP BY c.CategoryName, d.ProductName
),
r AS (
    SELECT *,
           ROW_NUMBER() OVER (PARTITION BY CategoryName ORDER BY Revenue DESC) AS Rnk
    FROM p
)
SELECT CategoryName, Rnk, ProductName, Revenue, Profit
FROM r
WHERE Rnk <= 5
ORDER BY CategoryName, Rnk;
