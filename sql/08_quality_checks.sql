-- 08 | Final data quality checks (each line counts problems)
-- Result: all returned 0 except 'Customer birth before 1920' = 18.
-- Those 18 customers were kept and flagged, not deleted.
USE AW_Sales_Analysis;
GO
SELECT 'Sales duplicate lines' AS chk, COUNT(*) AS n FROM (SELECT OrderNumber, OrderLineItem FROM dbo.Fact_Sales GROUP BY OrderNumber, OrderLineItem HAVING COUNT(*) > 1) x
UNION ALL SELECT 'Sales qty <= 0', COUNT(*) FROM dbo.Fact_Sales WHERE OrderQuantity <= 0
UNION ALL SELECT 'Sales ship before order', COUNT(*) FROM dbo.Fact_Sales WHERE StockDate > OrderDate
UNION ALL SELECT 'Returns qty <= 0', COUNT(*) FROM dbo.Fact_Returns WHERE ReturnQuantity <= 0
UNION ALL SELECT 'Product price < cost', COUNT(*) FROM dbo.Dim_Product WHERE ProductPrice < ProductCost
UNION ALL SELECT 'Product price or cost <= 0', COUNT(*) FROM dbo.Dim_Product WHERE ProductPrice <= 0 OR ProductCost <= 0
UNION ALL SELECT 'Product duplicate SKU', COUNT(*) FROM (SELECT ProductSKU FROM dbo.Dim_Product GROUP BY ProductSKU HAVING COUNT(*) > 1) x
UNION ALL SELECT 'Customer birth before 1920', COUNT(*) FROM dbo.Dim_Customer WHERE BirthDate < '1920-01-01'
UNION ALL SELECT 'Customer birth in future', COUNT(*) FROM dbo.Dim_Customer WHERE BirthDate > GETDATE()
UNION ALL SELECT 'Customer duplicate email', COUNT(*) FROM (SELECT EmailAddress FROM dbo.Dim_Customer GROUP BY EmailAddress HAVING COUNT(*) > 1) x
UNION ALL SELECT 'Customer income < 0', COUNT(*) FROM dbo.Dim_Customer WHERE AnnualIncome < 0
UNION ALL SELECT 'Customer blank gender', COUNT(*) FROM dbo.Dim_Customer WHERE Gender IS NULL OR LTRIM(RTRIM(Gender)) = '';
GO
