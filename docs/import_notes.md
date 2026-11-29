# Import notes

The 10 CSV files were loaded with SSMS: right click the database, Tasks, Import Flat File, one file at a time.

Staging tables created (names come from the wizard):
`Calendar`, `Customer`, `Product`, `ProductCategories`, `ProductSubcategories`, `ReturnsData`, `SalesData2020`, `SalesData2021`, `SalesData2022`, `Territory`.

Problems found and how they were handled:

1. **Import failed on `CustomerKey`.** One value (`30---`) is not an integer, so the wizard could not convert the column to `int`. Fix: drop the failed table, re-import it with key columns as `nvarchar(50)`, no primary key, nulls allowed. Same approach for the other files. Everything is cleaned in SQL afterwards (`sql/03`).
2. **Hidden space in a table name.** The wizard created the table as `[ Calendar]`. Fixed with `sp_rename` (`sql/04`).
3. **Junk rows in Customer.** 6 rows: three with key `30---` and a 1900 birth date, one empty, and two metadata lines (export date, source) that came from the file itself. 18,154 rows in, 18,148 customers kept.

The CSV files are not in this repo. Download them from the dataset page you used and import them yourself.
