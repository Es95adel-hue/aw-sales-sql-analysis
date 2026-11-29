-- 04 | Dim_Date from the Calendar staging table
USE AW_Sales_Analysis;
GO

-- The wizard created the table with a leading space in its name (" Calendar"). Fix it.
IF OBJECT_ID(N'[dbo].[ Calendar]') IS NOT NULL
    EXEC sp_rename '[dbo].[ Calendar]', 'Calendar';
GO

-- Calendar holds Year, Month, Day as separate columns. Build a real date key.
SELECT DATEFROMPARTS([Year], [Month], [Day]) AS DateKey,
       [Year] AS Year,
       [Month] AS MonthNumber,
       DATENAME(MONTH, DATEFROMPARTS([Year],[Month],[Day])) AS MonthName,
       DATEPART(QUARTER, DATEFROMPARTS([Year],[Month],[Day])) AS Quarter,
       DATENAME(WEEKDAY, DATEFROMPARTS([Year],[Month],[Day])) AS DayName
INTO dbo.Dim_Date
FROM dbo.Calendar;
GO
ALTER TABLE dbo.Dim_Date ALTER COLUMN DateKey DATE NOT NULL;
GO
ALTER TABLE dbo.Dim_Date ADD CONSTRAINT PK_Dim_Date PRIMARY KEY (DateKey);
GO

-- Result: 912 days, 2020-01-01 to 2022-06-30 (2022 is a half year)
SELECT COUNT(*) AS total_rows, MIN(DateKey) AS first_day, MAX(DateKey) AS last_day FROM dbo.Dim_Date;
GO
