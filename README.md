# AdventureWorks Sales Analysis (SQL Server)

An end-to-end SQL Server project on the AdventureWorks sales dataset (2020 to mid 2022): import raw CSV files, clean them, model them as a galaxy schema (3 fact tables, 7 dimensions), and answer business questions with advanced T-SQL. The model is built to feed a Power BI dashboard (next step).

**Tools:** SQL Server, SSMS (T-SQL). Power BI comes next.

## Data

Source: AdventureWorks sales CSV files from Kaggle (10 files: calendar, customers, product categories, products, subcategories, returns, sales 2020, 2021, 2022, territory).
Dataset link: `<add the Kaggle dataset link you used here>`

The raw CSV files are not stored in this repo. Download them and import them yourself (see `docs/import_notes.md`).

## Galaxy schema

3 fact tables share 7 dimensions.

| Facts | Rows | Grain |
|---|---|---|
| `Fact_Sales` | 56,046 | one order line |
| `Fact_Returns` | 1,809 | one return record |
| `Fact_Sales_Monthly` | 8,680 | month x product x territory (a rollup of `Fact_Sales`, never add it to `Fact_Sales`) |

| Dimensions | Rows |
|---|---|
| `Dim_Date` | 912 (2020-01-01 to 2022-06-30) |
| `Dim_Customer` | 18,148 |
| `Dim_Customer_Demographics` | 100 |
| `Dim_Product` | 293 |
| `Dim_Subcategory` | 37 |
| `Dim_Category` | 4 |
| `Dim_Territory` | 10 |

Revenue is not stored in `Fact_Sales`. It is calculated as `OrderQuantity x ProductPrice`. Profit is `OrderQuantity x (ProductPrice - ProductCost)`.

Add your diagram here: `docs/galaxy_schema.png` (SSMS, Database Diagrams).

## Data cleaning

| Step | Result |
|---|---|
| Customer junk rows removed | 18,154 rows in, 6 junk rows out, 18,148 customers kept (no duplicate keys) |
| Sales tables merged with correct types | 2,630 + 23,935 + 29,481 = 56,046 rows |
| Returns typed and checked | 1,809 rows in, 1,809 rows kept |
| Orphan key checks (9 relationships) | 0 orphans in every check |
| Final quality checks (12 checks) | 0 problems, except 18 customers born before 1920 (kept and flagged, not deleted) |
| Monthly rollup check | total quantity 84,174 in `Fact_Sales_Monthly` equals `Fact_Sales` |

## Key findings

Total revenue across the period: **24,914,567.18**. The running total of the monthly query and the sum of the four customer quartiles both land on this same number.

- **Revenue is concentrated in a few customers.** The top 25% of customers (4,354 per quartile) bring 73.93% of revenue. The bottom quartile brings 0.72%.

  | Quartile | Customers | Revenue | Share |
  |---|---|---|---|
  | 1 (top) | 4,354 | 18,418,283.06 | 73.93% |
  | 2 | 4,354 | 5,712,210.41 | |
  | 3 | 4,354 | 605,513.74 | |
  | 4 (bottom) | 4,354 | 178,559.97 | 0.72% |

- **One country leads.** Australia is 29.77% of revenue. The US Southwest region is next with 19.36%. The US Southeast, Northeast and Central regions are close to zero (0.05%, 0.03%, 0.01%), which is worth checking in the source data.
- **Bikes carry the revenue.** The best Bikes product alone is above 1.2 million in revenue, well above the top products in Accessories and Clothing.
- **Monthly growth is volatile.** Month-over-month growth moves between about -27% and +72%. December 2020 is +72.61%, October 2020 is +17.50%. The first month (January 2020) has revenue 585,312.69 and profit 235,814.67. Growth is NULL for that month because there is no earlier month.
- **Returns are low.** Return rates by category are small. Bikes is the highest at about 3%, Clothing about 2.2%, Accessories about 2%. Components has no sales in this data.

## Repo structure

```
sql/        scripts 01 to 09, run in order
queries/    5 advanced queries
docs/       import notes (add the diagram image here)
```

### Run order

1. `sql/01_create_database.sql`
2. Import the 10 CSV files (see `docs/import_notes.md`)
3. `sql/02_staging_checks.sql` to `sql/09_demographics_and_monthly_fact.sql`
4. `queries/01` to `queries/05`

## Advanced queries

| File | Question | Techniques |
|---|---|---|
| `01_monthly_revenue_growth.sql` | How does revenue grow month to month? | CTE, LAG, running total |
| `02_top5_products_per_category.sql` | Which 5 products earn the most in each category? | ROW_NUMBER, PARTITION BY |
| `03_revenue_share_by_territory.sql` | Which regions drive revenue? | SUM OVER, RANK |
| `04_customer_spend_quartiles.sql` | Do a few customers bring most revenue? | NTILE |
| `05_return_rate_by_category.sql` | Which categories get returned most? | separate CTEs, LEFT JOIN |

## Notes

- Data covers 2020-01 to 2022-06, so 2022 is a half year.
- Staging tables (raw imports) are kept in the database as a backup.

## Next

Connect the model to Power BI. Use `Fact_Sales` for reported totals, `Fact_Returns` separately, and keep `Fact_Sales_Monthly` out of the first model so sales are not counted twice.
