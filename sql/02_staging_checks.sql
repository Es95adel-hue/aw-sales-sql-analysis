-- 02 | Checks on the raw staging tables
-- Staging tables were loaded with SSMS "Import Flat File" (see docs/import_notes.md).
-- Key columns were loaded as nvarchar so that dirty values do not stop the import.
USE AW_Sales_Analysis;
GO

-- 2.1 Row count per staging table
SELECT t.name, SUM(p.rows) AS row_count
FROM sys.tables t
JOIN sys.partitions p ON p.object_id = t.object_id AND p.index_id IN (0,1)
GROUP BY t.name;
GO

-- 2.2 Customer: rows whose key is not a valid integer (junk rows)
SELECT CustomerKey, FirstName, LastName, BirthDate
FROM dbo.Customer
WHERE TRY_CAST(CustomerKey AS INT) IS NULL
   OR CustomerKey IS NULL;
GO

-- 2.3 Product: same check (returned no bad rows)
SELECT TOP 20 *
FROM dbo.Product
WHERE TRY_CAST(ProductKey AS INT) IS NULL
   OR ProductKey IS NULL;
GO

-- 2.4 Sales tables: count rows that cannot be cast to the right type (all three returned 0)
SELECT 'S2020' AS tbl, COUNT(*) AS bad_rows FROM dbo.SalesData2020
WHERE TRY_CAST(ProductKey AS INT) IS NULL OR TRY_CAST(CustomerKey AS INT) IS NULL OR TRY_CAST(TerritoryKey AS INT) IS NULL OR TRY_CAST(OrderDate AS DATE) IS NULL OR TRY_CAST(OrderQuantity AS INT) IS NULL
UNION ALL
SELECT 'S2021', COUNT(*) FROM dbo.SalesData2021
WHERE TRY_CAST(ProductKey AS INT) IS NULL OR TRY_CAST(CustomerKey AS INT) IS NULL OR TRY_CAST(TerritoryKey AS INT) IS NULL OR TRY_CAST(OrderDate AS DATE) IS NULL OR TRY_CAST(OrderQuantity AS INT) IS NULL
UNION ALL
SELECT 'S2022', COUNT(*) FROM dbo.SalesData2022
WHERE TRY_CAST(ProductKey AS INT) IS NULL OR TRY_CAST(CustomerKey AS INT) IS NULL OR TRY_CAST(TerritoryKey AS INT) IS NULL OR TRY_CAST(OrderDate AS DATE) IS NULL OR TRY_CAST(OrderQuantity AS INT) IS NULL;
GO
