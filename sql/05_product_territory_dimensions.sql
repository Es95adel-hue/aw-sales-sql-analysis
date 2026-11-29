-- 05 | Category, Subcategory, Product, Territory dimensions
USE AW_Sales_Analysis;
GO

-- Column list used to write this script:
SELECT TABLE_NAME, COLUMN_NAME, DATA_TYPE
FROM INFORMATION_SCHEMA.COLUMNS
WHERE TABLE_NAME IN ('Product','ProductSubcategories','ProductCategories','Territory')
ORDER BY TABLE_NAME, ORDINAL_POSITION;
GO

SELECT CAST(ProductCategoryKey AS INT) AS CategoryKey, CategoryName
INTO dbo.Dim_Category FROM dbo.ProductCategories
WHERE TRY_CAST(ProductCategoryKey AS INT) IS NOT NULL;
GO
ALTER TABLE dbo.Dim_Category ALTER COLUMN CategoryKey INT NOT NULL;
GO
ALTER TABLE dbo.Dim_Category ADD CONSTRAINT PK_Dim_Category PRIMARY KEY (CategoryKey);
GO

SELECT CAST(ProductSubcategoryKey AS INT) AS SubcategoryKey, SubcategoryName,
       CAST(ProductCategoryKey AS INT) AS CategoryKey
INTO dbo.Dim_Subcategory FROM dbo.ProductSubcategories
WHERE TRY_CAST(ProductSubcategoryKey AS INT) IS NOT NULL;
GO
ALTER TABLE dbo.Dim_Subcategory ALTER COLUMN SubcategoryKey INT NOT NULL;
GO
ALTER TABLE dbo.Dim_Subcategory ADD CONSTRAINT PK_Dim_Subcategory PRIMARY KEY (SubcategoryKey);
GO

-- Price and cost: float -> DECIMAL so money values are exact
SELECT CAST(ProductKey AS INT) AS ProductKey,
       CAST(ProductSubcategoryKey AS INT) AS SubcategoryKey,
       ProductSKU, ProductName, ModelName, ProductDescription,
       ProductColor, ProductSize, ProductStyle,
       CAST(ProductCost AS DECIMAL(10,2)) AS ProductCost,
       CAST(ProductPrice AS DECIMAL(10,2)) AS ProductPrice
INTO dbo.Dim_Product FROM dbo.Product
WHERE TRY_CAST(ProductKey AS INT) IS NOT NULL;
GO
ALTER TABLE dbo.Dim_Product ALTER COLUMN ProductKey INT NOT NULL;
GO
ALTER TABLE dbo.Dim_Product ADD CONSTRAINT PK_Dim_Product PRIMARY KEY (ProductKey);
GO

SELECT CAST(SalesTerritoryKey AS INT) AS TerritoryKey, Region, Country, Continent
INTO dbo.Dim_Territory FROM dbo.Territory
WHERE TRY_CAST(SalesTerritoryKey AS INT) IS NOT NULL;
GO
ALTER TABLE dbo.Dim_Territory ALTER COLUMN TerritoryKey INT NOT NULL;
GO
ALTER TABLE dbo.Dim_Territory ADD CONSTRAINT PK_Dim_Territory PRIMARY KEY (TerritoryKey);
GO

-- Expected row counts: Dim_Category 4, Dim_Subcategory 37, Dim_Product 293, Dim_Territory 10
SELECT 'Dim_Category' AS tbl, COUNT(*) AS n FROM dbo.Dim_Category
UNION ALL SELECT 'Dim_Subcategory', COUNT(*) FROM dbo.Dim_Subcategory
UNION ALL SELECT 'Dim_Product', COUNT(*) FROM dbo.Dim_Product
UNION ALL SELECT 'Dim_Territory', COUNT(*) FROM dbo.Dim_Territory;
GO
