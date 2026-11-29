-- 03 | Build clean tables from staging (staging tables are kept as a backup)
USE AW_Sales_Analysis;
GO

-- 3.1 Customer_Clean: drop the 6 junk rows (18,154 -> 18,148)
SELECT CAST(CustomerKey AS INT) AS CustomerKey,
       Prefix, FirstName, LastName, BirthDate,
       MaritalStatus, Gender, EmailAddress,
       AnnualIncome, TotalChildren,
       EducationLevel, Occupation, HomeOwner
INTO dbo.Customer_Clean
FROM dbo.Customer
WHERE TRY_CAST(CustomerKey AS INT) IS NOT NULL;
GO

-- Expect 18148 rows and 18148 distinct keys
SELECT COUNT(*) AS total_rows,
       COUNT(DISTINCT CustomerKey) AS distinct_keys
FROM dbo.Customer_Clean;
GO

-- GO between the two statements: the NOT NULL change must be committed before the PK is added
ALTER TABLE dbo.Customer_Clean ALTER COLUMN CustomerKey INT NOT NULL;
GO
ALTER TABLE dbo.Customer_Clean ADD CONSTRAINT PK_Customer_Clean PRIMARY KEY (CustomerKey);
GO

-- 3.2 Sales_Clean: one sales table for 2020 + 2021 + 2022 with correct types
SELECT CAST(OrderDate AS DATE) AS OrderDate,
       CAST(StockDate AS DATE) AS StockDate,
       OrderNumber,
       CAST(ProductKey AS INT) AS ProductKey,
       CAST(CustomerKey AS INT) AS CustomerKey,
       CAST(TerritoryKey AS INT) AS TerritoryKey,
       CAST(OrderLineItem AS INT) AS OrderLineItem,
       CAST(OrderQuantity AS INT) AS OrderQuantity
INTO dbo.Sales_Clean
FROM (
  SELECT * FROM dbo.SalesData2020
  UNION ALL SELECT * FROM dbo.SalesData2021
  UNION ALL SELECT * FROM dbo.SalesData2022
) s;
GO

-- Expect 2,630 + 23,935 + 29,481 = 56,046
SELECT COUNT(*) AS total_rows FROM dbo.Sales_Clean;
GO

-- 3.3 Returns_Clean: typed copy of ReturnsData (1,809 rows in, 1,809 rows out)
SELECT TRY_CAST(ReturnDate AS DATE) AS ReturnDate,
       TRY_CAST(TerritoryKey AS INT) AS TerritoryKey,
       TRY_CAST(ProductKey AS INT) AS ProductKey,
       TRY_CAST(ReturnQuantity AS INT) AS ReturnQuantity
INTO dbo.Returns_Clean
FROM dbo.ReturnsData
WHERE TRY_CAST(ReturnDate AS DATE) IS NOT NULL
  AND TRY_CAST(TerritoryKey AS INT) IS NOT NULL
  AND TRY_CAST(ProductKey AS INT) IS NOT NULL
  AND TRY_CAST(ReturnQuantity AS INT) IS NOT NULL;
GO

SELECT COUNT(*) AS total_rows FROM dbo.Returns_Clean;
GO
