-- 07 | Foreign keys (the relationships of the galaxy schema)
USE AW_Sales_Analysis;
GO
ALTER TABLE dbo.Fact_Sales ADD CONSTRAINT FK_Sales_Product FOREIGN KEY (ProductKey) REFERENCES dbo.Dim_Product(ProductKey);
ALTER TABLE dbo.Fact_Sales ADD CONSTRAINT FK_Sales_Customer FOREIGN KEY (CustomerKey) REFERENCES dbo.Dim_Customer(CustomerKey);
ALTER TABLE dbo.Fact_Sales ADD CONSTRAINT FK_Sales_Territory FOREIGN KEY (TerritoryKey) REFERENCES dbo.Dim_Territory(TerritoryKey);
ALTER TABLE dbo.Fact_Sales ADD CONSTRAINT FK_Sales_Date FOREIGN KEY (OrderDate) REFERENCES dbo.Dim_Date(DateKey);
ALTER TABLE dbo.Fact_Returns ADD CONSTRAINT FK_Returns_Product FOREIGN KEY (ProductKey) REFERENCES dbo.Dim_Product(ProductKey);
ALTER TABLE dbo.Fact_Returns ADD CONSTRAINT FK_Returns_Territory FOREIGN KEY (TerritoryKey) REFERENCES dbo.Dim_Territory(TerritoryKey);
ALTER TABLE dbo.Fact_Returns ADD CONSTRAINT FK_Returns_Date FOREIGN KEY (ReturnDate) REFERENCES dbo.Dim_Date(DateKey);
ALTER TABLE dbo.Dim_Product ADD CONSTRAINT FK_Product_Subcategory FOREIGN KEY (SubcategoryKey) REFERENCES dbo.Dim_Subcategory(SubcategoryKey);
ALTER TABLE dbo.Dim_Subcategory ADD CONSTRAINT FK_Subcategory_Category FOREIGN KEY (CategoryKey) REFERENCES dbo.Dim_Category(CategoryKey);
GO
