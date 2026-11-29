-- Query 1 | Monthly revenue, month-over-month growth and running total
-- Techniques: CTE, LAG, SUM() OVER (ORDER BY ...), NULLIF
-- Reading: GrowthPct is NULL for the first month (no earlier month). Running total at 2022-06 equals total revenue.
USE AW_Sales_Analysis;
GO
WITH monthly AS (
    SELECT MonthKey, SUM(Revenue) AS Revenue, SUM(Profit) AS Profit
    FROM dbo.Fact_Sales_Monthly
    GROUP BY MonthKey
)
SELECT MonthKey,
       Revenue,
       LAG(Revenue) OVER (ORDER BY MonthKey) AS PrevMonthRevenue,
       CAST(100.0 * (Revenue - LAG(Revenue) OVER (ORDER BY MonthKey))
            / NULLIF(LAG(Revenue) OVER (ORDER BY MonthKey), 0) AS DECIMAL(6,2)) AS GrowthPct,
       SUM(Revenue) OVER (ORDER BY MonthKey) AS RunningTotal,
       Profit
FROM monthly
ORDER BY MonthKey;
