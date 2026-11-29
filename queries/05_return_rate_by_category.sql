-- Query 5 | Units sold, units returned and return rate by category
-- Techniques: two separate CTEs (so the join does not multiply rows), LEFT JOIN, ISNULL
-- Components has no sales in this data, so it does not appear.
USE AW_Sales_Analysis;
GO
WITH sold AS (
    SELECT c.CategoryName,
           SUM(f.OrderQuantity) AS UnitsSold
    FROM dbo.Fact_Sales f
    JOIN dbo.Dim_Product d ON f.ProductKey = d.ProductKey
    JOIN dbo.Dim_Subcategory s ON d.SubcategoryKey = s.SubcategoryKey
    JOIN dbo.Dim_Category c ON s.CategoryKey = c.CategoryKey
    GROUP BY c.CategoryName
),
ret AS (
    SELECT c.CategoryName,
           SUM(r.ReturnQuantity) AS UnitsReturned
    FROM dbo.Fact_Returns r
    JOIN dbo.Dim_Product d ON r.ProductKey = d.ProductKey
    JOIN dbo.Dim_Subcategory s ON d.SubcategoryKey = s.SubcategoryKey
    JOIN dbo.Dim_Category c ON s.CategoryKey = c.CategoryKey
    GROUP BY c.CategoryName
)
SELECT sold.CategoryName,
       sold.UnitsSold,
       ISNULL(ret.UnitsReturned, 0) AS UnitsReturned,
       CAST(100.0 * ISNULL(ret.UnitsReturned, 0) / sold.UnitsSold AS DECIMAL(5,2)) AS ReturnRatePct
FROM sold
LEFT JOIN ret ON sold.CategoryName = ret.CategoryName
ORDER BY ReturnRatePct DESC;
