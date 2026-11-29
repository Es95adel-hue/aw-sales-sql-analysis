-- 06 | Give the clean tables their final names, then check for orphan keys
-- An orphan is a fact row whose key has no match in the dimension. Foreign keys fail if any exist.
USE AW_Sales_Analysis;
GO
EXEC sp_rename 'dbo.Customer_Clean', 'Dim_Customer';
EXEC sp_rename 'dbo.Sales_Clean', 'Fact_Sales';
EXEC sp_rename 'dbo.Returns_Clean', 'Fact_Returns';
GO
-- Result: every check returned 0
SELECT 'Sales-Product' AS chk, COUNT(*) AS orphans FROM dbo.Fact_Sales f LEFT JOIN dbo.Dim_Product d ON f.ProductKey = d.ProductKey WHERE d.ProductKey IS NULL
UNION ALL SELECT 'Sales-Customer', COUNT(*) FROM dbo.Fact_Sales f LEFT JOIN dbo.Dim_Customer d ON f.CustomerKey = d.CustomerKey WHERE d.CustomerKey IS NULL
UNION ALL SELECT 'Sales-Territory', COUNT(*) FROM dbo.Fact_Sales f LEFT JOIN dbo.Dim_Territory d ON f.TerritoryKey = d.TerritoryKey WHERE d.TerritoryKey IS NULL
UNION ALL SELECT 'Sales-Date', COUNT(*) FROM dbo.Fact_Sales f LEFT JOIN dbo.Dim_Date d ON f.OrderDate = d.DateKey WHERE d.DateKey IS NULL
UNION ALL SELECT 'Returns-Product', COUNT(*) FROM dbo.Fact_Returns f LEFT JOIN dbo.Dim_Product d ON f.ProductKey = d.ProductKey WHERE d.ProductKey IS NULL
UNION ALL SELECT 'Returns-Territory', COUNT(*) FROM dbo.Fact_Returns f LEFT JOIN dbo.Dim_Territory d ON f.TerritoryKey = d.TerritoryKey WHERE d.TerritoryKey IS NULL
UNION ALL SELECT 'Returns-Date', COUNT(*) FROM dbo.Fact_Returns f LEFT JOIN dbo.Dim_Date d ON f.ReturnDate = d.DateKey WHERE d.DateKey IS NULL
UNION ALL SELECT 'Product-Subcat', COUNT(*) FROM dbo.Dim_Product p LEFT JOIN dbo.Dim_Subcategory s ON p.SubcategoryKey = s.SubcategoryKey WHERE s.SubcategoryKey IS NULL
UNION ALL SELECT 'Subcat-Category', COUNT(*) FROM dbo.Dim_Subcategory s LEFT JOIN dbo.Dim_Category c ON s.CategoryKey = c.CategoryKey WHERE c.CategoryKey IS NULL;
GO
