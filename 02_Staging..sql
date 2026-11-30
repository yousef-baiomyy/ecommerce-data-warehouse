USE EcommerceDW;
GO
IF SCHEMA_ID('stg') IS NULL EXEC('CREATE SCHEMA stg');
GO

DROP TABLE IF EXISTS stg.Countries;
SELECT *, SYSDATETIME() AS ETL_LoadDate, 'dbo.Countries' AS ETL_SourceTable
INTO stg.Countries FROM EcommerceOLTP.dbo.Countries;

-- ✍️ هنا اكتب انت stg.Cities بنفس الشكل
DROP TABLE IF EXISTS stg.Cities;
SELECT *, SYSDATETIME() AS ETL_LoadDate, 'dbo.Cities' AS ETL_SourceTable
INTO stg.Cities FROM EcommerceOLTP.dbo.Cities;


DROP TABLE IF EXISTS stg.Customers;
SELECT *, SYSDATETIME() AS ETL_LoadDate, 'dbo.Customers' AS ETL_SourceTable
INTO stg.Customers FROM EcommerceOLTP.dbo.Customers;

DROP TABLE IF EXISTS stg.Categories;
SELECT *, SYSDATETIME() AS ETL_LoadDate, 'dbo.Categories' AS ETL_SourceTable
INTO stg.Categories FROM EcommerceOLTP.dbo.Categories;

DROP TABLE IF EXISTS stg.Products;
SELECT *, SYSDATETIME() AS ETL_LoadDate, 'dbo.Products' AS ETL_SourceTable
INTO stg.Products FROM EcommerceOLTP.dbo.Products;

DROP TABLE IF EXISTS stg.OrderStatuses;
SELECT *, SYSDATETIME() AS ETL_LoadDate, 'dbo.OrderStatuses' AS ETL_SourceTable
INTO stg.OrderStatuses FROM EcommerceOLTP.dbo.OrderStatuses;

DROP TABLE IF EXISTS stg.PaymentMethods;
SELECT *, SYSDATETIME() AS ETL_LoadDate, 'dbo.PaymentMethods' AS ETL_SourceTable
INTO stg.PaymentMethods FROM EcommerceOLTP.dbo.PaymentMethods;

DROP TABLE IF EXISTS stg.Orders;
SELECT *, SYSDATETIME() AS ETL_LoadDate, 'dbo.Orders' AS ETL_SourceTable
INTO stg.Orders FROM EcommerceOLTP.dbo.Orders;

DROP TABLE IF EXISTS stg.OrderItems;
SELECT *, SYSDATETIME() AS ETL_LoadDate, 'dbo.OrderItems' AS ETL_SourceTable
INTO stg.OrderItems FROM EcommerceOLTP.dbo.OrderItems;
GO



--Checking..
SELECT 'Cities', COUNT(*) FROM stg.Cities
UNION ALL SELECT 'Customers', COUNT(*) FROM stg.Customers
UNION ALL SELECT 'Orders', COUNT(*) FROM stg.Orders
UNION ALL SELECT 'OrderItems', COUNT(*) FROM stg.OrderItems;
