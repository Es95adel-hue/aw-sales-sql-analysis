-- 09 | Third fact table (monthly summary) and the demographics dimension
USE AW_Sales_Analysis;
GO

-- 9.1 Dim_Customer_Demographics: normalise 4 repeated attributes out of Dim_Customer
SELECT CAST(ROW_NUMBER() OVER (ORDER BY EducationLevel, Occupation, MaritalStatus, HomeOwner) AS INT) AS DemographicKey,
       EducationLevel, Occupation, MaritalStatus, HomeOwner
INTO dbo.Dim_Customer_Demographics
FROM (SELECT DISTINCT EducationLevel, Occupation, MaritalStatus, HomeOwner FROM dbo.Dim_Customer) d;
GO
ALTER TABLE dbo.Dim_Customer_Demographics ALTER COLUMN DemographicKey INT NOT NULL;
GO
ALTER TABLE dbo.Dim_Customer_Demographics ADD CONSTRAINT PK_Dim_Demographics PRIMARY KEY (DemographicKey);
GO
ALTER TABLE dbo.Dim_Customer ADD DemographicKey INT NULL;
GO
UPDATE c SET c.DemographicKey = d.DemographicKey
FROM dbo.Dim_Customer c
JOIN dbo.Dim_Customer_Demographics d
  ON c.EducationLevel = d.EducationLevel AND c.Occupation = d.Occupation
 AND c.MaritalStatus = d.MaritalStatus AND c.HomeOwner = d.HomeOwner;
GO
-- Result: 100 demographic rows, 0 customers without a key
SELECT (SELECT COUNT(*) FROM dbo.Dim_Customer_Demographics) AS demographic_rows,
       (SELECT COUNT(*) FROM dbo.Dim_Customer WHERE DemographicKey IS NULL) AS customers_without_key;
GO

ALTER TABLE dbo.Dim_Customer ADD CONSTRAINT FK_Customer_Demographics FOREIGN KEY (DemographicKey) REFERENCES dbo.Dim_Customer_Demographics(DemographicKey);
GO

-- 9.2 Fact_Sales_Monthly: sales rolled up by month, product and territory
-- Revenue = quantity x product price. Cost and profit use product cost.
SELECT DATEFROMPARTS(YEAR(s.OrderDate), MONTH(s.OrderDate), 1) AS MonthKey,
       s.ProductKey,
       s.TerritoryKey,
       SUM(s.OrderQuantity) AS Quantity,
       CAST(SUM(s.OrderQuantity * p.ProductPrice) AS DECIMAL(14,2)) AS Revenue,
       CAST(SUM(s.OrderQuantity * p.ProductCost) AS DECIMAL(14,2)) AS Cost,
       CAST(SUM(s.OrderQuantity * (p.ProductPrice - p.ProductCost)) AS DECIMAL(14,2)) AS Profit
INTO dbo.Fact_Sales_Monthly
FROM dbo.Fact_Sales s
JOIN dbo.Dim_Product p ON s.ProductKey = p.ProductKey
GROUP BY DATEFROMPARTS(YEAR(s.OrderDate), MONTH(s.OrderDate), 1), s.ProductKey, s.TerritoryKey;
GO
ALTER TABLE dbo.Fact_Sales_Monthly ADD CONSTRAINT FK_Monthly_Date FOREIGN KEY (MonthKey) REFERENCES dbo.Dim_Date(DateKey);
ALTER TABLE dbo.Fact_Sales_Monthly ADD CONSTRAINT FK_Monthly_Product FOREIGN KEY (ProductKey) REFERENCES dbo.Dim_Product(ProductKey);
ALTER TABLE dbo.Fact_Sales_Monthly ADD CONSTRAINT FK_Monthly_Territory FOREIGN KEY (TerritoryKey) REFERENCES dbo.Dim_Territory(TerritoryKey);
GO

-- Result: 8,680 rows. total_qty = qty_in_fact_sales = 84,174, so nothing was lost in the rollup.
SELECT COUNT(*) AS monthly_rows, SUM(Quantity) AS total_qty, SUM(Revenue) AS total_revenue,
       (SELECT SUM(OrderQuantity) FROM dbo.Fact_Sales) AS qty_in_fact_sales
FROM dbo.Fact_Sales_Monthly;
GO
